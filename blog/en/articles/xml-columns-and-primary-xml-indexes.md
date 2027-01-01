# XML Columns, Primary XML Indexes, and Secondary XML Indexes

> Design hybrid relational and xml storage in SQL Server 2022, create primary and secondary XML indexes, and verify catalog metadata in Docker.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: XML, XML Index, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes

## Problem

Storing hierarchical payloads in `nvarchar(max)` forces SQL Server to re-parse raw text on every read and prevents well-formedness guarantees. Conversely, dumping every column into an unindexed `xml` column causes full XML shredding on every query, burning CPU and I/O as table volume grows.

The bounded design goal is a hybrid schema: keep stable lookup keys (`DocumentId`, `SearchKey`) in typed relational columns while storing the hierarchical payload in an `xml` column backed by a Primary XML Index and targeted Secondary XML Indexes (`PROPERTY` and `PATH`).

## Solution and Architecture

SQL Server's XML indexing hierarchy requires a clustered primary key on the base table, followed by one Primary XML Index (which shreds all tags, values, and paths into an internal node table), and then optional Secondary XML Indexes specialized per query pattern:

```mermaid
flowchart TD
  Table[(dbo.XmlDocumentProbe + Clustered PK)] --> Primary[Primary XML Index: all nodes]
  Primary --> Prop[Secondary FOR PROPERTY: multi-value reads]
  Primary --> Path[Secondary FOR PATH: exist() path predicates]
  Primary --> Val[Secondary FOR VALUE: wildcard value lookups]
```

- **Primary XML Index**: prerequisite for every secondary XML index; indexes every node in the XML column.
- **Secondary `FOR PROPERTY`**: accelerates reading multiple properties from a document when the base row is known (`Payload.value(...)`).
- **Secondary `FOR PATH`**: accelerates path-based filtering such as `Payload.exist('/Document/Status[.="Paid"]') = 1`.
- **Secondary `FOR VALUE`**: useful only when queries search for values without knowing the element path (for example `//*/text()[.="Paid"]`).

## Use Cases, Tradeoffs, and Failure Modes

- **Storage and write amplification**: A Primary XML Index can consume 2x to 5x the size of the raw XML column, and every `INSERT`, `UPDATE`, or `DELETE` must maintain the internal shredded node table. Never add XML indexes blindly on write-heavy append logs.
- **Alternative: persisted computed columns**: If you only filter on one or two stable scalar fields (such as `OrderId` or `Status`), promoting them to relational columns or indexing a schema-bound computed column is far smaller and faster than a full XML index.
- **Clustered PK requirement**: SQL Server rejects `CREATE PRIMARY XML INDEX` if the base table does not have a clustered primary key, or if `SET QUOTED_IDENTIFIER` / `ANSI_NULLS` / `ANSI_PADDING` / `ANSI_WARNINGS` / `ARITHABORT` / `CONCAT_NULL_YIELDS_NULL` are misconfigured.
- **Typed XML (XSD collections)**: Bind an XML Schema Collection only when schema validation inside the database is a hard requirement; evolving bound XSD schemas on large tables requires careful migration planning.
- **Azure SQL compatibility**: Primary and secondary XML indexes (as well as selective XML indexes) are supported in both SQL Server 2022 and Azure SQL Database.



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
## Conclusion and References

Keep stable filter keys in relational columns, reserve `xml` columns for genuinely hierarchical payloads, and add Primary plus targeted Secondary XML Indexes only after measuring the query pattern and storage overhead.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
