> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Alguns recursos que poderão ajudar muito quem precisa de informações sobre os result sets de consultas ou stored procedures, são duas funções presentes no SQL Server 2011.</p>
<p>Com a primeira função, é possível capturar informações do result set de stored procedured:</p>
<pre class="brush: sql; notranslate">
SELECT *
FROM sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('uspGetEmployeeManagers'), 0)
</pre>
<p><img src="/blog/archive-media/ea546060965c91d414e4.png" alt="" /></p>
<p>E com a segunda, é possível obter informações do result set de até mesmo consultas:</p>
<pre class="brush: sql; notranslate">
DECLARE @CONSULTA VARCHAR(MAX)

SET @CONSULTA = 'SELECT object_id, name FROM master.sys.tables'

SELECT *
FROM sys.dm_exec_describe_first_result_set(@CONSULTA, NULL, 0)
</pre>
<p><img src="/blog/archive-media/4ec15941507f1bacf8a5.png" alt="" /></p>