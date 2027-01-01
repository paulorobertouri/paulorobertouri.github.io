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
  Query[ForXmlCategory + ForXmlProduct] --> Raw[RAW: one element per row]
  Query --> Auto[AUTO: nested by joined tables]
  Query --> Path[PATH: explicit attributes and elements]
  Query --> Explicit[EXPLICIT: explicit Tag and Parent]
  Raw --> Result[XML result plus TYPE]
  Auto --> Result
  Path --> Result
  Explicit --> Result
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



## Reutiliza las Mismas Tablas

Estos ejemplos usan el mismo escenario de dos tablas pequeñas:

```sql
SELECT CategoryId, CategoryName
FROM dbo.ForXmlCategory;

SELECT ProductId, CategoryId, ProductName, MiddleName
FROM dbo.ForXmlProduct;
```

Verás categorías como `Accessories` y `Clothing`, además de productos como `Bike Rack` y `Bike Stand`. Así, solo cambia el modo XML que estamos observando.

```text
Accessories (1) | Clothing (2)
Bike Rack (1) | Bike Stand (2) | Road Helmet (3)
```

## FOR XML RAW: Un Elemento por Fila

`RAW` es la forma más directa. Cada fila se convierte en un elemento y las columnas son atributos por defecto.

```sql
SELECT ProductId AS id, ProductName, CategoryId
FROM dbo.ForXmlProduct
ORDER BY ProductId
FOR XML RAW('Product'), ROOT('Products'), TYPE;
```

Cada producto queda en su propio elemento:

```text
<Products>
  <Product id="1" ProductName="Bike Rack" CategoryId="1"/>
  <Product id="2" ProductName="Bike Stand" CategoryId="1"/>
</Products>
```

En `RAW`, usa aliases simples. Con `AS @id`, SQL Server puede codificar `@` como `_x0040_id`.

## FOR XML AUTO: Deja que el JOIN Defina la Jerarquía

`AUTO` usa el orden de las tablas y el JOIN para inferir la estructura.

```sql
SELECT category.CategoryName AS name,
       product.ProductName AS Product
FROM dbo.ForXmlCategory AS category
INNER JOIN dbo.ForXmlProduct AS product
  ON product.CategoryId = category.CategoryId
ORDER BY category.CategoryId, product.ProductId
FOR XML AUTO, ROOT('Catalog'), TYPE;
```

Los productos aparecen organizados por categoría:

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

Es compacto, pero no conviene basar contratos externos rígidos en inferencia implícita.

## FOR XML PATH: Controla Cada Atributo y Elemento

`PATH` suele ser la opción predeterminada. `@id` crea un atributo y `Name/text()` crea un elemento hijo.

```sql
SELECT product.ProductId AS '@id',
       product.ProductName AS 'Name/text()',
       category.CategoryName AS 'Category/text()'
FROM dbo.ForXmlProduct AS product
INNER JOIN dbo.ForXmlCategory AS category
  ON category.CategoryId = product.CategoryId
WHERE product.ProductId <= 2
FOR XML PATH('Product'), ROOT('Products'), TYPE;
```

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

## FOR XML EXPLICIT: Solo para Contratos Legados

`EXPLICIT` usa `Tag` y `Parent` para describir jerarquías poco habituales.

```sql
SELECT
  1 AS Tag, NULL AS Parent,
  category.CategoryId AS [Category!1!Id],
  category.CategoryName AS [Category!1!Name],
  NULL AS [Product!2!Id], NULL AS [Product!2!Name]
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

```text
<Catalog>
  <Category Id="1" Name="Accessories">
    <Product Id="1" Name="Bike Rack"/>
  </Category>
</Catalog>
```

Prefiere `PATH` salvo que tengas que mantener un contrato existente con `EXPLICIT`.

## ELEMENTS ABSENT: Elimina las Columnas Nulas

Con `ELEMENTS ABSENT`, una columna `NULL` no genera un elemento.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE;
```

```text
<Product>
  <ProductName>Bike Rack</ProductName>
</Product>
```

## ELEMENTS XSINIL: Conserva el Valor Nulo

Con `XSINIL`, el valor nulo queda representado por un elemento vacío y `xsi:nil="true"`.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE;
```

```text
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <ProductName>Bike Rack</ProductName>
  <MiddleName xsi:nil="true"/>
</Product>
```

Usa `XSINIL` cuando el consumidor necesita distinguir dato ausente de nulo explícito.

## BINARY BASE64: Codifica un Valor Binario

Usa `BINARY BASE64` solo cuando el contrato espere contenido binario dentro del XML.

```sql
SELECT ProductId, Thumbnail
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), BINARY BASE64, TYPE;
```

```text
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

Para archivos grandes, el almacenamiento de objetos y una URL firmada suelen ser mejores.

La configuración completa, los formatos, las pruebas y las evidencias están en el [laboratorio de FOR XML](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Artículos Relacionados

- [Consultar XML con XQuery](/es/articles/querying-xml-with-xquery/)
- [Columnas XML e Índices XML](/es/articles/xml-columns-and-primary-xml-indexes/)

## Conclusión y Referencias

Elige `FOR XML PATH` con `TYPE` como opción predeterminada para contratos XML mantenibles en SQL Server y valida cada esquema con aserciones XPath ejecutables en Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-for-xml-queries)
