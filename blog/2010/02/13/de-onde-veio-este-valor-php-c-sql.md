> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas,</p>
<p>Um problema comum para quem trabalha com linguagens que não possuem tipos de dados bem definidos são alguns resultados inesperados que podem aparecer:</p>
<p><strong>Erro 1:</strong> PHP – Soma de texto com numéricos:</p>
<p><img loading="lazy" src="/blog/archive-media/ad38474a79ef066b2295.jpg" alt="" width="571" height="367" /></p>
<p><strong>Erro 2:</strong> PHP – Soma de tipos texto tendo como resultado um valor numérico:</p>
<p><img loading="lazy" src="/blog/archive-media/cc77d282dbe049dbf189.jpg" alt="" width="571" height="357" /></p>
<p><strong>Solução:</strong> ???</p>
<h3>Overflow</h3>
<p>Mas quando falamos de linguagem com tipos bem definidos, temos o problema chamado sobrecarga ou overflow (quando o tamanho máximo ou mínimo de uma variável é excedido), mas é possível enganar a engine/framework com conversões implícitas sem gerar exceções quando há algum overflow:</p>
<p><strong>Erro:</strong> .NET Framework – Overflow de tipos gerando valores bizarros.</p>
<p><img loading="lazy" src="/blog/archive-media/fe436de4f3d4bfe0654c.jpg" alt="" width="575" height="419" /></p>
<p>Este problema é dado pelo fato que conversões implícitas ignoram bits gerados a mais pelos cálculos, exemplo, as variáveis A e B são tipo de 2 bits com valor 2 (ou 10 binário), quando se soma A e B é gerado um binário 100 que representa o valor 4, mas como os tipos A e B somente consideram 2 bits, então o resultado em uma conversão implícita será o outro valor (0, binário 00 ou 2, binário 10).</p>
<p><strong>Solução 1:</strong> Para evitar overflow, sempre utilize uma variável com overflow maior para armazenar resultados dos cálculos, exemplo: int para short e Int32 para Int16.</p>
<p><img loading="lazy" src="/blog/archive-media/b7bec7630cbddf69c2d7.jpg" alt="" width="571" height="442" /></p>
<p><strong>Solução 2:</strong> Se for necessário devolver o resultado de uma soma de Int16 para um Int16, intermedeie este cálculo com um Int32 e conversões explícitas (Convert.ToInt16 ou Int16.Parse), desta forma, se ocorrer problemas de overflow o Framework saberá alertar corretamente (desta forma também caberá ao programador um “try..catch” para tratar adequadamente o erro).</p>
<p><img loading="lazy" src="/blog/archive-media/2012b588d32b27b8b44f.jpg" alt="" width="572" height="447" /></p>
<h3>SQL Server 2008</h3>
<p>Em T-SQL não é tão fácil enganar a engine:</p>
<p><img loading="lazy" src="/blog/archive-media/a0e7a6f5ac4107cd1796.jpg" alt="" width="570" height="437" /></p>
<p>Mas para algumas necessidades, somar dois tipos distintos com conversão implícita (ou seja, sem utilizar CAST ou CONVERT) também é possível:</p>
<p><img loading="lazy" src="/blog/archive-media/284cbf2b15345f494a55.jpg" alt="" width="575" height="419" /></p>
<p>Então, tome muito cuidado com conversões implícitas, pois se no exemplo anterior fosse desejado concatenar o valor numérico com o texto, seria necessário converter o valor inteiro para um valor texto, exemplo:</p>
<p><img loading="lazy" src="/blog/archive-media/5da08cf36efae6bd8b6a.jpg" alt="" width="573" height="462" /></p>
<p><strong>Erro:</strong> Os tipos texto em T-SQL não alertam overflow, então se você criar uma variável de 4 caracteres e tentar armazenar um texto maior, ela não armazenará mais do que os 4 caracteres, exemplo:</p>
<p><img loading="lazy" src="/blog/archive-media/14345463bb64bafb0ae0.jpg" alt="" width="571" height="376" /></p>
<p><strong>Solução:</strong> Para qualquer um dos “erros” apresentados, lembre-se de revisar o código questões de tamanhos e tipos de variáveis e campos, assim como será a lógica utilizada pelo computador para interpretar o que foi desenvolvido.</p>
<p>Espero que tenham gostado deste artigo! Este é o meu segundo post no WordPress utilizando <a href="http://windowslive.com.br/public/product.aspx/view/12" target="_blank" rel="noopener noreferrer">Windows Live Writer</a>!</p>