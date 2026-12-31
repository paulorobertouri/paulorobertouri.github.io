> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Como de uma forma prática podemos identificar quantos registros possuem todas as tabelas de um banco de dados? Bom, ao executar uma consulta semelhante a que temos abaixo, podemos realizar este procedimento para uma tabela.</p>
<pre class="brush: sql">SELECT COUNT(*) FROM Tabela</pre>
<p>E para identificar quantos registros possuem várias tabelas poderíamos pensar em elaborar um CURSOR (<em>tradução livre: entidade demoníaca que induz o programador aos artifícios técnicos não documentados</em>), que pode executar para cada uma das tabelas do banco de dados a consulta semelhante a que temos acima. Mas será que é a forma mais adequada?</p>
<p>Ok, como alternativa, eu proponho utilizar os índices <a href="http://msdn.microsoft.com/en-us/library/ms189051.aspx" target="_blank" rel="noopener noreferrer">HEAP</a> (<em>tradução livre: estrutura caótica de armazenamento de registros</em>) e <a href="http://msdn.microsoft.com/en-us/library/ms189051.aspx" target="_blank" rel="noopener noreferrer">CLUSTERED</a> (<em>tradução livre: estrutura organizada para o armazenamento de registros</em>) das tabelas por meio da consulta:</p>
<pre class="brush: sql">SELECT *
FROM sys.indexes
WHERE [type] IN (0,1)</pre>
<p>E a partir destes índeces, identificar quantas linhas/registros que estão relacionadas a eles:</p>
<pre class="brush: sql">SELECT
  i.[object_id]
, p.[rows]
FROM sys.indexes i
INNER JOIN sys.partitions p
  ON p.[object_id] = i.[object_id]
  AND p.[index_id] = i.[index_id]
WHERE i.[type] IN (0,1)</pre>
<p>Visto que podemos identificar a tabela relacionada a estes índices por meio da coluna object_id, concluímos as consulta desta forma:</p>
<pre class="brush: sql">SELECT
  s.[name]
, t.[name]
, p.[rows]
FROM sys.schemas s
INNER JOIN sys.tables t
  ON t.[schema_id] = s.[schema_id]
INNER JOIN sys.indexes i
  ON i.[object_id] = t.[object_id]
  AND i.[type] IN (0,1)
INNER JOIN sys.partitions p
  ON p.[object_id] = t.[object_id]
  AND p.[index_id] = i.[index_id]
ORDER BY
  s.[name]
, t.[name]</pre>
<p>Outra pergunta, posso utilizar só a sys.partitions relacionada a sys.tables para identificar a quantidades de registros da tabela? Até pode, mas os resultados serão de acordo com os vários tipos de índices que as tabelas e views podem ter, que algumas vezes estes índices não obedecem a mesma regra aplicada aos índices HEAP e CLUSTERED.</p>