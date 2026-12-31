> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Algumas possibilidades interessantes dos Spatial Types é a combinação de polígonos, seja por união, intersecção ou exclusão.</p>
<p>A forma de união mais simples é a utilização do UNION ALL do próprio T-SQL, que possibilita combinar em uma mesma visualização (no SSMS) alguns pontos ou até milhares de polígonos.</p>
<pre class="brush: sql; notranslate">
DECLARE @P1 geometry
DECLARE @P2 geometry
SET @P1 = geometry::Point(10, 10, 0).STBuffer(5)
SET @P2 = geometry::Point(15, 10, 0).STBuffer(5)

SELECT @P1
UNION ALL
SELECT @P2
</pre>
<p><img loading="lazy" src="/blog/archive-media/c49969e2a298307556a1.jpg" alt="" width="283" height="189" /></p>
<p>Em seguida, temos a união de dois polígonos pelo método STUnion:</p>
<pre class="brush: sql; notranslate">
SELECT @P1.STUnion(@P2)
</pre>
<p><img loading="lazy" src="/blog/archive-media/4163d19ee70f9dc62972.jpg" alt="" width="288" height="189" /></p>
<p>Identificando a intersecção de dois polígonos pelo método STIntersection:</p>
<pre class="brush: sql; notranslate">
SELECT @P1.STIntersection(@P2)
</pre>
<p><img loading="lazy" src="/blog/archive-media/79ad99b0296c9b7a21a4.jpg" alt="" width="115" height="189" /></p>
<p>O método STDifference combina dois polígonos removendo do primeiro polígono a área do segundo polígono:</p>
<pre class="brush: sql; notranslate">
SELECT @P1.STDifference(@P2)
</pre>
<p><img loading="lazy" src="/blog/archive-media/311317285dbe338e8c73.jpg" alt="" width="142" height="189" /></p>
<pre class="brush: sql; notranslate">
SELECT @P2.STDifference(@P1)
</pre>
<p><img loading="lazy" src="/blog/archive-media/ee42e84b71d2b78e8bb6.jpg" alt="" width="140" height="189" /></p>
<p>E por fim, o método STSymDifference que combina dos polígonos removendo destes a área de intersecção:</p>
<pre class="brush: sql; notranslate">
SELECT @P1.STSymDifference(@P2)
</pre>
<p><img loading="lazy" src="/blog/archive-media/b262a26ef6176ba0304f.jpg" alt="" width="273" height="189" /></p>