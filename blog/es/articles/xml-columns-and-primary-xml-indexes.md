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
  Table[dbo.XmlDocumentProbe + Clustered PK] --> Primary[PRIMARY XML Index]
  Primary --> Property[Secondary FOR PROPERTY]
  Primary --> Path[Secondary FOR PATH]
  Property --> Reads[value() for known properties]
  Path --> Filters[exist() for status paths]
```

- **Índice XML Primario**: requisito obligatorio para crear índices secundarios.
- **Secundario `FOR PROPERTY`**: acelera lecturas de varios valores por fila.
- **Secundario `FOR PATH`**: acelera predicados `.exist()` basados en rutas XPath exactas.

## Casos de Uso, Compensaciones y Limitaciones

- **Tamaño y coste de escritura**: Un índice XML primario suele ocupar entre 2x y 5x el tamaño del XML original y añade coste a cada escritura.
- **Alternativa relacional**: Si solo filtras por uno o dos campos estables, promuévelos a columnas relacionales o columnas calculadas persistidas.
- **Clave primaria clustered**: Es obligatoria en la tabla base antes de crear el índice XML primario.
- **Azure SQL**: Compatible tanto en SQL Server 2022 como en Azure SQL Database.



## Reutiliza los Mismos Tres Documentos

```sql
SELECT DocumentId, SearchKey
FROM dbo.XmlDocumentProbe;
```

```text
1 | 1001 | Paid | 49.90
2 | 1002 | Pending | 89.90
3 | 1003 | Paid | 125.00
```

## PRIMARY: Crea el Índice XML Principal

```sql
CREATE PRIMARY XML INDEX IX_XmlDocumentProbe_Payload
ON dbo.XmlDocumentProbe(Payload);
```

```text
IX_XmlDocumentProbe_Payload | PRIMARY_XML
```

## PROPERTY: Crea un Índice Secundario por Propiedad

```sql
CREATE XML INDEX IX_XmlDocumentProbe_Payload_Property
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PROPERTY;
```

## PATH: Filtra Elementos con exist()

```sql
CREATE XML INDEX IX_XmlDocumentProbe_Payload_Path
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PATH;

SELECT DocumentId
FROM dbo.XmlDocumentProbe
WHERE Payload.exist('/Document/Status[.="Paid"]') = 1;
```

```text
1
3
```

## value(): Lee Valores Tipados

```sql
SELECT DocumentId,
       Payload.value('(Document/OrderId)[1]', 'int') AS OrderId,
       Payload.value('(Document/Status)[1]', 'nvarchar(20)') AS StatusName
FROM dbo.XmlDocumentProbe;
```

```text
1 | 1001 | Paid
2 | 1002 | Pending
3 | 1003 | Paid
```

La configuración completa y todas las evidencias están en el [laboratorio de índices XML](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes).

## Artículos Relacionados

- [Generar XML con FOR XML](/es/articles/generating-xml-with-for-xml/)
- [Consultar XML con XQuery](/es/articles/querying-xml-with-xquery/)

## Conclusión y Referencias

Mantén las claves de búsqueda en columnas relacionales, usa `xml` para documentos jerárquicos reales y agrega índices XML solo cuando el patrón de consulta justifique su coste de almacenamiento y escritura.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-t-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
