> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um código interessante que procuro utilizar para demonstrar a complexidade dos polígonos dos tipos geométricos / geográficos do SQL Server, desmembra estes polígonos encontrando todos os pontos que os formam.</p>
<p>O primeiro exemplo é uma CTE simples que desmembra os pontos de círculo gerado pela função STBuffer:</p>
<pre class="brush: sql; notranslate">
DECLARE @P geometry
SET @P = geometry::Point(1, 1, 0).STBuffer(100)

;WITH AUX (ID) AS (
	SELECT 1
	UNION ALL
	SELECT ID + 1
	FROM AUX
)

SELECT TOP (@P.STNumPoints() - 1)
	ID,
	@P.STPointN(ID) AS Point
FROM AUX

OPTION(MAXRECURSION 0)
</pre>
<p><img loading="lazy" data-attachment-id="2331" data-permalink="https://sqlfromhell.wordpress.com/2010/12/14/desmembrando-poligonos/path1/" data-orig-file="/blog/archive-media/38f7178a0507d69896ca.jpg" data-orig-size="500,227" data-image-title="path1" data-image-description data-image-caption data-large-file="/blog/archive-media/38f7178a0507d69896ca.jpg" src="/blog/archive-media/a0515251628ecad4f553.jpg" alt="" width="500" height="227" srcset="/blog/archive-media/38f7178a0507d69896ca.jpg 500w, /blog/archive-media/38f7178a0507d69896ca.jpg 150w, /blog/archive-media/38f7178a0507d69896ca.jpg 300w" sizes="auto, (max-width: 500px) 100vw, 500px" /></p>
<p><em>Sim, um círculo no SQL Server é formado ‘literalmente’ por muuuitos pontos, então é de se pensar duas vezes antes de armazená-lo no banco de dados.</em></p>
<p>Este segundo exemplo é uma consulta um pouco mais complexa, para desmembrar os pontos dos polígonos de todos os polígonos de uma tabela:</p>
<pre class="brush: sql; notranslate">
DECLARE @T TABLE (
	Id INT IDENTITY,
	Geo geometry NOT NULL
)

INSERT INTO @T
VALUES ('POLYGON((1 0, 2 1, 2 2, 3 3, 2 3, 1 2, 1 0))')
, ('POLYGON((3 2, 3 1, 5 1, 5 2 , 4 3, 3 2))')

;WITH AUX (ID) AS (
	SELECT 1
	UNION ALL
	SELECT ID + 1
	FROM AUX
)

SELECT Id, 0 AS Id2, Geo.STAsText() AS Descrição, Geo AS Binário
FROM @T

UNION ALL

SELECT Id, Geom.Id2, Geom.Point.STAsText(), Geom.Point.STBuffer(0.05)
FROM @T T
CROSS APPLY (
	SELECT TOP (Geo.STNumPoints() - 1)
		ID AS Id2,
		Geo.STPointN(ID) AS Point
	FROM AUX
) AS Geom

ORDER BY Id, Id2

OPTION(MAXRECURSION 0)
</pre>
<p><img loading="lazy" data-attachment-id="2331" data-permalink="https://sqlfromhell.wordpress.com/2010/12/14/desmembrando-poligonos/path1/" data-orig-file="/blog/archive-media/38f7178a0507d69896ca.jpg" data-orig-size="500,227" data-image-title="path1" data-image-description data-image-caption data-large-file="/blog/archive-media/38f7178a0507d69896ca.jpg" src="/blog/archive-media/2eff5d3716c9147343e0.jpg" alt="" width="500" height="227" /></p>