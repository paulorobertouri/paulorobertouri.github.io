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



## Ejemplo Corto Ejecutable

### Crear un resultado pequeño

```sql
CREATE PRIMARY XML INDEX IX_XmlDocument_Primary
ON dbo.XmlDocumentProbe(DocumentXml);
```

Resultado esperado:

```text
Primary index: 1
Secondary PROPERTY index: 1
PASS: XML indexes verified.
```

### Verificar el resultado

```sql
CREATE XML INDEX IX_XmlDocument_Property
ON dbo.XmlDocumentProbe(DocumentXml)
USING XML INDEX IX_XmlDocument_Primary
FOR PROPERTY;
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes).

## Conclusión y Referencias

Mantén las claves de búsqueda en columnas relacionales, usa `xml` para documentos jerárquicos reales y agrega índices XML solo cuando el patrón de consulta justifique su coste de almacenamiento y escritura.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-t-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
