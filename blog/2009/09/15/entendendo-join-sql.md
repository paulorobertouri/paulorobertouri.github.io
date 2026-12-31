> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoal!</p>
<p>Navegando pela internet, me deparei com um ótimo guia visual sobre os JOINs. Como o próprio autor do guia visual disse <em>“As coisas parecem fazer sentido com imagens. Eu olhei pela internet por uma boa representação gráfica dos SQL JOINs, mas não pude encontrar nada que me agradasse.” (tradução livre)</em>, concordo com o autor, pois muitos exemplos pela internet complicam mais do que explicam como funcionam os JOINs, mas o guia que ele desenvolveu ficou muito bom.</p>
<p>Alguns vão achar este tópico um pouco “básico” em comparação aos que tenho escrito, mas eu e muitas pessoas que indiquei o guia inglês acharam este guia muito interessante, e com este post estarei “traduzindo” o guia, esperando que seja de utilidade didática e até mesmo pessoal para vocês. Principalmente para que aprendamos como expressar melhor conceitos para nós são tão simples, mas que muitas vezes não sabemos explicar de uma forma adequada.</p>
<p>Irei abordadar neste post sete diferentes formas de retornar dados de duas tabelas relacionadas, mas além destes existem outros JOINS. Os JOINs demonstrados serão os seguintes:</p>
<ol>
<li>INNER JOIN</li>
<li>LEFT JOIN</li>
<li>RIGHT JOIN</li>
<li>OUTER JOIN</li>
<li>LEFT JOIN “excluindo” INNER JOIN</li>
<li>RIGHT JOIN “excluindo” INNER JOIN</li>
<li>OUTER JOIN “excluindo” INNER JOIN</li>
</ol>
<p><em>Obs.: Os JOINs 5, 6 e 7 são na verdade variações dos anteriores, mas ainda podem ser considerados JOINs, devido aos seus comportamentos.</em></p>
<p><strong>INNER JOIN</strong></p>
<p><img loading="lazy" src="/blog/archive-media/3afa6c31ed3ed1d8bdda.png" alt="" width="143" height="96" /></p>
<p>Este é simples, o mais entendível e o mais comum. Esta consulta retornará todos os registros da tabela esquerda (tabela A) que têm correspondência com a tabela direita (tabela B). Podemos escrever este JOIN da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
INNER JOIN B
ON A.Key = B.Key</pre>
<p><strong>LEFT JOIN</strong></p>
<p><img loading="lazy" src="/blog/archive-media/db6f8e21af16e9852728.png" alt="" width="143" height="96" /></p>
<p>Esta consulta retorna todos os registros da tabela esquerda (tabela A) e as correspondências que existirem com a tabela direita (tabela B). O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
LEFT JOIN B
ON A.Key = B.Key</pre>
<p><strong>RIGHT JOIN</strong></p>
<p><img loading="lazy" src="/blog/archive-media/65b54dfce98e60f7657e.png" alt="" width="143" height="96" /></p>
<p>Esta consulta retornará todos os registros da tabela direita (tabela B) e as correspondências que existirem com a tabela esquerda (tabela A). O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
RIGHT JOIN B
ON A.Key = B.Key</pre>
<p><strong>OUTER JOIN</strong></p>
<p><img loading="lazy" src="/blog/archive-media/e207159aff88d6f4d22d.png" alt="" width="143" height="96" /></p>
<p>Este JOIN também é conhecido como FULL OUTER JOIN ou FULL JOIN. Esta consulta retornará todos os registros das duas tabelas e juntando também os registros correspondentes entres as duas tabelas. O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
FULL OUTER JOIN B B
ON A.Key = B.Key</pre>
<p><strong>LEFT Excluding JOIN (LEFT ANTI SEMI JOIN)</strong></p>
<p><img loading="lazy" src="/blog/archive-media/a418fadb0f870a12193f.png" alt="" width="143" height="96" /></p>
<p>Esta consulta retornará apenas os registros da tabela esquerda que não têm correspondência com a tabela direita. O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
LEFT JOIN B
ON A.Key = B.Key
WHERE B.Key IS NULL</pre>
<p><strong>RIGHT “excluindo” JOIN (RIGHT ANTI SEMI JOIN)</strong></p>
<p><img loading="lazy" src="/blog/archive-media/033a6d90113c6fce7ad2.png" alt="" width="143" height="96" /></p>
<p>Esta consulta retornará todos os registros da tabela esquerda que não têm correspondência com a tabela direita. O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
RIGHT JOIN B
ON A.Key = B.Key
WHERE A.Key IS NULL</pre>
<p><strong>OUTER “excluindo” </strong><strong>JOIN</strong></p>
<p><img loading="lazy" src="/blog/archive-media/b06ae13f7e8a4b1032dc.png" alt="" width="143" height="96" /></p>
<p>Esta consulta retornará todos os registros das duas tabelas que não têm correspondência. O código ficará da seguinte forma:</p>
<pre class="brush: sql; title: ; notranslate">SELECT *
FROM A
FULL OUTER JOIN B
ON A.Key = B.Key
WHERE A.Key IS NULL OR B.Key IS NULL</pre>
<p>Para quem tiver interesse na figura completa com os JOINs demonstrados, segue abaixo o link:</p>
<p><a href="http://www.codeproject.com/KB/database/Visual_SQL_Joins/Visual_SQL_JOINS_orig.jpg" target="_blank" rel="noopener noreferrer"><img loading="lazy" src="http://www.codeproject.com/KB/database/Visual_SQL_Joins/Visual_SQL_JOINS_orig.jpg" alt="" width="310" height="244" /></a></p>
<p>O autor do artigo original se chama <a href="http://www.codeproject.com/Members/Christopher-Moffatt" target="_blank" rel="noopener noreferrer"><strong>C.L. Moffatt</strong></a>, quem tiver interesse no artigo original e os exemplos que este autor utilizou, segue o link abaixo:</p>
<p><a href="http://www.codeproject.com/KB/database/Visual_SQL_Joins.aspx" target="_blank" rel="noopener noreferrer">http://www.codeproject.com/KB/database/Visual_SQL_Joins.aspx</a></p>