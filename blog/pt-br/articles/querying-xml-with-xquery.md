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



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-xquery.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/src/03-demo-xquery.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. Reading with query(), value(), exist(), and nodes() --';
SELECT
    probe.DocumentId,
    noteNode.value('id[1]', 'int') AS NoteId,
    noteNode.value('date[1]', 'date') AS EventDate,
    noteNode.value('from[1]/@mail', 'varchar(50)') AS SenderMail,
    noteNode.value('to[1]/@mail', 'varchar(50)') AS RecipientMail,
    noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode)
ORDER BY probe.DocumentId;

PRINT '-- 2. Modifying XML atomically with modify() --';
DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');
PRINT CAST(@InventoryXml AS nvarchar(max));

PRINT '-- 3. Querying XML with default and prefixed namespaces --';
DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT
    regionNode.value('@Name', 'varchar(25)') AS StateName,
    regionNode.value('@Code', 'char(2)') AS Abbreviation,
    regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @NoteXml xml =
(
    SELECT Payload.query('/note')
    FROM dbo.XQueryDocumentProbe
    WHERE DocumentId = 1
);

IF @NoteXml.value('(note/id)[1]', 'int') <> 1
   OR @NoteXml.value('(note/to)[1]/@mail', 'varchar(50)') <> 'maria@example.com'
   OR @NoteXml.exist('/note/date') <> 1
    THROW 50201, 'FAIL: XQuery read methods (query/value/exist) returned unexpected results.', 1;

DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');

IF @InventoryXml.exist('/Wardrobe/Product[@Id="4" and text()="Adidas"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[@Id="5" and text()="Reebok"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[text()="Puma"]') <> 0
    THROW 50202, 'FAIL: XQuery modify() insert, replace, or delete did not match expected state.', 1;

DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';
DECLARE @StatusName varchar(25);

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT @StatusName = regionNode.value('ns2:Status[1]', 'varchar(25)')
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);

IF @StatusName <> 'Active'
    THROW 50203, 'FAIL: WITH XMLNAMESPACES failed to resolve prefixed status element.', 1;

PRINT 'PASS: XQuery query(), value(), exist(), and nodes() verified.';
PRINT 'PASS: XQuery modify() replace, insert, and delete verified.';
PRINT 'PASS: WITH XMLNAMESPACES default and prefixed namespace resolution verified.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.XQueryDocumentProbe created with 2 XML notes.

=== src/03-demo-querying-xml-with-xquery.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. Reading with query(), value(), exist(), and nodes() --
DocumentId NoteId EventDate SenderMail RecipientMail Heading
---------- ------ --------- ---------- ------------- -------
1 1 2026-01-15 ana@example.com maria@example.com Reminder
2 2 2026-01-16 maria@example.com ana@example.com Reply
-- 2. Modifying XML atomically with modify() --
<Wardrobe><Product Id="4">Adidas</Product><Product Id="3">Freeway</Product><Product Id="5">Reebok</Product></Wardrobe>
-- 3. Querying XML with default and prefixed namespaces --
StateName Abbreviation StatusName
--------- ------------ ----------
Parana PR Active
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/querying-xml-with-xquery/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: XQuery query(), value(), exist(), and nodes() verified.
PASS: XQuery modify() replace, insert, and delete verified.
PASS: WITH XMLNAMESPACES default and prefixed namespace resolution verified.
```
## Conclusão e Referências

Combine `nodes()` e `value()` para extração tipada, `exist()` para filtros, `modify()` para ajustes pontuais e `WITH XMLNAMESPACES` sempre que houver URIs no documento. Automatizar essas asserções em Docker elimina surpresas silenciosas com caminhos XPath.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
