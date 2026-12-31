> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas,</p>
<p>Quem tentou executar a query presente no meu artigo <a title="Número de registros de todas tabelas de um banco de dados" href="http://www.sqlfromhell.com/numero-de-linhas-de-todas-tabelas-de-um-banco-de-dados/">Número de linhas de todas tabelas de um banco de dados</a>, pode ter percebido que a <strong>sys.partitions</strong> simplesmente não existe (ou é inacessível) no SQL Azure.</p>
<p>Então, com algumas alterações na query anterior, podemos obter o mesmo resultado até mesmo no SQL Azure.</p>
<pre class="brush: sql">SELECT
  s.[name]
, t.[name]
, [rows] = SUM(p.[row_count])
FROM sys.schemas s
INNER JOIN sys.tables t
  ON t.[schema_id] = s.[schema_id]
INNER JOIN sys.indexes i
  ON i.[object_id] = t.[object_id]
  AND i.[type] IN (0,1) -- 0: Tabelas sem índice clustered ('primary key'), 1: Tabelas com índice clustered
INNER JOIN sys.dm_db_partition_stats p
  ON p.[object_id] = t.[object_id]
  AND p.[index_id] = i.[index_id]
GROUP BY
  s.[name]
, t.[name]
ORDER BY
  s.[name]
, t.[name]</pre>
<p>Agradecimentos ao <a href="https://br.linkedin.com/in/emilioss"><strong>Emílio Silva</strong></a>, por me apresentar este desafio.</p>