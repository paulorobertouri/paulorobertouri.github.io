> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas, para limpar minha pasta de scripts, segue outras duas queries que ainda não tinha colocado no blog.</p>
<p>Gerando templetes das System Views:</p>
<div><code>SELECT<br />
[name] AS [View]<br />
,'SELECT * FROM [sys].['+ [name] + ']' AS Query<br />
FROM sys.all_views<br />
WHERE [schema_id] = SCHEMA_ID('sys')<br />
ORDER BY [name]</code></div>
<p>Gerando templates das Information Functions:</p>
<div><code>SELECT<br />
[name] AS [Function]<br />
,'SELECT * FROM [sys].['+ [name] + ']'<br />
+ ISNULL('(' + LEFT([parameters], LEN([parameters]) - 1) + ')', '')<br />
AS Query<br />
FROM sys.all_objects o<br />
CROSS APPLY<br />
(<br />
SELECT CAST((<br />
SELECT [name] + ', '<br />
FROM [sys].[all_parameters]<br />
WHERE [object_id] = o.[object_id]<br />
FOR XML PATH('')<br />
) AS VARCHAR(8000)) AS [parameters]<br />
) p<br />
WHERE [schema_id] = SCHEMA_ID('sys')<br />
AND [type] = 'IF'<br />
ORDER BY [name]</code></div>