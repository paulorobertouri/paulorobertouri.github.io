> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Continuando a série de artigos sobre Full-Text Search (<a href="https://sqlfromhell.wordpress.com/2011/02/10/full-text-search-overview" target="_blank" rel="noopener noreferrer">Overview</a>), vamos conhecer um pouco de como utilizar esta ferramenta para as consultas. Visto que dentre as funções desta feature, existem duas básicas para consultas (CONTAINS e FREETEXT), sendo a função CONTAINS a que abordarei primeiramente, visto que esta é a mais rápida e permite maior flexibilidade para customização.</p>
<p>Utilizando o exemplo do artigo anterior, abaixo como executar uma pesquisa com a função CONTAINS sobre um campo específico de uma tabela.</p>
<p><img src="/blog/archive-media/d30eeb431f656e028da7.png" alt="" /></p>
<p>Também sendo possível consultar todos os campos de uma tabela específica:</p>
<p><img src="/blog/archive-media/41c88ff75c325fbe2028.png" alt="" /></p>
<p>Assim como especificar mais de um campo a ser pesquisado:</p>
<p><img src="/blog/archive-media/6864bb983f2a2031b075.png" alt="" /></p>
<p>Visto que somente é possível executar a função CONTAINS sobre uma tabela de cada vez, para uma consulta com junções (JOIN) sobre duas ou mais tabelas, não utilize CONTAINS sem informar de que tabela são os campos a serem pesquisados.</p>
<p><img src="/blog/archive-media/1b6f53cc2a0d96652fa4.png" alt="" /></p>
<p>Mas determine corretamente qual a tabela a ser pesquisada em cada função.</p>
<p><img src="/blog/archive-media/4c989b5881c66877d6e5.png" alt="" /></p>
<p>Quando for necessário relacionar o resultado de várias tabelas em uma única consulta, um simples UNION ALL poderá ser bem útil.</p>
<p><img src="/blog/archive-media/ba783a1cac895c2ad73d.png" alt="" /></p>
<p>Visto que a função CONTAINS basicamente busca uma palavra de cada vez, não tente informar um texto ou frase como predicada da pesquisa.</p>
<p><img src="/blog/archive-media/607237ec1acc2014512b.png" alt="" /></p>
<p>Mas separe as palavras a serem pesquisadas, mas não utilize AND ou OR entre duas funções CONTAINS na clausula WHERE.</p>
<p><img src="/blog/archive-media/f94f0bb8589a9d452b51.png" alt="" /></p>
<p>Por questões de desempenho, utilize a própria função CONTAINS com seus AND (ou &amp;) e OR (ou |) ou também AND NOT (ou !&amp;).</p>
<p><img src="/blog/archive-media/49798e5152632aabacfd.png" alt="" /></p>
<p>Se for necessário pesquisar por palavras que apareçam juntas em uma ordem específica, o uso de aspas duplas poderá ser útil.</p>
<p><img src="/blog/archive-media/733033f941c79f9aa145.png" alt="" /></p>
<p>No caso da ordem que elas apareçam não for importante, o uso do predicado NEAR (ou ~).</p>
<p><img src="/blog/archive-media/6cbc24fbf21220a9d5dc.png" alt="" /></p>
<p>Por fim, aplicando prefixos.</p>
<p><img src="/blog/archive-media/4072e57017780aae7526.png" alt="" /></p>
<p>No próximo artigo, veremos novamente a função CONTAINS, mas com foco nos predicados.</p>