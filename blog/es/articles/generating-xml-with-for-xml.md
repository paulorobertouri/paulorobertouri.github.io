# Generar XML con FOR XML en SQL Server

> Genera XML determinista en SQL Server 2022 con RAW, AUTO, PATH, EXPLICIT, XSINIL y BINARY BASE64, con laboratorio Docker independiente y evidencias reales.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: FOR XML, XML, T-SQL, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml

## Problema

Muchas integraciones empresariales exigen contratos XML estrictos: mensajes SOAP, documentos fiscales, interfaces ERP heredadas y mensajes de Service Broker. Concatenar cadenas en T-SQL falla ante caracteres reservados (`<`, `&`, `"`), pierde la semántica de valores `NULL` y oculta regresiones estructurales.

La cláusula `FOR XML` de SQL Server resuelve el escape, la tipificación, los nulos y la codificación Base64 dentro del propio motor. La clave consiste en seleccionar el modo adecuado (`RAW`, `AUTO`, `PATH` o `EXPLICIT`) y verificar el contrato mediante pruebas automáticas.

## Solución y Arquitectura

```mermaid
flowchart LR
  Rows[(ForXmlCategory + ForXmlProduct)] --> Raw[RAW: un elemento por fila]
  Rows --> Auto[AUTO: jerarquía inferida por JOIN]
  Rows --> Path[PATH: rutas XPath explícitas]
  Rows --> Explicit[EXPLICIT: tabla universal Tag/Parent]
  Raw --> Xml[XML tipado con TYPE]
  Auto --> Xml
  Path --> Xml
  Explicit --> Xml
```

- **RAW** emite un elemento plano por fila.
- **AUTO** deduce la jerarquía según el orden de las uniones `JOIN`, lo cual resulta práctico para exportaciones rápidas pero frágil para contratos externos.
- **PATH** es el estándar moderno recomendado: controla atributos (`@id`) y nodos hijos (`Name/text()`) con claridad.
- **EXPLICIT** usa columnas `Tag` y `Parent` para esquemas heredados complejos.
- Usa siempre `TYPE` al asignar el XML a variables o anidar subconsultas.

## Casos de Uso, Compensaciones y Trampas Reales

- **Trampa real 1 (alias `@` en RAW y AUTO)**: En `PATH`, `@id` crea un atributo. En `RAW` y `AUTO`, las columnas ya se emiten como atributos; anteponer `@` codifica el símbolo como `_x0040_id`.
- **Trampa real 2 (`Msg 1086` con `EXPLICIT` + `UNION ALL`)**: Asignar `FOR XML EXPLICIT` con `UNION ALL` dentro de una subconsulta lanza el error 1086. Envuelve el `UNION ALL` en una tabla derivada o CTE antes de aplicar `FOR XML EXPLICIT`.
- **Valores nulos y binarios**: `ELEMENTS ABSENT` omite nodos nulos, `ELEMENTS XSINIL` genera `xsi:nil="true"`, y `BINARY BASE64` incrementa el tamaño del payload en un 33% aproximado.
- **Azure SQL**: Todos los modos mostrados funcionan de manera equivalente en SQL Server 2022 y Azure SQL Database.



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
## Conclusión y Referencias

Elige `FOR XML PATH` con `TYPE` como opción predeterminada para contratos XML mantenibles en SQL Server y valida cada esquema con aserciones XPath ejecutables en Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-for-xml-queries)
