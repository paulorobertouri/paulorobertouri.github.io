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
  Table[dbo.XmlDocumentProbe + Clustered PK] --> Primary[PRIMARY XML Index]
  Primary --> Property[Secondary FOR PROPERTY]
  Primary --> Path[Secondary FOR PATH]
  Property --> Reads[value() for known properties]
  Path --> Filters[exist() for status paths]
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



## Reuse One XML Document Table

The lab uses three documents with stable `DocumentId` and `SearchKey` columns:

```sql
SELECT DocumentId, SearchKey
FROM dbo.XmlDocumentProbe;
```

Each `Payload` contains `OrderId`, `Status`, and `Total`:

```text
1 | 1001 | Paid | 49.90
2 | 1002 | Pending | 89.90
3 | 1003 | Paid | 125.00
```

## Create the Primary XML Index

The primary index builds the internal node table for all XML paths and values.

```sql
CREATE PRIMARY XML INDEX IX_XmlDocumentProbe_Payload
ON dbo.XmlDocumentProbe(Payload);
```

It is required before creating any secondary XML index:

```text
IX_XmlDocumentProbe_Payload | PRIMARY_XML
```

## Read Typed Scalar Properties

Use `value()` to project XML elements into typed T-SQL columns.

```sql
SELECT
  DocumentId,
  Payload.value('(Document/OrderId)[1]', 'int') AS OrderId,
  Payload.value('(Document/Status)[1]', 'nvarchar(20)') AS StatusName
FROM dbo.XmlDocumentProbe;
```

```text
1 | 1001 | Paid
2 | 1002 | Pending
3 | 1003 | Paid
```

## Filter with exist() and a Secondary PATH Index

Create a PATH index for repeated path predicates:

```sql
CREATE XML INDEX IX_XmlDocumentProbe_Payload_Path
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PATH;
```

Then filter rows with `exist()`:

```sql
SELECT DocumentId
FROM dbo.XmlDocumentProbe
WHERE Payload.exist('/Document/Status[.= "Paid"]') = 1;
```

```text
1
3
```

## Shred Documents with nodes()

Use `nodes()` when one XML document should become one or more relational rows.

```sql
SELECT
  doc.DocumentId,
  node.value('OrderId[1]', 'int') AS OrderId,
  node.value('Status[1]', 'nvarchar(20)') AS StatusName
FROM dbo.XmlDocumentProbe AS doc
CROSS APPLY doc.Payload.nodes('/Document') AS shredded(node);
```

```text
1 | 1001 | Paid
2 | 1002 | Pending
3 | 1003 | Paid
```

## Create a Secondary PROPERTY Index

Use `FOR PROPERTY` when a known base row needs multiple XML property values.

```sql
CREATE XML INDEX IX_XmlDocumentProbe_Payload_Property
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PROPERTY;
```

Inspect all XML indexes in `sys.xml_indexes`:

```sql
SELECT name, xml_index_type_description, secondary_type_desc
FROM sys.xml_indexes
WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe');
```

```text
IX_XmlDocumentProbe_Payload        | PRIMARY_XML | NULL
IX_XmlDocumentProbe_Payload_Path   | SECONDARY_XML | PATH
IX_XmlDocumentProbe_Payload_Property | SECONDARY_XML | PROPERTY
```

The complete setup, scalar reads, filtering, shredding, and index verification are in the [XML index lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes).

## Related Articles

- [Generating XML with FOR XML](/en/articles/generating-xml-with-for-xml/)
- [Querying XML with XQuery](/en/articles/querying-xml-with-xquery/)

## Conclusion and References

Keep stable filter keys in relational columns, reserve `xml` columns for genuinely hierarchical payloads, and add Primary plus targeted Secondary XML Indexes only after measuring the query pattern and storage overhead.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
