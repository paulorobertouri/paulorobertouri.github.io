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
  Query[ForXmlCategory + ForXmlProduct] --> Raw[RAW: one element per row]
  Query --> Auto[AUTO: nested by joined tables]
  Query --> Path[PATH: explicit attributes and elements]
  Query --> Explicit[EXPLICIT: explicit Tag and Parent]
  Raw --> Result[XML result plus TYPE]
  Auto --> Result
  Path --> Result
  Explicit --> Result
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



## Reutilize as Mesmas Tabelas

Os exemplos abaixo usam o mesmo cenário com duas tabelas pequenas:

```sql
SELECT CategoryId, CategoryName
FROM dbo.ForXmlCategory;

SELECT ProductId, CategoryId, ProductName, MiddleName
FROM dbo.ForXmlProduct;
```

Você verá categorias como `Accessories` e `Clothing`, além de produtos como `Bike Rack` e `Bike Stand`. Assim, muda apenas o modo XML que está sendo observado.

```text
Accessories (1) | Clothing (2)
Bike Rack (1) | Bike Stand (2) | Road Helmet (3)
```

## FOR XML RAW: Um Elemento por Linha

O `RAW` é a forma mais direta. Cada linha vira um elemento, e os aliases das colunas são atributos por padrão.

```sql
SELECT ProductId AS id, ProductName, CategoryId
FROM dbo.ForXmlProduct
ORDER BY ProductId
FOR XML RAW('Product'), ROOT('Products'), TYPE;
```

Cada produto fica em um elemento separado:

```text
<Products>
  <Product id="1" ProductName="Bike Rack" CategoryId="1"/>
  <Product id="2" ProductName="Bike Stand" CategoryId="1"/>
</Products>
```

Use aliases simples com `RAW`. Com `AS @id`, o caractere `@` pode ser codificado como `_x0040_id`.

## FOR XML AUTO: Deixe o JOIN Definir a Hierarquia

O `AUTO` usa a ordem das tabelas e dos JOINs para inferir a hierarquia.

```sql
SELECT category.CategoryName AS name,
       product.ProductName AS Product
FROM dbo.ForXmlCategory AS category
INNER JOIN dbo.ForXmlProduct AS product
  ON product.CategoryId = category.CategoryId
ORDER BY category.CategoryId, product.ProductId
FOR XML AUTO, ROOT('Catalog'), TYPE;
```

O resultado organiza os produtos por categoria:

```text
<Catalog>
  <category name="Accessories">
    <product Product="Bike Rack"/>
    <product Product="Bike Stand"/>
  </category>
  <category name="Clothing">
    <product Product="Road Helmet"/>
  </category>
</Catalog>
```

Esse formato é conciso, mas não use uma hierarquia inferida em contratos externos rígidos que podem mudar.

## FOR XML PATH: Controle Cada Atributo e Elemento

O `PATH` costuma ser o padrão recomendado. `@id` cria um atributo, enquanto `Name/text()` cria um elemento filho.

```sql
SELECT product.ProductId AS '@id',
       product.ProductName AS 'Name/text()',
       category.CategoryName AS 'Category/text()'
FROM dbo.ForXmlProduct AS product
INNER JOIN dbo.ForXmlCategory AS category
  ON category.CategoryId = product.CategoryId
WHERE product.ProductId <= 2
FOR XML PATH('Product'), ROOT('Products'), TYPE;
```

A estrutura fica explícita e fácil de validar:

```text
<Products>
  <Product id="1">
    <Name>Bike Rack</Name><Category>Accessories</Category>
  </Product>
  <Product id="2">
    <Name>Bike Stand</Name><Category>Accessories</Category>
  </Product>
</Products>
```

## FOR XML EXPLICIT: Reserve para Contratos Legados

O `EXPLICIT` é verboso, mas permite definir estruturas históricas incomuns com `Tag` e `Parent`.

```sql
SELECT
  1 AS Tag, NULL AS Parent,
  category.CategoryId AS [Category!1!Id],
  category.CategoryName AS [Category!1!Name],
  NULL AS [Product!2!Id], NULL AS [Product!2!Name]
FROM dbo.ForXmlCategory AS category
UNION ALL
SELECT
  2, 1, category.CategoryId, NULL,
  product.ProductId, product.ProductName
FROM dbo.ForXmlCategory AS category
JOIN dbo.ForXmlProduct AS product
  ON product.CategoryId = category.CategoryId
FOR XML EXPLICIT, ROOT('Catalog'), TYPE;
```

```text
<Catalog>
  <Category Id="1" Name="Accessories">
    <Product Id="1" Name="Bike Rack"/>
  </Category>
</Catalog>
```

Prefira `PATH`, a menos que seja preciso manter um contrato legado baseado em `EXPLICIT`.

## ELEMENTS ABSENT: Remova Colunas Nulas

Com `ELEMENTS ABSENT`, uma coluna `NULL` não vira um elemento no XML.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE;
```

```text
<Product>
  <ProductName>Bike Rack</ProductName>
</Product>
```

## ELEMENTS XSINIL: Mantenha a Coluna Nula

Com `XSINIL`, o valor nulo continua representado no contrato como um elemento.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE;
```

```text
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <ProductName>Bike Rack</ProductName>
  <MiddleName xsi:nil="true"/>
</Product>
```

Use `XSINIL` quando o consumidor precisa distinguir campo ausente de valor nulo explícito.

## BINARY BASE64: Codifique um Binário

Use `BINARY BASE64` somente quando o contrato realmente espera o conteúdo binário no XML.

```sql
SELECT ProductId, Thumbnail
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), BINARY BASE64, TYPE;
```

```text
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

Para arquivos maiores, object storage e uma URL assinada normalmente são uma opção melhor.

A configuração completa, os seis formatos, as asserções e toda a evidência estão no [laboratório de FOR XML](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Artigos Relacionados

- [Consultando XML com XQuery](/pt-br/articles/querying-xml-with-xquery/)
- [Colunas XML e Índices XML](/pt-br/articles/xml-columns-and-primary-xml-indexes/)

## Conclusão e Referências

Adote `FOR XML PATH` com `TYPE` como padrão para contratos XML legíveis e estáveis no SQL Server. Use `RAW` em exportações planas simples, reserve `EXPLICIT` apenas para contratos legados específicos e proteja o layout com asserções XPath rodando em Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
