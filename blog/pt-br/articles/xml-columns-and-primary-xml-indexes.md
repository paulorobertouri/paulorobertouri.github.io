# Colunas XML, índices XML primários e secundários

> Projete armazenamento híbrido relacional e xml no SQL Server 2022, crie índices XML primários e secundários e valide os metadados no Docker.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: XML, XML Index, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes

## Problema

Gravar documentos hierárquicos em `nvarchar(max)` obriga o SQL Server a reprocessar o texto em toda leitura e elimina garantias de XML bem-formado. Por outro lado, jogar todos os campos em uma coluna `xml` sem estratégia de indexação dispara shredding completo a cada consulta, consumindo CPU e I/O conforme a tabela cresce.

A solução prática é um modelo híbrido: manter chaves estáveis (`DocumentId`, `SearchKey`) em colunas relacionais tipadas e guardar o documento hierárquico em uma coluna `xml` apoiada por um Índice XML Primário e índices XML Secundários (`PROPERTY` e `PATH`).

## Solução e Arquitetura

A hierarquia de índices XML exige uma chave primária clustered na tabela base, um Índice XML Primário (que decompõe tags, valores e caminhos em uma tabela interna de nós) e índices secundários especializados por padrão de consulta:

```mermaid
flowchart TD
  Table[(dbo.XmlDocumentProbe + PK Clustered)] --> Primary[Índice XML Primário: todos os nós]
  Primary --> Prop[Secundário FOR PROPERTY: leitura de múltiplos campos]
  Primary --> Path[Secundário FOR PATH: predicados exist() por caminho]
  Primary --> Val[Secundário FOR VALUE: buscas por valor sem caminho fixo]
```

- **Índice XML Primário**: pré-requisito para qualquer índice secundário; indexa todos os nós do XML.
- **Secundário `FOR PROPERTY`**: acelera leitura de múltiplas propriedades (`Payload.value(...)`) a partir da linha base.
- **Secundário `FOR PATH`**: acelera filtros por caminho exato como `Payload.exist('/Document/Status[.="Paid"]') = 1`.
- **Secundário `FOR VALUE`**: útil apenas quando a consulta busca valores sem conhecer o caminho completo.

## Casos de Uso, Tradeoffs e Limitações

- **Amplificação de espaço e escrita**: Um Índice XML Primário costuma ocupar de 2x a 5x o tamanho do XML bruto e penaliza `INSERT`, `UPDATE` e `DELETE`. Evite índices XML em tabelas de log com escrita intensa.
- **Alternativa com colunas promovidas**: Se você filtra apenas por um ou dois campos escalares estáveis (`OrderId`, `Status`), promovê-los a colunas relacionais ou colunas calculadas persistidas gera índices muito menores e mais rápidos.
- **Pré-requisito de PK clustered**: Sem chave primária clustered na tabela base, o `CREATE PRIMARY XML INDEX` falha imediatamente.
- **XML tipado (XSD)**: Vincule XML Schema Collection apenas quando validação estrutural dentro do banco for requisito real; evoluir XSDs em tabelas grandes exige planejamento de migração.
- **Azure SQL**: Índices XML primários e secundários são suportados no SQL Server 2022 e no Azure SQL Database.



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
## Conclusão e Referências

Mantenha chaves de busca estáveis em colunas relacionais, use `xml` apenas para hierarquias reais e adicione índices XML primários e secundários somente quando o padrão de leitura compensar o custo de armazenamento e escrita.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
