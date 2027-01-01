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



## Exemplo Curto Executável

### Criar um pequeno resultado

```sql
DECLARE @Xml XML = (
  SELECT 1 AS [@Id], N'Bike Rack' AS [Name]
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

SELECT @Xml;
```

Resultado esperado:

```text
<Products><Product Id="1"><Name>Bike Rack</Name></Product></Products>
PASS: one Product XML row exists.
```

### Verificar o resultado

```sql
DECLARE @Xml XML = (
  SELECT 1 AS [@Id], N'Bike Rack' AS [Name]
  FOR XML PATH('Product'), ROOT('Products'), TYPE
);

IF @Xml.exist('/Products/Product') = 1
  PRINT 'PASS: one Product XML row exists.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Conclusão e Referências

Adote `FOR XML PATH` com `TYPE` como padrão para contratos XML legíveis e estáveis no SQL Server. Use `RAW` em exportações planas simples, reserve `EXPLICIT` apenas para contratos legados específicos e proteja o layout com asserções XPath rodando em Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
