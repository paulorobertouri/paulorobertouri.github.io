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



## Short, Runnable Example

### Create one small result

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

SELECT @Xml.value('(Catalog/Product/@Id)[1]', 'INT') AS ProductId,
       @Xml.value('(Catalog/Product/Name)[1]', 'NVARCHAR(100)') AS ProductName;
```

Expected result:

```text
1 | Bike Rack
PASS: matching Product was found.
```

### Verify the result

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

IF @Xml.exist('/Catalog/Product[@Id=1]') = 1
  PRINT 'PASS: matching Product was found.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Conclusion and References

Use `nodes()` with `value()` for structured extraction, `exist()` for filtering, `modify()` for targeted updates, and `WITH XMLNAMESPACES` whenever a document declares default or prefixed URIs. Verify every path in Docker so silent empty results never reach production.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
