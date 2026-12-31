> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Da mesma forma que é possível <a title="Relacionando as colunas de cada tabela no SQL Server" href="https://sqlfromhell.wordpress.com/2011/08/16/relacionando-as-colunas-de-cada-tabela-no-sql-server/" target="_blank" rel="noopener noreferrer">relacionar as colunas de cada tabela no SQL Server</a>, podemos aplicar o mesmo conceito sobre os índices, tornando um recurso útil para identificar índices muito semelhantes (ou até mesmo, combinar com consultas que relacionam informações sobre fragmentação e utilização dos índices):</p>
<pre class="brush: sql; notranslate">SELECT s.name as [schema], t.name as [table]

-- Detalhes do índice
, i.[type_desc], i.[is_primary_key], i.[is_unique], i.[is_unique_constraint]
, ISNULL(i.name, '') AS [index]
, ISNULL(SUBSTRING(c.[indexed], 0, LEN(c.[indexed])), '') AS [indexed]
, ISNULL(SUBSTRING(c.[included], 0, LEN(c.[included])), '') AS [included]

-- Filtro utilizado pelo índice
, ISNULL(i.filter_definition, '') AS [filtered]

FROM sys.schemas s
INNER JOIN sys.tables t
ON s.[schema_id] = t.[schema_id]
INNER JOIN sys.indexes i
ON t.[object_id] = i.[object_id]

-- Relação de colunas que formam o índice
CROSS APPLY (
	SELECT (
		SELECT c.name + ', '
		FROM sys.columns c
		INNER JOIN sys.index_columns ic
		ON c.[object_id] = ic.[object_id]
		AND c.[column_id] = ic.[column_id]
		WHERE t.[object_id] = c.[object_id]
		AND ic.[index_id] = i.[index_id]
		AND ic.[is_included_column] = 0
		ORDER BY [key_ordinal]
		FOR XML PATH('')
	) AS [indexed]
	,(
		SELECT c.name + ', '
		FROM sys.columns c
		INNER JOIN sys.index_columns ic
		ON c.[object_id] = ic.[object_id]
		AND c.[column_id] = ic.[column_id]
		WHERE t.[object_id] = c.[object_id]
		AND ic.[index_id] = i.[index_id]
		AND ic.[is_included_column] = 1
		ORDER BY [key_ordinal]
		FOR XML PATH('')
	) AS [included]
) AS c
ORDER BY [schema], [table]</pre>
<p><img src="/blog/archive-media/aa038575f8d380cd16b1.png" alt="" /></p>