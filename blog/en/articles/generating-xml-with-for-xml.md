# Generating XML with FOR XML in SQL Server

> Generate deterministic XML in SQL Server 2022 with RAW, AUTO, PATH, EXPLICIT, XSINIL, and BINARY BASE64, backed by a standalone Docker lab and real outputs.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: FOR XML, XML, T-SQL, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml

## Problem

Relational result sets work well inside application layers, but many integration boundaries still require strict XML contracts: SOAP payloads, fiscal documents (such as Brazilian NF-e exports), legacy ERP feeds, and Service Broker messages. Building XML by concatenating strings in T-SQL breaks on special characters (`<`, `&`, `"`), drops null semantics, and fails silently when schema shapes evolve.

SQL Server's `FOR XML` clause handles escaping, typing, null encoding, and binary Base64 directly inside the database engine. The challenge is choosing the right mode (`RAW`, `AUTO`, `PATH`, or `EXPLICIT`) without falling into silent shape regressions.

## Solution and Architecture

Each `FOR XML` mode trades brevity against explicit structural control:

```mermaid
flowchart LR
  Rows[(ForXmlCategory + ForXmlProduct)] --> Raw[RAW: one element per row]
  Rows --> Auto[AUTO: join-inferred nesting]
  Rows --> Path[PATH: explicit XPath aliases]
  Rows --> Explicit[EXPLICIT: Tag/Parent universal table]
  Raw --> Xml[Typed XML via TYPE]
  Auto --> Xml
  Path --> Xml
  Explicit --> Xml
```

- **RAW** emits one flat element per row (attributes by default, or child elements with `ELEMENTS`).
- **AUTO** infers element nesting from table join order, which is concise for ad-hoc exports but fragile for strict external contracts.
- **PATH** is the practical modern default: column aliases describe exact attributes (`@id`) and child elements (`Name/text()`).
- **EXPLICIT** maps `Tag` and `Parent` columns manually for unusual mixed-content legacy schemas.
- Always append `TYPE` when assigning the result to an `xml` variable or nesting subqueries so SQL Server preserves an actual `xml` value instead of an escaped string.

## Use Cases, Tradeoffs, and Failure Modes

- **Real gotcha 1 (`@` aliases in RAW and AUTO)**: In `FOR XML PATH`, `@id` creates an XML attribute. In `FOR XML RAW` and `FOR XML AUTO`, columns are already attributes by default; prefixing an alias with `@` encodes the symbol as `_x0040_id`. Always use plain column aliases in `RAW` and `AUTO`, and reserve `@` for `PATH`.
- **Real gotcha 2 (`Msg 1086` with `EXPLICIT` + `UNION ALL`)**: Assigning a `FOR XML EXPLICIT` query containing `UNION ALL` directly inside a subquery (`DECLARE @Xml xml = (SELECT ... UNION ALL ... FOR XML EXPLICIT, TYPE)`) fails on SQL Server with error 1086. Wrap the `UNION ALL` inside a derived table or CTE before applying `FOR XML EXPLICIT`, as shown in `src/03-demo-modes.sql`.
- **Null semantics**: Default `ELEMENTS` (equivalent to `ELEMENTS ABSENT`) omits `NULL` columns completely. Use `ELEMENTS XSINIL` when consumers distinguish missing elements from explicit null values.
- **Binary payloads**: `BINARY BASE64` expands payload size by roughly 33 percent. For large files or images, store blobs in object storage and emit a signed URL or identifier instead of embedding raw bytes in XML.
- **Azure SQL compatibility**: `FOR XML RAW`, `AUTO`, `PATH`, `EXPLICIT`, `TYPE`, `XSINIL`, and `BINARY BASE64` behave consistently across SQL Server 2022 and Azure SQL Database.



## Simple SQL Example

### Create one XML row

```sql
DECLARE @Xml XML = (
  SELECT
    1 AS [@Id],
    N'Bike Rack' AS [Name]
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

SELECT @Xml;
```

Expected result:

```text
<Products><Product Id="1"><Name>Bike Rack</Name></Product></Products>
```

### Add a real-case filter

```sql
DECLARE @Xml XML = (
  SELECT p.ProductId, p.ProductName
  FROM dbo.ForXmlProduct AS p
  WHERE p.CategoryId = 1
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

SELECT @Xml.exist('/Products/Product') AS HasProducts;
```

Expected result:

```text
HasProducts
1
```

### Verification

```sql
IF @Xml.exist('/Products/Product') = 1
  PRINT 'PASS: Products XML contains at least one row.';
```

The complete setup, all variants, assertions, and full captured evidence are in the [FOR XML lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Conclusion and References

Default to `FOR XML PATH` with `TYPE` for readable, contract-safe XML generation in SQL Server. Use `RAW` for simple flat exports, keep `EXPLICIT` only for legacy contracts that cannot be expressed cleanly in `PATH`, and guard every contract with XPath assertions in a disposable Docker lab.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
