> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Prosseguindo os artigos sobre dados espaciais, vou demonstrar um pouco a criação de pontos, linhas e polígonos por meio de texto. A partir deste momento, os códigos vão parecer estranhos para quem nunca trabalhou com estes dados geométricos em outro banco de dados.</p>
<p>Antes que critiquem a forma do SQL Server trabalhar com estes dados, tenho que informar ele segue as especificações do OGC (Open Geospatial Consortium <a href="http://en.wikipedia.org/wiki/Simple_Features" rel="nofollow">http://en.wikipedia.org/wiki/Simple_Features</a>), permitindo compatibilidade com outros SGDB que também seguem (IBM DB2, IBM Informix, MySQL, Oracle e PostgreSQL).</p>
<p>A geração de dados espaciais por meio de texto é a forma mais simples para geração destes dados (também existe a possibilidade gerar estes dados por meio de XML e tipos binários).</p>
<p>O primeiro exemplo é a criação de um ponto por meio de texto:</p>
<div><code>SELECT geometry::STPointFromText('POINT(1 1)', 0)</code></div>
<p>O resultado será o mesmo da utilização do método “sem texto”:</p>
<div><code>SELECT geometry::Point(1, 1, 0)</code></div>
<p>Para a geração de uma linha, é utilizado método STLineFromText e o texto possui a declaração do tipo a ser criado com a ordem dos pontos correspondentes a linhas. Exemplo:</p>
<div><code>SELECT geometry::STLineFromText('LINESTRING(0 0, 1 1)', 0)</code></div>
<p><img src="/blog/archive-media/626d41555fa6054c6740.png" alt="" /></p>
<p>Uma vantagem desta forma de geração é a possibilidade de criar uma seqüência de linhas, sem a necessidade de concatenar com outras linhas, somente adicionando mais pontos. Exemplo:</p>
<div><code>SELECT geometry::STLineFromText('LINESTRING(1 1, 2 2, 2 3, 1 0)', 0)</code></div>
<p><img src="/blog/archive-media/e4535b412a2e0b0afbd3.png" alt="" /></p>
<p>E o fato de linhas, pontos e polígonos serem do mesmo tipo, permite o uso dos mesmos métodos, exemplo:</p>
<div><code>SELECT geometry::STLineFromText('LINESTRING(1 1, 2 2, 2 3, 1 0)', 0).STBuffer(0.1)</code></div>
<p><img src="/blog/archive-media/dd0430e1006ce3bf62d3.png" alt="" /></p>
<p>Para a criação de polígonos é necessário especificar pelo menos três pontos e por fim novamente o primeiro. Exemplo:</p>
<div><code>SELECT geometry::STPolyFromText('POLYGON((1 1, 2 2, 2 3, 1 1))', 0)</code></div>
<p><img src="/blog/archive-media/4f6d40a2cb86337ab0ad.png" alt="" /></p>
<p>Um forma genérica de criar estes tipos é utilizando o método “STGeomFromText”, lembrando que métodos genéricos sempre geram um custo para identificar o que será executado.</p>
<p>Exemplo do uso do método “STGeomFromText”:</p>
<div><code>SELECT geometry::STGeomFromText('POLYGON((1 1, 3 2, 2 2, 1 1))', 0)</code></div>
<p>Para terminar, segue um exemplo utilizando todos os métodos de criação de dados geométricos que foram demonstrados até agora:</p>
<div><code>SELECT geometry::STGeomFromText('POLYGON((1 1, 5 1, 3 4.7, 1 1))', 0)<br />
UNION ALL<br />
SELECT geometry::STPolyFromText('POLYGON((2.5 1, 3.5 1, 3.5 0, 2.5 0, 2.5 1))', 0)<br />
UNION ALL<br />
SELECT geometry::STGeomFromText('LINESTRING(2.5 5, 3.5 5, 3 5.8, 2.5 5)', 0).STBuffer(0.02)<br />
UNION ALL<br />
SELECT geometry::STLineFromText('LINESTRING(2.5 5.5, 3.5 5.5, 3 4.7, 2.5 5.5)', 0).STBuffer(0.02)<br />
UNION ALL<br />
SELECT geometry::STGeomFromText('POINT(1 1)', 0).STBuffer(0.25)<br />
UNION ALL<br />
SELECT geometry::STPointFromText('POINT(2 1)', 0).STBuffer(0.25)<br />
UNION ALL<br />
SELECT geometry::Point(3, 1, 0).STBuffer(0.25)<br />
UNION ALL<br />
SELECT geometry::Point(4, 1, 0).STBuffer(0.25)<br />
UNION ALL<br />
SELECT geometry::Point(5, 1, 0).STBuffer(0.25)</code></div>
<p><img src="/blog/archive-media/a4464df79f80cd09f438.png" alt="" /></p>
<p>Acredito que a partir destes exemplos, seja possível ter uma boa noção de como criar tipos geométricos. Lembrando que eles não nasceram para ficar “desenhando” no SQL Server. Para o próximo artigo estou validando a possibilidade de utilizar alguns algoritmos mais complexos para demonstrar os vários métodos que estes tipos possuem, então até o próximo artigo!</p>
<p>Se eu não voltar a escrever ainda neste ano: Chanukah Sameach, Feliz Natal, Bonne Noël, Feliz Ano Novo!</p>