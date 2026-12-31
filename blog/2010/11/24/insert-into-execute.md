> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Como não é a primeira vez que perguntam como inserir dados de uma stored procedured ou algum consulta resultante de um EXECUTE / EXEC em uma tabela no SQL Server, vamos aos exemplos.</p>
<p>Primeiro utilizando stored procedured:</p>
<pre class="brush: sql; notranslate">
DECLARE @T TABLE (
	Nome VARCHAR(MAX)
)

INSERT INTO @T
EXEC sp_helptext 'master.sys.tables'

SELECT * FROM @T
</pre>
<p>Em seguida, qualquer consulta por meio do comando EXEC:</p>
<pre class="brush: sql; notranslate">
DECLARE @CONSULTA VARCHAR(MAX)

SET @CONSULTA = 'SELECT object_id, name FROM master.sys.tables'

DECLARE @T TABLE (
	Codigo INT,
	Nome VARCHAR(250)
)

INSERT INTO @T
EXEC (@CONSULTA)

SELECT * FROM @T ORDER BY Nome
</pre>
<p>Também é possível fazer esta operação com linked server… mas… não precisa de tanto… 🙂</p>