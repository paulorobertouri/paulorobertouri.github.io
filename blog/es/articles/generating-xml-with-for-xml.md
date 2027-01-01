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



## Ejemplo Corto Ejecutable

### Crear un resultado pequeño

```sql
DECLARE @Xml XML = (
  SELECT 1 AS [@Id], N'Bike Rack' AS [Name]
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

SELECT @Xml;
```

Resultado esperado:

```text
<Products><Product Id="1"><Name>Bike Rack</Name></Product></Products>
PASS: one Product XML row exists.
```

### Verificar el resultado

```sql
DECLARE @Xml XML = (
  SELECT 1 AS [@Id], N'Bike Rack' AS [Name]
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

IF @Xml.exist('/Products/Product') = 1
  PRINT 'PASS: one Product XML row exists.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Conclusión y Referencias

Elige `FOR XML PATH` con `TYPE` como opción predeterminada para contratos XML mantenibles en SQL Server y valida cada esquema con aserciones XPath ejecutables en Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-for-xml-queries)
