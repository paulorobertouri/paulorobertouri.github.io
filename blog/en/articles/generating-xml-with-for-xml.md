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



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-modes.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/src/03-demo-modes.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. FOR XML RAW --';
DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName, CategoryId
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@RawXml AS nvarchar(max));

PRINT '-- 2. FOR XML AUTO --';
DECLARE @AutoXml xml =
(
    SELECT
        category.CategoryName AS name,
        product.ProductName AS Product
    FROM dbo.ForXmlCategory AS category
    INNER JOIN dbo.ForXmlProduct AS product
        ON product.CategoryId = category.CategoryId
    ORDER BY category.CategoryId, product.ProductId
    FOR XML AUTO, ROOT('Catalog'), TYPE
);
PRINT CAST(@AutoXml AS nvarchar(max));

PRINT '-- 3. FOR XML PATH --';
DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@PathXml AS nvarchar(max));

PRINT '-- 4. FOR XML EXPLICIT --';
DECLARE @ExplicitXml xml =
(
    SELECT
        Tag,
        Parent,
        [Category!1!Id],
        [Category!1!Name],
        [Product!2!Id],
        [Product!2!Name]
    FROM
    (
        SELECT
            1 AS Tag,
            NULL AS Parent,
            category.CategoryId AS [Category!1!Id],
            category.CategoryName AS [Category!1!Name],
            NULL AS [Product!2!Id],
            NULL AS [Product!2!Name]
        FROM dbo.ForXmlCategory AS category
        UNION ALL
        SELECT
            2,
            1,
            category.CategoryId,
            NULL,
            product.ProductId,
            product.ProductName
        FROM dbo.ForXmlCategory AS category
        INNER JOIN dbo.ForXmlProduct AS product
            ON product.CategoryId = category.CategoryId
    ) AS explicitRows
    ORDER BY [Category!1!Id], [Product!2!Id]
    FOR XML EXPLICIT, ROOT('Catalog'), TYPE
);
PRINT CAST(@ExplicitXml AS nvarchar(max));

PRINT '-- 5. ELEMENTS XSINIL and BINARY BASE64 --';
DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);
PRINT CAST(@XsiNilXml AS nvarchar(max));

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);
PRINT CAST(@Base64Xml AS nvarchar(max));
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);

DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);

DECLARE @AbsentXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE
);

DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE Thumbnail IS NOT NULL
    ORDER BY ProductId
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);

IF @RawXml.exist('/Products/Product[@id="1" and @ProductName="Bike Rack"]') <> 1
    THROW 50101, 'FAIL: FOR XML RAW did not produce expected Product attribute shape.', 1;

IF @PathXml.exist('/Products/Product[@id="1"]/Name[.="Bike Rack"]') <> 1
   OR @PathXml.exist('/Products/Product[@id="1"]/Category[.="Accessories"]') <> 1
    THROW 50102, 'FAIL: FOR XML PATH did not produce expected nested element shape.', 1;

IF CONVERT(nvarchar(max), @AbsentXml) LIKE '%MiddleName%'
    THROW 50103, 'FAIL: ELEMENTS ABSENT unexpectedly emitted NULL MiddleName element.', 1;

IF CONVERT(nvarchar(max), @XsiNilXml) NOT LIKE '%xsi:nil="true"%'
    THROW 50104, 'FAIL: ELEMENTS XSINIL did not emit xsi:nil="true" for NULL MiddleName.', 1;

IF @Base64Xml.value('count(/Product)', 'int') <> 2
   OR CONVERT(nvarchar(max), @Base64Xml) NOT LIKE '%R0lGODlh%'
    THROW 50105, 'FAIL: BINARY BASE64 did not encode expected GIF header bytes (R0lGODlh).', 1;

PRINT 'PASS: FOR XML RAW shape verified.';
PRINT 'PASS: FOR XML PATH nested elements verified.';
PRINT 'PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".';
PRINT 'PASS: BINARY BASE64 encodes varbinary payloads deterministically.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.ForXmlCategory (2 rows) and dbo.ForXmlProduct (3 rows) created.

=== src/03-demo-modes.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. FOR XML RAW --
<Products><Product id="1" ProductName="Bike Rack" CategoryId="1"/><Product id="2" ProductName="Bike Stand" CategoryId="1"/><Product id="3" ProductName="Road Helmet" CategoryId="2"/></Products>
-- 2. FOR XML AUTO --
<Catalog><category name="Accessories"><product Product="Bike Rack"/><product Product="Bike Stand"/></category><category name="Clothing"><product Product="Road Helmet"/></category></Catalog>
-- 3. FOR XML PATH --
<Products><Product id="1"><Name>Bike Rack</Name><Category>Accessories</Category></Product><Product id="2"><Name>Bike Stand</Name><Category>Accessories</Category></Product><Product id="3"><Name>Road Helmet</Name><Category>Clothing</Category></Product></Products>
-- 4. FOR XML EXPLICIT --
<Catalog><Category Id="1" Name="Accessories"><Product Id="1" Name="Bike Rack"/><Product Id="2" Name="Bike Stand"/></Category><Category Id="2" Name="Clothing"><Product Id="3" Name="Road Helmet"/></Category></Catalog>
-- 5. ELEMENTS XSINIL and BINARY BASE64 --
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><ProductName>Bike Rack</ProductName><MiddleName xsi:nil="true"/></Product>
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: FOR XML RAW shape verified.
PASS: FOR XML PATH nested elements verified.
PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".
PASS: BINARY BASE64 encodes varbinary payloads deterministically.
```
## Conclusion and References

Default to `FOR XML PATH` with `TYPE` for readable, contract-safe XML generation in SQL Server. Use `RAW` for simple flat exports, keep `EXPLICIT` only for legacy contracts that cannot be expressed cleanly in `PATH`, and guard every contract with XPath assertions in a disposable Docker lab.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
