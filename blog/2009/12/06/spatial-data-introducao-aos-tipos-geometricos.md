> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa tarde pessoas!</p>
<p>Algumas funcionalidades para tratamentos de “dados espaciais” foram introduzidos no SQL Server 2008 (e no 2005 sem muito suporte, por meio de um assembly CLR opcional). Mas o que são estes tipos de dados? Bem, eles são tipos CLR nativos da engine de banco de dados do SQL Server 2008. O suporte a estes tipos de dados possibilita inserir dentro da engine tratamento a dados geométricos e geográficos. Basicamente, agora você pode armazenar pontos, linhas e polígonos como um único tipo de dado dentro do banco de dados, indexar, executar cálculos dos simples aos mais complexos.</p>
<p>Bom, creio que eu já tenha vendido a idéia, então vamos ao nosso primeiro exemplo:</p>
<div><code>SELECT geometry::Point(1,1,0)</code></div>
<p>E temos como resultado:</p>
<p><em><code>0x00000000010C000000000000F03F000000000000F03F</code></em></p>
<p>Interessante, não é? Bem antes que me chamem de louco, no resultado desta consulta é possível verificar que existirá uma aba “Spatial results”:</p>
<p><img src="/blog/archive-media/3446a6c08c6e9bd69edb.png" alt="" /></p>
<p>Nesta aba, você poderá acompanhar os resultados de suas consultas com tipos geométricos.</p>
<p>Geometry presente na sintaxe é a “classe” que define os tipos geométricos e Point é um “método estático” que permite criar por meio de coordenadas a posição do ponto, como no exemplo “1, 1”. Já “0” é um “número mágico” (como disse o Javier Loria na palestra de Spatial Data no TechEd de 2009), pois por enquanto não há muita utilidade falarmos sobre ele.</p>
<p>Visto que um ponto não possui uma ‘área visível’, vamos utilizar o método STBuffer para determinar uma área, exemplo:</p>
<div><code>SELECT geometry::Point(1,1,0).STBuffer(1)</code></div>
<p>Resultado:</p>
<p><img src="/blog/archive-media/de1ad7bc32c41fafdc2c.png" alt="" /></p>
<p>Uma forma de exibir vários resultados de tipos geométricos juntos é utilizando UNION ALL, exemplo:</p>
<div><code>SELECT geometry::Point(10,10,0).STBuffer(1)<br />
UNION ALL<br />
SELECT geometry::Point(20,20,0).STBuffer(1)<br />
UNION ALL<br />
SELECT geometry::Point(25,10,0).STBuffer(1)</code></div>
<p>Resultado:</p>
<p><img src="/blog/archive-media/d810d643f595bb9e6dff.png" alt="" /></p>
<p>Para trabalhar com variáveis ou criar colunas do tipo geométrico, você pode declarar simplesmente como “geometry”, exemplo:</p>
<div><code>DECLARE @Ponto geometry<br />
SET @Ponto = geometry::Point(10,10,0)<br />
SELECT @Ponto.STBuffer(1)</code></div>
<p><em>Uma dica importante: STBuffer cria poligono sobre o tipo geométrico, criando um dado bem maior que o original (como é possível ver na aba Results dos exemplos anteriores), desta forma, se você deseja salvar um ponto, linha ou polígono no banco de dados, não salve-o com o método STBuffer, ou você estará salvando um dado muito maior e mais complexo do que é dado realmente é. Limite o uso do método STBuffer para cálculos e exibição de consultas.</em></p>
<p>Caso você possua alguma identificação para seus dados geométricos, por exemplo, um nome, você pode visualizar este nome no resultado de suas consultas:</p>
<p>Exemplo:</p>
<div><code>SELECT geometry::Point(10,10,0).STBuffer(1), 'Meu Ponto' AS Titulo</code></div>
<p><img src="/blog/archive-media/fc67245924c58dcd0b83.png" alt="" /></p>
<p>Por enquanto é uma introdução, nos próximos artigos estarei trabalhando melhor outras funcionalidades presentes no SQL Server para estes tipos de dados.</p>
<p>Caso você deseje conhecer um pouco mais:<br />
<a href="http://msdn.microsoft.com/en-us/library/bb933876.aspx" target="_blank" rel="noopener noreferrer"><strong>http://msdn.microsoft.com/en-us/library/bb933876.aspx</strong></a></p>