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
  Query[ForXmlCategory + ForXmlProduct] --> Raw[RAW: one element per row]
  Query --> Auto[AUTO: nested by joined tables]
  Query --> Path[PATH: explicit attributes and elements]
  Query --> Explicit[EXPLICIT: explicit Tag and Parent]
  Raw --> Result[XML result plus TYPE]
  Auto --> Result
  Path --> Result
  Explicit --> Result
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



## Reuse the Same Two Tables

The examples below use the same small scenario:

```sql
SELECT CategoryId, CategoryName
FROM dbo.ForXmlCategory;

SELECT ProductId, CategoryId, ProductName, MiddleName
FROM dbo.ForXmlProduct;
```

You will see categories such as `Accessories` and `Clothing`, plus products such as `Bike Rack` and `Bike Stand`. This makes it easy to compare only the XML mode that changed.

```text
Accessories (1) | Clothing (2)
Bike Rack (1) | Bike Stand (2) | Road Helmet (3)
```

## FOR XML RAW: One Element per Row

`RAW` gives you the simplest result. It produces one element for each row and uses column aliases as attributes by default.

```sql
SELECT
    ProductId AS id,
    ProductName,
    CategoryId
FROM dbo.ForXmlProduct
ORDER BY ProductId
FOR XML RAW('Product'), ROOT('Products'), TYPE;
```

The output keeps each product in a separate element:

```text
<Products>
  <Product id="1" ProductName="Bike Rack" CategoryId="1"/>
  <Product id="2" ProductName="Bike Stand" CategoryId="1"/>
</Products>
```

Use plain aliases for `RAW`. If you write `AS @id`, SQL Server may encode the `@` symbol as `_x0040_id`.

## FOR XML AUTO: Let JOIN Shape the XML

`AUTO` reads the table order and join shape, then creates nested elements.

```sql
SELECT
    category.CategoryName AS name,
    product.ProductName AS Product
FROM dbo.ForXmlCategory AS category
INNER JOIN dbo.ForXmlProduct AS product
    ON product.CategoryId = category.CategoryId
ORDER BY category.CategoryId, product.ProductId
FOR XML AUTO, ROOT('Catalog'), TYPE;
```

The result is organized by category:

```text
<Catalog>
  <category name="Accessories">
    <product Product="Bike Rack"/>
    <product Product="Bike Stand"/>
  </category>
  <category name="Clothing">
    <product Product="Road Helmet"/>
  </category>
</Catalog>
```

This is concise, but strict external contracts should not depend on hidden join inference.

## FOR XML PATH: Control Attributes and Elements

`PATH` is usually the best default for a contract. A column alias with `@` creates an attribute. An alias with `/text()` creates a child element.

```sql
SELECT
    product.ProductId AS '@id',
    product.ProductName AS 'Name/text()',
    category.CategoryName AS 'Category/text()'
FROM dbo.ForXmlProduct AS product
INNER JOIN dbo.ForXmlCategory AS category
    ON category.CategoryId = product.CategoryId
WHERE product.ProductId <= 2
FOR XML PATH('Product'), ROOT('Products'), TYPE;
```

The XML is explicit and easy to inspect:

```text
<Products>
  <Product id="1">
    <Name>Bike Rack</Name><Category>Accessories</Category>
  </Product>
  <Product id="2">
    <Name>Bike Stand</Name><Category>Accessories</Category>
  </Product>
</Products>
```

## FOR XML EXPLICIT: Use It Only When the Shape Needs It

`EXPLICIT` is more verbose, but it can describe unusual legacy or mixed structures. The `Tag` and `Parent` columns create the hierarchy.

```sql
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
    2, 1, category.CategoryId, NULL,
    product.ProductId, product.ProductName
FROM dbo.ForXmlCategory AS category
JOIN dbo.ForXmlProduct AS product
    ON product.CategoryId = category.CategoryId
FOR XML EXPLICIT, ROOT('Catalog'), TYPE;
```

The result has explicit category and product levels:

```text
<Catalog>
  <Category Id="1" Name="Accessories">
    <Product Id="1" Name="Bike Rack"/>
  </Category>
</Catalog>
```

Prefer `PATH` unless you must maintain an existing `EXPLICIT` contract.

## ELEMENTS ABSENT: Remove Null Columns

By default, `ELEMENTS` removes an element whose column value is `NULL`.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE;
```

The missing value leaves no `MiddleName` node:

```text
<Product>
  <ProductName>Bike Rack</ProductName>
</Product>
```

## ELEMENTS XSINIL: Represent a Null as an Element

`XSINIL` preserves the null as an element and adds the XML Schema instance marker.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE;
```

The consumer can now distinguish missing element data from an explicit null:

```text
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <ProductName>Bike Rack</ProductName>
  <MiddleName xsi:nil="true"/>
</Product>
```

Use `XSINIL` when the consumer needs the element in the contract.

## BINARY BASE64: Encode a Binary Column

Use `BINARY BASE64` only when the contract really needs the binary payload.

```sql
SELECT ProductId, Thumbnail
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), BINARY BASE64, TYPE;
```

The varbinary value becomes a text payload:

```text
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

For a real file or image, object storage and a signed URL are usually more practical than Base64 XML.

## Which Example Should You Use?

- Use `RAW` for a simple flat export.
- Use `AUTO` only when the join shape is acceptable and unlikely to change.
- Use `PATH` for controlled attributes and named child elements.
- Use `EXPLICIT` only for legacy contracts that require it.
- Use `ELEMENTS XSINIL` when null semantics are part of the contract.
- Use `BINARY BASE64` only for small binary values that the consumer explicitly expects.

The complete setup, every mode, assertions, and captured output are in the [FOR XML lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Related Articles

- [Querying XML with XQuery](/en/articles/querying-xml-with-xquery/)
- [XML Columns and Primary XML Indexes](/en/articles/xml-columns-and-primary-xml-indexes/)

## Conclusion and References

Default to `FOR XML PATH` with `TYPE` for readable, contract-safe XML generation in SQL Server. Use `RAW` for simple flat exports, keep `EXPLICIT` only for legacy contracts that cannot be expressed cleanly in `PATH`, and guard every contract with XPath assertions in a disposable Docker lab.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
