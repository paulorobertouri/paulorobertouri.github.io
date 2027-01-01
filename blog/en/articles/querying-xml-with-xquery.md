# Querying and Modifying XML with XQuery in SQL Server

> Read, shred, mutate, and query namespaced XML in SQL Server 2022 using query(), value(), exist(), nodes(), modify(), and WITH XMLNAMESPACES.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: XQuery, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery

## Problem

Storing an XML document in SQL Server solves nothing if queries have to pull the entire blob into application memory or run fragile `LIKE '%tag%'` scans over text. Worse, when an integration payload introduces a default XML namespace (`xmlns="http://..."`), naive XPath expressions silently return empty result sets instead of raising an error.

The goal is to extract typed relational columns, shred repeating elements into rows, apply atomic in-place XML edits, and resolve both default and prefixed XML namespaces deterministically inside SQL Server 2022.

## Solution and Architecture

SQL Server exposes five native XQuery methods directly on the `xml` data type:

```mermaid
flowchart LR
  Doc[(xml Payload)] --> Read[query / value / exist]
  Doc --> Shred[nodes via CROSS APPLY]
  Doc --> Mutate[modify: replace / insert / delete]
  Doc --> Ns[WITH XMLNAMESPACES]
  Read --> Result[Typed T-SQL Values]
  Shred --> Result
  Mutate --> Updated[Updated xml Document]
  Ns --> Result
```

- `query()` returns an XML fragment matching an XQuery expression.
- `value()` extracts a single scalar value cast to a T-SQL type (requires a singleton `[1]`).
- `exist()` returns `1`, `0`, or `NULL` to test predicates cleanly inside `WHERE` clauses.
- `nodes()` shreds repeating nodes into a virtual rowset joined via `CROSS APPLY`.
- `modify()` runs XML Data Modification Language (XML DML) atomically inside `SET` or `UPDATE`.
- `WITH XMLNAMESPACES` binds default and prefixed namespaces before evaluating any XPath expression.

## Use Cases, Tradeoffs, and Failure Modes

- **Silent namespace mismatch**: If a document declares `xmlns="http://tempuri.org/"` and your query omits `WITH XMLNAMESPACES`, `.nodes('/ArrayOfRegion/Region')` returns zero rows without throwing an error. Always inspect root attributes before writing XPath predicates.
- **Required session option**: `SET QUOTED_IDENTIFIER ON` is mandatory for all `xml` data type methods. Older connections or legacy tools with `QUOTED_IDENTIFIER OFF` fail at runtime.
- **Prefer `.exist()` over `.value()` in `WHERE` predicates**: Using `.exist('/note/id[.="1"]') = 1` enables XML index usage and avoids unnecessary type conversions across non-matching rows.
- **Mutation scope**: Each `.modify()` call performs one XML DML operation (one replace, one insert, or one delete). For heavy structural rewrites of large documents, rebuild the document in application code or via `FOR XML`.
- **Azure SQL compatibility**: All five XQuery methods and `WITH XMLNAMESPACES` behave identically in SQL Server 2022 and Azure SQL Database.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-xquery.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/src/03-demo-xquery.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. Reading with query(), value(), exist(), and nodes() --';
SELECT
    probe.DocumentId,
    noteNode.value('id[1]', 'int') AS NoteId,
    noteNode.value('date[1]', 'date') AS EventDate,
    noteNode.value('from[1]/@mail', 'varchar(50)') AS SenderMail,
    noteNode.value('to[1]/@mail', 'varchar(50)') AS RecipientMail,
    noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode)
ORDER BY probe.DocumentId;

PRINT '-- 2. Modifying XML atomically with modify() --';
DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');
PRINT CAST(@InventoryXml AS nvarchar(max));

PRINT '-- 3. Querying XML with default and prefixed namespaces --';
DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT
    regionNode.value('@Name', 'varchar(25)') AS StateName,
    regionNode.value('@Code', 'char(2)') AS Abbreviation,
    regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @NoteXml xml =
(
    SELECT Payload.query('/note')
    FROM dbo.XQueryDocumentProbe
    WHERE DocumentId = 1
);

IF @NoteXml.value('(note/id)[1]', 'int') <> 1
   OR @NoteXml.value('(note/to)[1]/@mail', 'varchar(50)') <> 'maria@example.com'
   OR @NoteXml.exist('/note/date') <> 1
    THROW 50201, 'FAIL: XQuery read methods (query/value/exist) returned unexpected results.', 1;

DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');

IF @InventoryXml.exist('/Wardrobe/Product[@Id="4" and text()="Adidas"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[@Id="5" and text()="Reebok"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[text()="Puma"]') <> 0
    THROW 50202, 'FAIL: XQuery modify() insert, replace, or delete did not match expected state.', 1;

DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';
DECLARE @StatusName varchar(25);

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT @StatusName = regionNode.value('ns2:Status[1]', 'varchar(25)')
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);

IF @StatusName <> 'Active'
    THROW 50203, 'FAIL: WITH XMLNAMESPACES failed to resolve prefixed status element.', 1;

PRINT 'PASS: XQuery query(), value(), exist(), and nodes() verified.';
PRINT 'PASS: XQuery modify() replace, insert, and delete verified.';
PRINT 'PASS: WITH XMLNAMESPACES default and prefixed namespace resolution verified.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.XQueryDocumentProbe created with 2 XML notes.

=== src/03-demo-querying-xml-with-xquery.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. Reading with query(), value(), exist(), and nodes() --
DocumentId NoteId EventDate SenderMail RecipientMail Heading
---------- ------ --------- ---------- ------------- -------
1 1 2026-01-15 ana@example.com maria@example.com Reminder
2 2 2026-01-16 maria@example.com ana@example.com Reply
-- 2. Modifying XML atomically with modify() --
<Wardrobe><Product Id="4">Adidas</Product><Product Id="3">Freeway</Product><Product Id="5">Reebok</Product></Wardrobe>
-- 3. Querying XML with default and prefixed namespaces --
StateName Abbreviation StatusName
--------- ------------ ----------
Parana PR Active
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: XQuery query(), value(), exist(), and nodes() verified.
PASS: XQuery modify() replace, insert, and delete verified.
PASS: WITH XMLNAMESPACES default and prefixed namespace resolution verified.
```
## Conclusion and References

Use `nodes()` with `value()` for structured extraction, `exist()` for filtering, `modify()` for targeted updates, and `WITH XMLNAMESPACES` whenever a document declares default or prefixed URIs. Verify every path in Docker so silent empty results never reach production.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
