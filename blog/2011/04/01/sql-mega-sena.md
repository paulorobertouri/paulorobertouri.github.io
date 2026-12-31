> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um pagão que não vive sob a luz do SQL me questionou “Se o SQL é tão bom assim, então faz uma query para descobrir o resultado da MEGASENA”.</p>
<p>É triste saber que este pobre mortal não é capaz de acreditar no poder do SQL sem provas palpáveis… Mas para aqueles que querem acreditar, segue abaixo a query para descobrir o resultado da MEGASENA.</p>
<pre class="brush: sql; notranslate">
DECLARE @T TABLE ( N TINYINT PRIMARY KEY)

;WITH CTE (N) AS (
	SELECT 1
	UNION ALL
	SELECT 1 + N
	FROM CTE
)

INSERT INTO @T
SELECT TOP 60 * FROM CTE

SELECT N1.N, N2.N, N3.N, N4.N, N5.N, N6.N
FROM @T N1
JOIN @T N2 ON N1.N &lt; N2.N
JOIN @T N3 ON N2.N &lt; N3.N
JOIN @T N4 ON N3.N &lt; N4.N
JOIN @T N5 ON N4.N &lt; N5.N
JOIN @T N6 ON N5.N &lt; N6.N
</pre>
<p><strong>E aproveitem bem o 1º de Abril!</strong></p>
<p><img src="/blog/archive-media/7ce93e21cf2d3a792d10.png" alt="" /></p>
<p><strong>Outras provas do poder do SQL:</strong></p>
<p>O Calendário – SQL:<br />
<a href="https://sqlfromhell.wordpress.com/2010/09/08/sql-calendar" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/09/08/sql-calendar</a></p>
<p>A Árvore – SQL:<br />
<a href="https://sqlfromhell.wordpress.com/2009/12/13/spatial-data-stgeomfromtext" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/12/13/spatial-data-stgeomfromtext</a></p>
<p>O Chocolate – SQL:<br />
<a href="https://sqlfromhell.wordpress.com/2009/07/13/milk-chocolate-sql" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/07/13/milk-chocolate-sql</a></p>
<p>Fabiano Amorim VS Mentes Brilhantes:<br />
<a href="https://sqlfromhell.wordpress.com/2010/06/07/query-4-fun-fabiano-vs-mentes-brilhantes" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/06/07/query-4-fun-fabiano-vs-mentes-brilhantes</a></p>
<p>A Oração do DBA:<br />
<a href="http://ibogos.wordpress.com/2008/10/09/oracao-do-dba" target="_blank" rel="noopener noreferrer">http://ibogos.wordpress.com/2008/10/09/oracao-do-dba</a></p>
<p>A Balada – SQL:<br />
<a href="https://sqlfromhell.wordpress.com/2009/06/20/query-4-fun-by-maira" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/06/20/query-4-fun-by-maira</a></p>