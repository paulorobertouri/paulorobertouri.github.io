> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas!</p>
<p>Algumas conversas com o Rodrigo Oliveira (at. <a href="http://rodrigodotnet.wordpress.com" target="_blank" rel="noopener noreferrer">Rodrigo Oliveira</a>) sobre Full-Text Search (FTS) me animaram a escrever algumas coisas sobre esta feature, que tive a oportunidade de fazer uso de formas diversas em clientes e projetos.</p>
<p>Mas para que serve esta feature? Nestes primeiros artigos, veremos que ela é útil para indexar textos que normalmente utilizamos aquela já conhecida expressão “Campo LIKE ‘%valor%’” permitindo maior desempenho, além de outras facilidades, como pesquisar palavras independente de variação de gênero (masculino, feminino) ou número (singular, plural).</p>
<p>Para inicio de conversa, precisamos de uma tabela com campos textos (varchar, nvarchar, char e nchar – xml e varbinary também podem entrar na brincadeira, mas veremos em outra oportunidade) para indexar, lembrando que também será necessária uma chave única ou primária formada por um único campo nesta tabela.</p>
<p><img loading="lazy" width="416" height="425" src="/blog/archive-media/2d7410356eeaea8cd49e.png" alt="criação da tabela" srcset="https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-01.png 416w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-01-294x300.png 294w" sizes="auto, (max-width: 416px) 100vw, 416px" /></p>
<p>Em seguida, criamos nosso catálogo:</p>
<p><img loading="lazy" width="489" height="387" src="/blog/archive-media/ba6d79a28a2bd13841a4.png" alt="criação do catálogo" srcset="https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-02.png 489w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-02-300x237.png 300w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-02-435x344.png 435w" sizes="auto, (max-width: 489px) 100vw, 489px" /></p>
<p>Definimos que o catálogo será o padrão (“default”) e não terá sensibilidade a acentos (“accent insensitive”):</p>
<p><img loading="lazy" width="589" height="529" src="/blog/archive-media/5426f8436fc5743c8d15.png" alt="configuração do catálogo" srcset="https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-03.png 589w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-03-300x269.png 300w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-03-435x391.png 435w" sizes="auto, (max-width: 589px) 100vw, 589px" /></p>
<p>Depois de criado o catálogo, abra as propriedades e no menu Tables/Views, adicione as tabelas que serão indexadas, a chave única ou primária, as colunas e os idiomas utilizados na indexação. Por fim, defina “Track changes” com automático.</p>
<p><img loading="lazy" width="589" height="529" src="/blog/archive-media/8540075d1c6ba852e107.png" alt="configurando tabelas e campos" srcset="https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-04.png 589w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-04-300x269.png 300w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-04-435x391.png 435w" sizes="auto, (max-width: 589px) 100vw, 589px" /></p>
<p>Criado o catálogo, adicione os registros na sua tabela:</p>
<pre class="brush: sql">INSERT INTO Textos VALUES
('Azul', 'Modelo de texto'),
('Verde', 'Segundo texto modelo'),
('Vermelho', 'Terceiro texto modelo'),
('Amarelo', 'Modelo'),
('Preto', 'Dados complementares de livros não lidos'),
('Branco', 'Leitura não obrigatória'),
('Azulado', 'Textos obrigatórios'),
('Azuis', 'Textos obrigatórios'),
('Verdes', 'Segunda versão dos textos'),
('Vermelha', 'Literatura'),
('Negro', 'Dados complementares de livros lidos'),
('Claro', 'Leitura obrigatória')</pre>
<p>Depois execute suas primeiras consultas que substituirão o “Campo LIKE ‘%valor%’”:</p>
<pre class="brush: sql">SELECT * FROM Textos WHERE CONTAINS(Nome, 'texto')

SELECT * FROM Textos WHERE CONTAINS(Texto, 'texto')</pre>
<p><img loading="lazy" width="427" height="419" src="/blog/archive-media/fe41b2a1c39832267453.png" alt="substituindo o LIKE %% por Full-Text Search" srcset="https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-05.png 427w, https://www.sqlfromhell.com/wp-content/uploads/2018/02/full-text-search-05-300x294.png 300w" sizes="auto, (max-width: 427px) 100vw, 427px" /></p>
<p>Como o FTS é preenchido em um processo assíncrono, talvez demore um pouco para as palavras serem indexadas, e alguns fragmentos dos textos podem ser desconsiderados, como artigos, advérbios e pronomes.</p>
<p>O FTS possui duas funções básicas para as pesquisas, CONSTAINS e a FREETEXT, que têm sintaxes semelhantes, mas podem realizar tarefas bem diferentes, as quais eu explicarei no próximo artigo.</p>