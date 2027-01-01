# Gerando XML com FOR XML no SQL Server

> Gere XML determinístico no SQL Server 2022 com RAW, AUTO, PATH, EXPLICIT, XSINIL e BINARY BASE64, com laboratório Docker independente e evidências reais.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: FOR XML, XML, T-SQL, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml

## Problema

Consultas relacionais resolvem a maior parte das integrações, mas diversos contratos corporativos ainda exigem XML estrito: integrações SOAP, documentos fiscais (como NF-e), feeds legados de ERP e mensagens do Service Broker. Montar XML concatenando strings em T-SQL quebra com caracteres especiais (`<`, `&`, `"`), perde a semântica de valores `NULL` e gera regressões silenciosas quando o layout muda.

A cláusula `FOR XML` do SQL Server resolve escape, tipagem, nulos e codificação Base64 direto no motor. O ponto crítico é escolher o modo certo (`RAW`, `AUTO`, `PATH` ou `EXPLICIT`) e garantir que a estrutura gerada continue válida com testes automatizados.

## Solução e Arquitetura

Cada modo de `FOR XML` equilibra concisão e controle explícito de hierarquia:

```mermaid
flowchart LR
  Rows[(ForXmlCategory + ForXmlProduct)] --> Raw[RAW: um elemento por linha]
  Rows --> Auto[AUTO: hierarquia inferida por JOIN]
  Rows --> Path[PATH: caminhos XPath explícitos]
  Rows --> Explicit[EXPLICIT: tabela universal Tag/Parent]
  Raw --> Xml[XML tipado com TYPE]
  Auto --> Xml
  Path --> Xml
  Explicit --> Xml
```

- **RAW** gera um elemento por linha (atributos por padrão, ou elementos filhos com `ELEMENTS`).
- **AUTO** infere o aninhamento pela ordem dos `JOIN`s; é rápido para exportações simples, mas frágil para contratos externos rígidos.
- **PATH** é o padrão moderno recomendado: os aliases definem atributos (`@id`) e elementos filhos (`Name/text()`) sem ambiguidade.
- **EXPLICIT** usa colunas `Tag` e `Parent` para layouts legados com regras incomuns de conteúdo misto.
- Sempre inclua `TYPE` ao atribuir o resultado a uma variável `xml` ou compor subconsultas para manter o tipo nativo `xml` em vez de uma string escapada.

z de depender de capturas de tela, os testes validam predicados XPath exatos com `exist()`, confirmam que `ELEMENTS ABSENT` omite nulos enquanto `ELEMENTS XSINIL` gera `xsi:nil="true"` e verificam que `BINARY BASE64` codifica o cabeçalho `GIF89a` (`0x474946383961`) como `R0lGODlh`:

## Casos de Uso, Tradeoffs e Pegadinhas Reais

- **Pegadinha real 1 (aliases com `@` em RAW e AUTO)**: No `FOR XML PATH`, `@id` cria um atributo XML. Já em `RAW` e `AUTO`, as colunas já viram atributos por padrão; usar `@id` faz o SQL Server escapar o caractere como `_x0040_id`. Use aliases normais (`AS id`) em `RAW` e `AUTO`, reservando `@` para `PATH`.
- **Pegadinha real 2 (`Msg 1086` com `EXPLICIT` + `UNION ALL`)**: Atribuir uma consulta `FOR XML EXPLICIT` com `UNION ALL` direto em uma subconsulta (`DECLARE @Xml xml = (SELECT ... UNION ALL ... FOR XML EXPLICIT, TYPE)`) dispara o erro 1086 no SQL Server. Envolva o `UNION ALL` em uma tabela derivada ou CTE antes do `FOR XML EXPLICIT`, exatamente como em `src/03-demo-modes.sql`.
- **Semântica de nulos**: `ELEMENTS` (equivalente a `ELEMENTS ABSENT`) remove nós nulos; use `ELEMENTS XSINIL` quando o consumidor diferencia campo ausente de valor nulo explícito.
- **Payloads binários**: `BINARY BASE64` aumenta o tamanho do payload em cerca de 33%. Para arquivos ou imagens grandes, prefira armazenar em object storage e trafegar apenas a referência no XML.
- **Compatibilidade com Azure SQL**: Todos os modos demonstrados (`RAW`, `AUTO`, `PATH`, `EXPLICIT`, `TYPE`, `XSINIL`, `BINARY BASE64`) funcionam de forma equivalente no SQL Server 2022 e no Azure SQL Database.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-modes.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/src/03-demo-modes.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. FOR XML RAW --';
DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName, CategoryId
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@RawXml AS nvarchar(max));

PRINT '-- 2. FOR XML AUTO --';
DECLARE @AutoXml xml =
(
    SELECT
        category.CategoryName AS name,
        product.ProductName AS Product
    FROM dbo.ForXmlCategory AS category
    INNER JOIN dbo.ForXmlProduct AS product
        ON product.CategoryId = category.CategoryId
    ORDER BY category.CategoryId, product.ProductId
    FOR XML AUTO, ROOT('Catalog'), TYPE
);
PRINT CAST(@AutoXml AS nvarchar(max));

