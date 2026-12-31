> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Além das artes de geração de XML pela clausula FOR XML e por técnicas menos renomadas com CAST/CONVERT, ainda temos uma participação não muito conhecida, mas demonstra o potencial do XQuery que não se limita a leitura e a modificação de dados XML.</p>
<p>Para inicio de conversa, precisaremos de uma variável XML não nula (em cenários reais, é comum utilizar variáveis ou colunas com dados XML, tanto para geração ou manipulação destes dados para geração de XML em um novo formato), e de forma simples gerar alguns XMLs com XQuery:</p>
<pre class="brush: sql">DECLARE @X XML
SET @X = ''

-- Definição de XML para gerar XML
SELECT @X.query('
	&lt;Estoque&gt;
		&lt;Armario&gt;
			&lt;Produto Id="1"&gt;Nike&lt;/Produto&gt;
			&lt;Produto Id="2"&gt;Puma&lt;/Produto&gt;
			&lt;Produto Id="3"&gt;Freeway&lt;/Produto&gt;
		&lt;/Armario&gt;
	&lt;/Estoque&gt;
')

-- Definição de elementos para gerar XML
SELECT @X.query('
	element Estoque {
		element Armario {
			element Produto {
				text {"Nike"},
				attribute Id { 1 }
			},
			element Produto {
				text {"Puma"},
				attribute Id { 2 }
			},
			element Produto {
				text {"Freeway"},
				attribute Id { 3 }
			}
		}
	}
')

-- Definição mista para gerar XML
SELECT @X.query('
	element Estoque {
		&lt;Armario&gt;
			&lt;Produto Id="1"&gt;Nike&lt;/Produto&gt;
			{
				element Produto {
					text {"Puma"},
					attribute Id { 2 }
				}
			}
			&lt;Produto Id="3"&gt;Freeway&lt;/Produto&gt;
		&lt;/Armario&gt;
	}
')

--Resultado:

--&lt;Estoque&gt;
--  &lt;Armario&gt;
--    &lt;Produto Id="1"&gt;Nike&lt;/Produto&gt;
--    &lt;Produto Id="2"&gt;Puma&lt;/Produto&gt;
--    &lt;Produto Id="3"&gt;Freeway&lt;/Produto&gt;
--  &lt;/Armario&gt;
--&lt;/Estoque&gt;</pre>
<p>Também demonstrando a possibilidade de utilizar variáveis:</p>
<pre class="brush: sql">DECLARE @X XML
SET @X = ''

DECLARE @I INT
SET @I = 10

-- Recuperando uma variável
SELECT @X.query('sql:variable("@I")')

--Resultado:
--10

-- Recuperando uma variável para geração de XML
SELECT @X.query('
	&lt;Tipo&gt;
		{sql:variable("@I")}
	&lt;/Tipo&gt;')

SELECT @X.query('element Tipo {sql:variable("@I")}')

--Resultado:
--&lt;Tipo&gt;10&lt;/Tipo&gt;</pre>
<p>E colunas de uma dada consulta:</p>
<pre class="brush: sql">DECLARE @X XML
SET @X = ''

-- Recuperando uma coluna
SELECT TOP 3
	@X.query('sql:column("name")')
FROM sys.types

--Resultado:
--bigint
--binary
--bit

-- Recuperando uma coluna para geração de XML
SELECT TOP 3
	@X.query('
	&lt;Tipo&gt;
		{sql:column("name")}
	&lt;/Tipo&gt;')
FROM sys.types

SELECT TOP 3
	@X.query('element Tipo {sql:column("name")}')
FROM sys.types

--Resultado:
--&lt;Tipo&gt;bigint&lt;/Tipo&gt;
--&lt;Tipo&gt;binary&lt;/Tipo&gt;
--&lt;Tipo&gt;bit&lt;/Tipo&gt;</pre>