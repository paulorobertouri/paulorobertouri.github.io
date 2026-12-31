> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Mais uma novidade do SQL Server 2011 é uso de RESULT SETS para o comando EXECUTE / EXEC, mas para o que serve isso? Basicamente, este recurso ajuda a “tipificar” (ou “tipar”) as consultas resultantes do EXECUTE / EXEC (ex.: Consultas dinâmicas e stored procedures).</p>
<p>Para o primeiro exemplo, sem muita complexidade, informamos os nomes e tipos das colunas de um resultado do comando EXEC:</p>
<pre class="brush: sql; notranslate">
DECLARE @CONSULTA VARCHAR(MAX)

SET @CONSULTA = 'SELECT object_id, name FROM master.sys.tables'

EXEC (@CONSULTA)
WITH RESULT SETS 
(
	(
		Codigo INT,
		Nome VARCHAR(250)
	)
)
</pre>
<p><img src="/blog/archive-media/d3ed1ca5277cbc78c152.png" alt="" /></p>
<p>Uma alternativa é utilizar tipos ou tabelas para “tipificar” de forma mais prática estes resultados:</p>
<pre class="brush: sql; notranslate">
CREATE TABLE TABELA_MODELO (
	Codigo INT,
	Nome VARCHAR(250)
)

CREATE TYPE TIPO_MODELO AS TABLE (
	Codigo INT,
	Nome VARCHAR(250)
)

GO

DECLARE @CONSULTA VARCHAR(MAX)

SET @CONSULTA = 'SELECT object_id, name FROM master.sys.tables'

EXEC (@CONSULTA)
WITH RESULT SETS 
(
	AS OBJECT dbo.TABELA_MODELO
)

EXEC (@CONSULTA)
WITH RESULT SETS 
(
	AS TYPE dbo.TIPO_MODELO
)
</pre>
<p>Assim como é possível “tipificar” um dos resultados do comando EXEC, também é abranger todos os resultados que venham a aparecer:</p>
<pre class="brush: sql; notranslate">
EXEC sp_help 'sp_help'
WITH RESULT SETS 
(
	(
		Nome VARCHAR(250),
		[Owner] VARCHAR(250),
		Tipo VARCHAR(250),
		Data DATETIME
	),
	(
		Parametro VARCHAR(250),
		Tipo VARCHAR(250),
		Tamanho INT,
		Precisao INT,
		Escala INT,
		Posicao INT,
		[Collation] VARCHAR(250)
	)
)
</pre>
<p><img src="/blog/archive-media/2c57a4db0dbeef4aff4f.png" alt="" /></p>