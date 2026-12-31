> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Ao se trabalhar com Spatial Data, alguns métodos podem ser bem úteis para agrupar, envolver, criar “cercas” com estes tipos de dados e outras soluções mais complexas.</p>
<p>O método STEnvelope envolve pontos, linhas e polígonos, criando um polígono a partir das extremidades horizontais e verticais. Este primeiro exemplo demonstra a utilização deste método sobre uma circunferência gerada a partir de um ponto.</p>
<pre class="brush: sql; notranslate">
DECLARE @P1 geometry
SET @P1 = geometry::Point(15, 10, 0).STBuffer(5)

SELECT @P1
UNION ALL
SELECT @P1.STEnvelope()
</pre>
<p><img loading="lazy" src="/blog/archive-media/865be89c64c3feabbca8.jpg" alt="" width="189" height="188" /></p>
<p>O segundo exemplo, o método STEnvelope sobre um polígono.</p>
<pre class="brush: sql; notranslate">
DECLARE @P2 geometry
SET @P2 = ('POLYGON((1 0, 2 1, 2 2, 3 3, 2 3, 1 2, 1 0))')

SELECT @P2
UNION ALL
SELECT @P2.STEnvelope()
</pre>
<p><img loading="lazy" src="/blog/archive-media/1126aeabd8515bad1f4e.jpg" alt="" width="130" height="189" /></p>
<p>O método STConvexHull utiliza os pontos das extremidades do dados geográficos / geométrica criando um polígono. O exemplo abaixo demonstra a utilização deste método sobre dois polígonos agrupados pelo método STUnion.</p>
<pre class="brush: sql; notranslate">
DECLARE @P1 geometry
DECLARE @P2 geometry
SET @P1 = ('POLYGON((1 0, 2 1, 2 2, 3 3, 2 3, 1 2, 1 0))')
SET @P2 = ('POLYGON((3 2, 3 1, 5 1, 5 2 , 4 3, 3 2))')

SELECT @P1.STUnion(@P2)
UNION ALL
SELECT @P1.STUnion(@P2).STConvexHull()
</pre>
<p><img loading="lazy" src="/blog/archive-media/d6a7e67950eef974ed97.jpg" alt="" width="254" height="189" /></p>
<p>Outro exemplo demonstrando a utilização do método sobre uma estrutura multiponto:</p>
<pre class="brush: sql; notranslate">
DECLARE @PS geometry
SET @PS = ('MULTIPOINT((3 2), (5 1), (5 4), (4 2), (2 2))')

SELECT @PS.STBuffer(0.1)
UNION ALL
SELECT @PS.STConvexHull()
</pre>
<p><img loading="lazy" src="/blog/archive-media/18de0b6bcdf8634494f6.jpg" alt="" width="191" height="189" /></p>
<p>Algumas soluções de indexação podem ser realizadas com estes métodos de forma prática, exemplo, agrupar em registro cidades por estado e criar soluções de cercas, úteis para monitoramento de frota de veículos e distribuidoras.</p>