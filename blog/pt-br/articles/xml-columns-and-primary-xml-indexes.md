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
  Table[dbo.XmlDocumentProbe + Clustered PK] --> Primary[PRIMARY XML Index]
  Primary --> Property[Secondary FOR PROPERTY]
  Primary --> Path[Secondary FOR PATH]
  Property --> Reads[value() for known properties]
  Path --> Filters[exist() for status paths]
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



## Reutilize os Mesmos Três Documentos

```sql
SELECT DocumentId, SearchKey
FROM dbo.XmlDocumentProbe;
```

```text
1 | 1001 | Paid | 49.90
2 | 1002 | Pending | 89.90
3 | 1003 | Paid | 125.00
```

## PRIMARY: Crie o Índice XML Principal

```sql
CREATE PRIMARY XML INDEX IX_XmlDocumentProbe_Payload
ON dbo.XmlDocumentProbe(Payload);
```

```text
IX_XmlDocumentProbe_Payload | PRIMARY_XML
```

## PROPERTY: Crie um Índice Secundário por Propriedade

```sql
CREATE XML INDEX IX_XmlDocumentProbe_Payload_Property
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PROPERTY;
```

## PATH: Filtre Elementos com exist()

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

## value(): Leia Valores Tipados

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

A configuração completa e todas as evidências estão no [laboratório de índices XML](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes).

## Artigos Relacionados

- [Gerando XML com FOR XML](/pt-br/articles/generating-xml-with-for-xml/)
- [Consultando XML com XQuery](/pt-br/articles/querying-xml-with-xquery/)

## Conclusão e Referências

Mantenha chaves de busca estáveis em colunas relacionais, use `xml` apenas para hierarquias reais e adicione índices XML primários e secundários somente quando o padrão de leitura compensar o custo de armazenamento e escrita.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
