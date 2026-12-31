> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Para tratar uma dúvida que surgiu a respeito do debug (acompanhando a execução) de funções CLR-SQL, neste artigo realizarei uma breve demonstração, com a qual espero responder boa parte dos questionamentos relacionados.</p>
<p><strong>Debug de funções CLR no SQL Server</strong></p>
<p>Continuando com o mesmo exemplo do artigo anterior, colocarei um breakpoint na linha “double AB = ab.Value”.</p>
<p>Para quem não conhece o lendário breakpoint, ele é uma ferramenta utilizada para pausar a execução do código, no momento em que a instrução será passada para o servidor, tornando possível observar os estados das variáveis naquele “momento”.</p>
<p>Para inserir um breakpoint, basta clicar sobre a margem esquerda do código que aparecerá o breakpoint (bolinha vermelha), como no exemplo abaixo:</p>
<p><img src="/blog/archive-media/d35486329ccd42f45dba.png" alt="" /></p>
<p>Na pasta “Test Scripts” do projeto, existe um arquivo SQL (ou você pode criar o seu), o qual eu alterarei para executar o seguinte comando SQL:</p>
<div><code>SELECT dbo.Pitagoras(3,2) AS Resultado;</code></div>
<p>Após salvar as alterações, executarei o debug deste arquivo clicando com o botão esquerdo sobre o mesmo e chamando o item “Debug Script”, conforme a figura abaixo.</p>
<p><img src="/blog/archive-media/6661fcc431672b6577af.png" alt="" /></p>
<p>Se você preferir, é possível optar pelo item “Set as Default Debug Script”, permitindo chamar a execução deste arquivo com o botão F5 ou clicando sobre o botão de debug (semelhante a um botão de “play” na cor verde).</p>
<p>Caso aparecer uma mensagem de erro por falta de privilégios/acessos no SQL Server, este problema pode ser resolvido se você executar o Visual Studio como Administrador do sistema (se a conexão for Windows Authentication) ou utilizando um usuário com mais privilégios (se a conexão for SQL Authentication).</p>
<p>Se houver algum bloqueio de seu firewall, você receberá um aviso, desta forma será necessário que selecionar uma das opções “Unblock remote debugging…”.</p>
<p><img loading="lazy" src="/blog/archive-media/0d91b71f70955177feac.png" alt="clr_out3_3" width="500" height="180" /></p>
<p>Feito todos os procedimentos, será possível acompanhar o debug da função no SQL Server, como observado na figura abaixo (para prosseguir utilize o botão F10 ou F11).</p>
<p><img src="/blog/archive-media/41f21d32702d616b7a1f.png" alt="" /></p>
<p>As mensagens e os resultados fornecidos pelo SQL Server podem ser verificadas na janela de Output, “Show output from: Debug”, conforme verificado abaixo.</p>
<p><img src="/blog/archive-media/4ceeabc2988527036abe.png" alt="" /></p>
<p>Obrigado pelos emails e comentários relacionados aos artigos de CLR, principalmente pelas críticas!</p>
<p>A respeito das dúvidas, fiquem a vontade de perguntar, estarei respondendo sempre que eu puder!</p>
<p>Para o próximo artigo, já estou preparando um material para explicar como se “instala” estas funções CLR no SQL Server.</p>
<p> </p>
<p><strong>Posts relacionados:</strong></p>
<p>Habilitando CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/</a></p>
<p>Criando funções CLR para o SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/">https://sqlfromhell.wordpress.com/2009/09/26/<span>funcoes-clr</span>/</a></p>
<p>Habilitando SQL Authentication e o usuário “sa”:<br />
<a href="https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa/">https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa/</a></p>