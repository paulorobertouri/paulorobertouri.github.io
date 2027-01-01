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



## Exemplo Curto Executável

### Criar um pequeno resultado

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

### Verificar o resultado

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

IF @Xml.exist('/Catalog/Product[@Id=1]') = 1
  PRINT 'PASS: matching Product was found.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Conclusão e Referências

Combine `nodes()` e `value()` para extração tipada, `exist()` para filtros, `modify()` para ajustes pontuais e `WITH XMLNAMESPACES` sempre que houver URIs no documento. Automatizar essas asserções em Docker elimina surpresas silenciosas com caminhos XPath.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
