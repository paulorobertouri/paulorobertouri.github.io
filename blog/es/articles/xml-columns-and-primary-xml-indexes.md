# Columnas XML e índices XML primarios y secundarios

> Diseña almacenamiento híbrido relacional y xml en SQL Server 2022, crea índices XML primarios y secundarios y verifica los metadatos en Docker.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: XML, XML Index, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes

## Problema

Guardar payloads jerárquicos en `nvarchar(max)` obliga a SQL Server a analizar el texto en cada consulta y elimina la garantía de XML bien formado. En el extremo opuesto, colocar todo en una columna `xml` sin índices dispara el análisis completo del documento en cada lectura.

El objetivo es un diseño híbrido: mantener claves estables (`DocumentId`, `SearchKey`) en columnas relacionales y almacenar la jerarquía en una columna `xml` respaldada por un Índice XML Primario e índices secundarios `PROPERTY` y `PATH`.

## Solución y Arquitectura

```mermaid
flowchart TD
  Table[(dbo.XmlDocumentProbe + PK Clustered)] --> Primary[Índice XML Primario: todos los nodos]
  Primary --> Prop[Secundario FOR PROPERTY: múltiples propiedades]
  Primary --> Path[Secundario FOR PATH: filtros exist() por ruta]
  Primary --> Val[Secundario FOR VALUE: búsqueda por valor]
```

- **Índice XML Primario**: requisito obligatorio para crear índices secundarios.
- **Secundario `FOR PROPERTY`**: acelera lecturas de varios valores por fila.
- **Secundario `FOR PATH`**: acelera predicados `.exist()` basados en rutas XPath exactas.

## Casos de Uso, Compensaciones y Limitaciones

- **Tamaño y coste de escritura**: Un índice XML primario suele ocupar entre 2x y 5x el tamaño del XML original y añade coste a cada escritura.
- **Alternativa relacional**: Si solo filtras por uno o dos campos estables, promuévelos a columnas relacionales o columnas calculadas persistidas.
- **Clave primaria clustered**: Es obligatoria en la tabla base antes de crear el índice XML primario.
- **Azure SQL**: Compatible tanto en SQL Server 2022 como en Azure SQL Database.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-storage.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/src/03-demo-storage.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. Reading scalar properties from indexed XML column --';
SELECT
    DocumentId,
    Payload.value('(Document/OrderId)[1]', 'int') AS OrderId,
    Payload.value('(Document/Status)[1]', 'nvarchar(20)') AS StatusName,
    Payload.value('(Document/Total)[1]', 'decimal(10, 2)') AS TotalAmount,
    SearchKey
FROM dbo.XmlDocumentProbe
ORDER BY DocumentId;

PRINT '-- 2. Filtering with exist() and shredding with nodes() --';
SELECT
    doc.DocumentId,
    node.value('OrderId[1]', 'int') AS OrderId,
    node.value('Status[1]', 'nvarchar(20)') AS StatusName,
    node.value('Total[1]', 'decimal(10, 2)') AS TotalAmount
FROM dbo.XmlDocumentProbe AS doc
CROSS APPLY doc.Payload.nodes('/Document') AS shredded(node)
WHERE doc.Payload.exist('/Document/Status[.="Paid"]') = 1
ORDER BY doc.DocumentId;

PRINT '-- 3. Inspecting created XML indexes in sys.xml_indexes --';
SELECT
    name AS IndexName,
    xml_index_type_description AS IndexKind,
    secondary_type_desc AS SecondaryType
FROM sys.xml_indexes
WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
ORDER BY xml_index_type, name;
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @PaidCount int =
(
    SELECT COUNT(*)
    FROM dbo.XmlDocumentProbe
    WHERE Payload.exist('/Document/Status[.="Paid"]') = 1
);

IF @PaidCount <> 2
    THROW 50301, 'FAIL: Expected 2 Paid XML documents.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload'
)
    THROW 50302, 'FAIL: Missing Primary XML index.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload_Property'
      AND secondary_type = 'R'
)
    THROW 50303, 'FAIL: Missing Secondary PROPERTY XML index.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload_Path'
      AND secondary_type = 'P'
)
    THROW 50304, 'FAIL: Missing Secondary PATH XML index.', 1;

PRINT 'PASS: XML exist() filtering matched 2 Paid documents.';
PRINT 'PASS: Primary, Secondary PROPERTY, and Secondary PATH XML indexes verified in sys.xml_indexes.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.XmlDocumentProbe (3 rows) with primary, PROPERTY, and PATH XML indexes.

=== src/03-demo-storage.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. Reading scalar properties from indexed XML column --
DocumentId OrderId StatusName TotalAmount SearchKey
---------- ------- ---------- ----------- ---------
1 1001 Paid 49.90 1001
2 1002 Pending 89.90 1002
3 1003 Paid 125.00 1003
-- 2. Filtering with exist() and shredding with nodes() --
DocumentId OrderId StatusName TotalAmount
---------- ------- ---------- -----------
1 1001 Paid 49.90
3 1003 Paid 125.00
-- 3. Inspecting created XML indexes in sys.xml_indexes --
IndexName IndexKind SecondaryType
--------- --------- -------------
IX_XmlDocumentProbe_Payload PRIMARY_XML NULL
IX_XmlDocumentProbe_Payload_Path SECONDARY_XML PATH
IX_XmlDocumentProbe_Payload_Property SECONDARY_XML PROPERTY
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: XML exist() filtering matched 2 Paid documents.
PASS: Primary, Secondary PROPERTY, and Secondary PATH XML indexes verified in sys.xml_indexes.
```
## Conclusión y Referencias

Mantén las claves de búsqueda en columnas relacionales, usa `xml` para documentos jerárquicos reales y agrega índices XML solo cuando el patrón de consulta justifique su coste de almacenamiento y escritura.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-t-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
