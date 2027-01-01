# Consultando e modificando XML com XQuery no SQL Server

> Leia, fragmente em linhas, modifique e consulte XML com namespaces no SQL Server 2022 usando query(), value(), exist(), nodes(), modify() e WITH XMLNAMESPACES.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: XQuery, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery

## Problema

Armazenar documentos XML no SQL Server não ajuda muito se as consultas precisarem puxar o payload inteiro para a aplicação ou recorrer a `LIKE '%tag%'` em texto puro. Pior ainda: quando um documento traz um namespace XML padrão (`xmlns="http://..."`), expressões XPath ingênuas retornam zero linhas em silêncio, sem disparar nenhum erro.

O objetivo deste laboratório é ler valores tipados, transformar nós repetidos em linhas relacionais, aplicar alterações atômicas via XML DML e resolver namespaces padrão e prefixados de forma reproduzível no SQL Server 2022.

## Solução e Arquitetura

O tipo nativo `xml` do SQL Server oferece cinco métodos XQuery complementares:

```mermaid
flowchart LR
  Doc[(Payload xml)] --> Read[query / value / exist]
  Doc --> Shred[nodes com CROSS APPLY]
  Doc --> Mutate[modify: replace / insert / delete]
  Doc --> Ns[WITH XMLNAMESPACES]
  Read --> Result[Valores T-SQL Tipados]
  Shred --> Result
  Mutate --> Updated[Documento xml Atualizado]
  Ns --> Result
```

- `query()` retorna fragmentos XML correspondentes à expressão XQuery.
- `value()` extrai um valor escalar convertido para um tipo T-SQL (exige singleton `[1]`).
- `exist()` retorna `1`, `0` ou `NULL` para filtrar documentos em cláusulas `WHERE`.
- `nodes()` fragmenta nós repetidos em um conjunto relacional com `CROSS APPLY`.
- `modify()` executa XML Data Modification Language (XML DML) diretamente em `SET` ou `UPDATE`.
- `WITH XMLNAMESPACES` associa namespaces padrão e prefixados antes da avaliação XPath.

## Casos de Uso, Tradeoffs e Limitações

- **Falha silenciosa com namespaces**: Se o XML declarar `xmlns="http://tempuri.org/"` e a consulta não declarar `WITH XMLNAMESPACES`, `.nodes()` retorna vazio sem levantar erro. Sempre inspecione o elemento raiz do documento real.
- **Opção obrigatória de sessão**: `SET QUOTED_IDENTIFIER ON` é mandatório para qualquer método do tipo `xml`.
- **Prefira `.exist()` no `WHERE`**: Filtrar com `.exist()` permite aproveitamento de índices XML e evita conversões de tipo em linhas descartadas.
- **Escopo de `.modify()`**: Cada chamada executa apenas uma operação XML DML por vez. Para transformações estruturais pesadas em documentos grandes, reconstrua o XML na aplicação ou com `FOR XML`.
- **Azure SQL**: Todos os métodos XQuery e `WITH XMLNAMESPACES` funcionam de forma idêntica no SQL Server 2022 e no Azure SQL Database.



## Reutilize Dois Documentos XML

Os exemplos usam `dbo.XQueryDocumentProbe`: o documento 1 tem `Heading=Reminder` e o documento 2 tem `Heading=Reply`.

## value(): Extraia um Escalar Tipado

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

## exist(): Teste se o Caminho Existe

```sql
SELECT DocumentId
FROM dbo.XQueryDocumentProbe
WHERE Payload.exist('/note[id="2"]') = 1;
```

```text
DocumentId
2
```

## nodes(): Transforme Nós em Linhas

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

## modify(): Substitua Texto e Atributo

```sql
DECLARE @Xml XML = N'<Wardrobe><Product Id="1">Nike</Product></Wardrobe>';
SET @Xml.modify('replace value of (/Wardrobe/Product/text())[1] with ("Adidas")');
SET @Xml.modify('replace value of (/Wardrobe/Product/@Id)[1] with ("4")');
SELECT @Xml;
```

```text
<Wardrobe><Product Id="4">Adidas</Product></Wardrobe>
```

## WITH XMLNAMESPACES: Leia Namespaces

Declare o namespace padrão e os prefixados antes do XPath:

```sql
WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/',
                    'http://tempuri2.org/' AS ns2)
SELECT regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
```

```text
Active
```

A configuração completa, os testes e todas as evidências estão no [laboratório de XQuery](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Artigos Relacionados

- [Gerando XML com FOR XML](/pt-br/articles/generating-xml-with-for-xml/)
- [Colunas XML e Índices XML](/pt-br/articles/xml-columns-and-primary-xml-indexes/)

## Conclusão e Referências

Combine `nodes()` e `value()` para extração tipada, `exist()` para filtros, `modify()` para ajustes pontuais e `WITH XMLNAMESPACES` sempre que houver URIs no documento. Automatizar essas asserções em Docker elimina surpresas silenciosas com caminhos XPath.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
