# Consultar y modificar XML con XQuery en SQL Server

> Lee, descompone en filas, modifica y consulta XML con espacios de nombres en SQL Server 2022 usando query(), value(), exist(), nodes(), modify() y WITH XMLNAMESPACES.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: XQuery, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery

## Problema

Almacenar documentos XML en SQL Server sirve de poco si las consultas dependen de búsquedas `LIKE` sobre texto o descargan documentos enteros a la aplicación. Además, cuando un XML declara un espacio de nombres predeterminado (`xmlns="http://..."`), las rutas XPath sin `WITH XMLNAMESPACES` devuelven cero filas en silencio.

El objetivo es extraer valores tipados, convertir nodos repetidos en filas, aplicar cambios atómicos con XML DML y resolver espacios de nombres de forma verificable en SQL Server 2022.

## Solución y Arquitectura

```mermaid
flowchart LR
  Doc[(Payload xml)] --> Read[query / value / exist]
  Doc --> Shred[nodes con CROSS APPLY]
  Doc --> Mutate[modify: replace / insert / delete]
  Doc --> Ns[WITH XMLNAMESPACES]
  Read --> Result[Valores T-SQL Tipados]
  Shred --> Result
  Mutate --> Updated[Documento xml Actualizado]
  Ns --> Result
```

- `query()` devuelve fragmentos XML.
- `value()` extrae un valor escalar tipado (requiere `[1]`).
- `exist()` evalúa predicados booleanos en `WHERE`.
- `nodes()` transforma nodos repetidos en filas mediante `CROSS APPLY`.
- `modify()` aplica operaciones XML DML (`replace value of`, `insert`, `delete`).
- `WITH XMLNAMESPACES` enlaza espacios de nombres predeterminados y con prefijo.

## Casos de Uso, Compensaciones y Limitaciones

- **Espacios de nombres silenciosos**: Omitir `WITH XMLNAMESPACES` sobre XML con `xmlns` devuelve conjuntos vacíos sin lanzar error.
- **Opción obligatoria**: `SET QUOTED_IDENTIFIER ON` es requerido para todos los métodos del tipo `xml`.
- **Filtrado**: Prefiere `.exist()` sobre `.value()` dentro de `WHERE` para aprovechar índices XML.
- **Alcance de `.modify()`**: Cada llamada ejecuta una sola operación XML DML.
- **Azure SQL**: Todos los métodos XQuery funcionan igual en SQL Server 2022 y Azure SQL Database.



## Ejemplo Corto Ejecutable

### Crear un resultado pequeño

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

SELECT @Xml.value('(Catalog/Product/@Id)[1]', 'INT') AS ProductId,
       @Xml.value('(Catalog/Product/Name)[1]', 'NVARCHAR(100)') AS ProductName;
```

Resultado esperado:

```text
1 | Bike Rack
PASS: matching Product was found.
```

### Verificar el resultado

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

IF @Xml.exist('/Catalog/Product[@Id=1]') = 1
  PRINT 'PASS: matching Product was found.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Conclusión y Referencias

Combina `nodes()` y `value()` para lectura estructurada, `exist()` para filtros, `modify()` para actualizaciones puntuales y `WITH XMLNAMESPACES` cuando existan URIs en el documento.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