PRINT '-- 3. FOR XML PATH --';
DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@PathXml AS nvarchar(max));

PRINT '-- 4. FOR XML EXPLICIT --';
DECLARE @ExplicitXml xml =
(
    SELECT
        Tag,
        Parent,
        [Category!1!Id],
        [Category!1!Name],
        [Product!2!Id],
        [Product!2!Name]
    FROM
    (
        SELECT
            1 AS Tag,
            NULL AS Parent,
            category.CategoryId AS [Category!1!Id],
            category.CategoryName AS [Category!1!Name],
            NULL AS [Product!2!Id],
            NULL AS [Product!2!Name]
        FROM dbo.ForXmlCategory AS category
        UNION ALL
        SELECT
            2,
            1,
            category.CategoryId,
            NULL,
            product.ProductId,
            product.ProductName
        FROM dbo.ForXmlCategory AS category
        INNER JOIN dbo.ForXmlProduct AS product
            ON product.CategoryId = category.CategoryId
    ) AS explicitRows
    ORDER BY [Category!1!Id], [Product!2!Id]
    FOR XML EXPLICIT, ROOT('Catalog'), TYPE
);
PRINT CAST(@ExplicitXml AS nvarchar(max));

PRINT '-- 5. ELEMENTS XSINIL and BINARY BASE64 --';
DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);
PRINT CAST(@XsiNilXml AS nvarchar(max));

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);
PRINT CAST(@Base64Xml AS nvarchar(max));
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);

DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);

DECLARE @AbsentXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE
);

DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE Thumbnail IS NOT NULL
    ORDER BY ProductId
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);

IF @RawXml.exist('/Products/Product[@id="1" and @ProductName="Bike Rack"]') <> 1
    THROW 50101, 'FAIL: FOR XML RAW did not produce expected Product attribute shape.', 1;

IF @PathXml.exist('/Products/Product[@id="1"]/Name[.="Bike Rack"]') <> 1
   OR @PathXml.exist('/Products/Product[@id="1"]/Category[.="Accessories"]') <> 1
    THROW 50102, 'FAIL: FOR XML PATH did not produce expected nested element shape.', 1;

IF CONVERT(nvarchar(max), @AbsentXml) LIKE '%MiddleName%'
    THROW 50103, 'FAIL: ELEMENTS ABSENT unexpectedly emitted NULL MiddleName element.', 1;

IF CONVERT(nvarchar(max), @XsiNilXml) NOT LIKE '%xsi:nil="true"%'
    THROW 50104, 'FAIL: ELEMENTS XSINIL did not emit xsi:nil="true" for NULL MiddleName.', 1;

IF @Base64Xml.value('count(/Product)', 'int') <> 2
   OR CONVERT(nvarchar(max), @Base64Xml) NOT LIKE '%R0lGODlh%'
    THROW 50105, 'FAIL: BINARY BASE64 did not encode expected GIF header bytes (R0lGODlh).', 1;

PRINT 'PASS: FOR XML RAW shape verified.';
PRINT 'PASS: FOR XML PATH nested elements verified.';
PRINT 'PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".';
PRINT 'PASS: BINARY BASE64 encodes varbinary payloads deterministically.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.ForXmlCategory (2 rows) and dbo.ForXmlProduct (3 rows) created.

=== src/03-demo-modes.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. FOR XML RAW --
<Products><Product id="1" ProductName="Bike Rack" CategoryId="1"/><Product id="2" ProductName="Bike Stand" CategoryId="1"/><Product id="3" ProductName="Road Helmet" CategoryId="2"/></Products>
-- 2. FOR XML AUTO --
<Catalog><category name="Accessories"><product Product="Bike Rack"/><product Product="Bike Stand"/></category><category name="Clothing"><product Product="Road Helmet"/></category></Catalog>
-- 3. FOR XML PATH --
<Products><Product id="1"><Name>Bike Rack</Name><Category>Accessories</Category></Product><Product id="2"><Name>Bike Stand</Name><Category>Accessories</Category></Product><Product id="3"><Name>Road Helmet</Name><Category>Clothing</Category></Product></Products>
-- 4. FOR XML EXPLICIT --
<Catalog><Category Id="1" Name="Accessories"><Product Id="1" Name="Bike Rack"/><Product Id="2" Name="Bike Stand"/></Category><Category Id="2" Name="Clothing"><Product Id="3" Name="Road Helmet"/></Category></Catalog>
-- 5. ELEMENTS XSINIL and BINARY BASE64 --
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><ProductName>Bike Rack</ProductName><MiddleName xsi:nil="true"/></Product>
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: FOR XML RAW shape verified.
PASS: FOR XML PATH nested elements verified.
PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".
PASS: BINARY BASE64 encodes varbinary payloads deterministically.
```
## Conclusão e Referências

Adote `FOR XML PATH` com `TYPE` como padrão para contratos XML legíveis e estáveis no SQL Server. Use `RAW` em exportações planas simples, reserve `EXPLICIT` apenas para contratos legados específicos e proteja o layout com asserções XPath rodando em Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
