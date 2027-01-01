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



## Reutiliza Dos Documentos XML

Los ejemplos usan `dbo.XQueryDocumentProbe`: el documento 1 tiene `Heading=Reminder` y el documento 2 tiene `Heading=Reply`.

## value(): Extrae un Escalar Tipado

```sql
SELECT
  probe.DocumentId,
  noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
1 | Reminder
2 | Reply
```

## exist(): Comprueba si Existe una Ruta

```sql
SELECT DocumentId
FROM dbo.XQueryDocumentProbe
WHERE Payload.exist('/note[id="2"]') = 1;
```

```text
DocumentId
2
```

## nodes(): Convierte Nodos en Filas

```sql
SELECT
  probe.DocumentId,
  noteNode.value('date[1]', 'date') AS EventDate
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
1 | 2026-01-15
2 | 2026-01-16
```

## modify(): Reemplaza Texto y Atributo

```sql
DECLARE @Xml XML = N'<Wardrobe><Product Id="1">Nike</Product></Wardrobe>';
SET @Xml.modify('replace value of (/Wardrobe/Product/text())[1] with ("Adidas")');
SET @Xml.modify('replace value of (/Wardrobe/Product/@Id)[1] with ("4")');
SELECT @Xml;
```

```text
<Wardrobe><Product Id="4">Adidas</Product></Wardrobe>
```

## WITH XMLNAMESPACES: Lee Espacios de Nombres

Declara el namespace predeterminado y los prefijos antes de evaluar XPath:

```sql
WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/',
                    'http://tempuri2.org/' AS ns2)
SELECT regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
```

```text
Active
```

La configuración completa, las pruebas y las evidencias están en el [laboratorio de XQuery](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Artículos Relacionados

- [Generar XML con FOR XML](/es/articles/generating-xml-with-for-xml/)
- [Columnas XML e Índices XML](/es/articles/xml-columns-and-primary-xml-indexes/)

## Conclusión y Referencias

Combina `nodes()` y `value()` para lectura estructurada, `exist()` para filtros, `modify()` para actualizaciones puntuales y `WITH XMLNAMESPACES` cuando existan URIs en el documento.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
