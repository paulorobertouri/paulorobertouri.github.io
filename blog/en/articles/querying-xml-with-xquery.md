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



## Reuse Two XML Notes

The examples use one reusable document in `dbo.XQueryDocumentProbe`:

```sql
SELECT DocumentId, Payload, CategoryName
FROM dbo.XQueryDocumentProbe;
```

The first note has `id=1`, `heading=Reminder`, and `date=2026-01-15`. The second has `id=2` and `heading=Reply`. That is enough to test reading, filtering, shredding, and mutation.

```text
Document 1: Reminder
Document 2: Reply
```

## value(): Extract One Typed Scalar

Use `[1]` when the XQuery path should return one value. The result is cast directly to a T-SQL type.

```sql
SELECT
    probe.DocumentId,
    noteNode.value('id[1]', 'int') AS NoteId,
    noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
DocumentId  NoteId  Heading
1           1       Reminder
2           2       Reply
```

## value(): Read an Attribute

Attribute paths use `@mail` instead of a child-element path.

```sql
SELECT
    noteNode.value('from[1]/@mail', 'varchar(50)') AS SenderMail,
    noteNode.value('to[1]/@mail', 'varchar(50)') AS RecipientMail
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
ana@example.com | maria@example.com
maria@example.com | ana@example.com
```

## exist(): Test Whether a Path Exists

Use `exist()` for filtering. It returns `1`, `0`, or `NULL`, without forcing one XML value into a scalar column.

```sql
SELECT DocumentId
FROM dbo.XQueryDocumentProbe
WHERE Payload.exist('/note[id="2"]') = 1;
```

```text
DocumentId
2
```

## nodes(): Shred Repeating Elements into Rows

Use `nodes()` when one XML document should produce one or more relational rows.

```sql
SELECT
    probe.DocumentId,
    noteNode.value('id[1]', 'int') AS NoteId,
    noteNode.value('date[1]', 'date') AS EventDate
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
1 | 1 | 2026-01-15
2 | 2 | 2026-01-16
```

## query(): Return an XML Fragment

Use `query()` when the consumer needs an XML fragment rather than a scalar value.

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

SELECT @Xml.query('/Catalog/Product[@Id=1]') AS MatchingProduct;
```

```text
<Product Id="1"><Name>Bike Rack</Name></Product>
```

## modify(): Replace Text and an Attribute

XML DML is atomic and uses `modify()` for replace, insert, and delete operations.

```sql
DECLARE @Xml XML = N'<Wardrobe><Product Id="1">Nike</Product></Wardrobe>';

SET @Xml.modify('replace value of (/Wardrobe/Product/text())[1] with ("Adidas")');
SET @Xml.modify('replace value of (/Wardrobe/Product/@Id)[1] with ("4")');

SELECT @Xml;
```

```text
<Wardrobe><Product Id="4">Adidas</Product></Wardrobe>
```

## modify(): Insert and Delete Nodes

Each `modify()` call performs one focused XML DML action.

```sql
DECLARE @Xml XML = N'<Wardrobe><Product Id="1">Nike</Product></Wardrobe>';

SET @Xml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @Xml.modify('delete (/Wardrobe/Product[1])[1]');

SELECT @Xml;
```

```text
<Wardrobe><Product Id="5">Reebok</Product></Wardrobe>
```

## WITH XMLNAMESPACES: Read Default and Prefixed Namespaces

A namespace mismatch returns no rows without necessarily raising an error. Declare every namespace used by the XPath expression.

```sql
WITH XMLNAMESPACES (
    DEFAULT 'http://tempuri.org/',
    'http://tempuri2.org/' AS ns2
)
SELECT regionNode.value('@Name', 'varchar(25)') AS StateName,
       regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
```

```text
Parana | Active
```

The complete setup, mutations, namespace scenario, assertions, and full evidence are in the [XQuery lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Related Articles

- [Generating XML with FOR XML](/en/articles/generating-xml-with-for-xml/)
- [XML Columns and Primary XML Indexes](/en/articles/xml-columns-and-primary-xml-indexes/)

## Conclusion and References

Use `nodes()` with `value()` for structured extraction, `exist()` for filtering, `modify()` for targeted updates, and `WITH XMLNAMESPACES` whenever a document declares default or prefixed URIs. Verify every path in Docker so silent empty results never reach production.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
