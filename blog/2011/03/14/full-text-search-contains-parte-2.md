> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Ando meio sumido, visto que assumi alguns projetos grandes de infraestrutura e desenvolvimento que estão me roubando as poucas horas de descanso que utilizo para escrever no blog.</p>
<p>Mas vamos para a segunda parte do artigo dedicado a função CONTAINS! Como vimos no artigo anterior, para recuperar registros de uma tabela que possuem a palavra “azul” em qualquer posição, podemos utilizar da função CONTAINS:</p>
<p><img src="/blog/archive-media/7155ee597a516a10e171.png" alt="" /></p>
<p>O problema começa quando o que queremos recuperar são as variações de uma determinada palavra, assim temos o recurso do ‘*’ no caso dos sufixos:</p>
<p><img src="/blog/archive-media/79e2454c2ea295e3a43b.png" alt="" /></p>
<p>Visto que questões de gênero (masculino/feminino) e grau (singular/plural) ainda não são consideradas, se torna necessário o uso de mais um predicado, FORMSOF(INFLECTIONAL …):</p>
<p><img src="/blog/archive-media/40c00ee83323af3d6e60.png" alt="" /></p>
<p>Por fim, podemos juntar as duas soluções em uma só:</p>
<p><img src="/blog/archive-media/0be621cdf01811a5a753.png" alt="" /></p>
<p>Para complicar mais sua vida, surge a necessidade de considerar os sinônimos (ou tesauros <a href="http://pt.wikipedia.org/wiki/Tesauro" target="_blank" rel="noopener noreferrer">http://pt.wikipedia.org/wiki/Tesauro</a>)… Bem, você pode criar uma solução própria com uma tabela que relacione todos os sinônimos, ou utilizar o próprio Full-Text Search nisso.</p>
<p>A solução do Full-Text Search faz uso do predicado FORMSOF(THESAURUS…), mas enquanto não é configurado, não se pode esperar muito:</p>
<p><img src="/blog/archive-media/b7017bf79421ccf39d77.png" alt="" /></p>
<p>Cada instância do SQL Server possui seu Full-Text Data (ou simplesmente FTData), que possui uma relação de configurações do Full-Text Search para cada idioma no formato XML. Para encontrar estas configurações, siga o seguinte caminho:</p>
<p><strong><em>C:\Program Files\Microsoft SQL Server\{Instância do SQL Server}\MSSQL\FTData </em></strong></p>
<p>Conforme o meu cenário:</p>
<p><img src="/blog/archive-media/2c426b9340909b1d8abc.png" alt="" /></p>
<p>Nesta pasta, temos as configurações dos tesauros. Sendo tsglobal.xml utilizado por todos os idiomas, tsptb.xml para o idioma “pt-BR” e tsptg.xml para o idioma “pt”.</p>
<p>Para demonstrar como configurar estes arquivos, segue uma situação onde configurei no arquivo tsglobal.xml que “Azul” e “Azulado” são sinônimos e “AZ” é sigla de “Azul”.</p>
<p><img src="/blog/archive-media/3e7b378907561a83b74f.png" alt="" /></p>
<p>Após configurar os arquivos XML, atualize as linguanges do Full-Text Search e identifique o código da linguagem Global (Neutral) e pt-BR (Brazilian)</p>
<p><img src="/blog/archive-media/1e8999f503a268f71b9f.png" alt="" /></p>
<p>Com o código da linguagem (lcid), será possível atualizar as configurações de tesauros do SQL Server, com a stored procedure “sp_fulltext_load_thesaurus_file”:</p>
<p><img src="/blog/archive-media/cda4973b9e882f670b47.png" alt="" /></p>
<p>Por fim, executado o predicado de tesauros com a sigla “AZ” temos como resultado registros com a palavra “azul” e com a palavra “azul” temos os registros que possuem as palavras “azul” e “azulado”:</p>
<p><img src="/blog/archive-media/a11d8ff0af81555dc0f2.png" alt="" /></p>
<p>Full-Text Search é um recurso fantástico! Mas ainda não acabou, escreverei mais artigos sobre as funcionalidade do Full-Text Search, aguardem!</p>
<p><strong>Artigos relacionados:<br />
</strong></p>
<p>Full-Text Search – Overview:<br />
<a href="https://sqlfromhell.wordpress.com/2011/02/10/full-text-search-overview" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2011/02/10/full-text-search-overview</a></p>
<p>Full-Text Search – CONTAINS – Parte 1:<br />
<a href="https://sqlfromhell.wordpress.com/2011/02/21/full-text-search-contains" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2011/02/21/full-text-search-contains</a></p>