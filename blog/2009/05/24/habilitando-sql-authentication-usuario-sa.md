> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um problema comum quando se utiliza o SQL Server é quando não é possível entrar com usuários SQL Server, exemplo o super usuário “sa”, pois durante a instalação foi configurado para Windows Authentication.</p>
<p>Como mencionado em um post no Fórum do MSDN: “Criei a instância, criei senha para meu login, mais quando vou entrar pela autenticação do SQL SERVER, ele dá erro, já pela da autenticação do Windows ele dá certo…”</p>
<p>Visto que não é possível ficar reinstalando o SQL Server, somente para trocar a autenticação de Windows Authentication para “Mixed” Authentication, segue neste post a solução para este problema.</p>
<p>Primeiramente é necessário entrar no SQL Server utilizando o SQL Server Management Studio. Conforme a figura abaixo, estou conectando em uma instância do SQL Server 2008 Express utilizando a autenticação Windows Authentication, mas este exemplo funciona perfeitamente desde o SQL Server 2005 até o 2016.</p>
<p><img loading="lazy" title="Conectando" src="/blog/archive-media/c22c5d2ac1bc1fb12ee4.jpg" alt="Conectando" width="416" height="309" /></p>
<p>Após conectar, clicando com o botão direito do mouse sobre a instância do SQL Server na janela Object Explorer (Atalho F8 ou Menu “View\Object Explorer”), item Properties.</p>
<p><img loading="lazy" title="Propriedades" src="/blog/archive-media/83bc60776bad06eee78d.jpg" alt="Propriedades" width="409" height="457" /></p>
<p>Nesta nova janela, na aba (“página”) Security, altere “Server authentication” para “SQL Server and Windows Authentication mode”.</p>
<p><img loading="lazy" title="SQL Server and Windows Authentication mode" src="/blog/archive-media/a841172c1e41351f1333.jpg" alt="SQL Server and Windows Authentication mode" width="655" height="588" /></p>
<p>Feito isso, uma janelinha informará que para esta alteração ter efeito, será necessário que o serviço do SQL Server deve ser reiniciado. Mas isso pode ser feito depois, quando for terminada a configuração dos usuários do SQL Server, então deixe para depois.</p>
<p><img loading="lazy" title="Restart" src="/blog/archive-media/8de2c06299b36a47db49.jpg" alt="Restart" width="611" height="125" /></p>
<p>Continuando na janela Object Explorer, expandindo a instância, “folder” Security\Logins, pode ser criado novos usuários do SQL Server ou seguindo o objetivo inicial deste tópico, habilitar o usuário “sa”. Conforme a figura abaixo, botão direito sobre o login “sa”, menu Properties.</p>
<p><img loading="lazy" title="Configurando o login SA" src="/blog/archive-media/ce2ff075e81d4007ef10.jpg" alt="Configurando o login SA" width="352" height="496" /></p>
<p>Na nova janela, altere o password do usuário, também é possível alterar o “idioma” e o banco de dados padrão deste usuário nesta janela, entre outras funcionalidades.</p>
<p><img loading="lazy" src="/blog/archive-media/ad561ee40df5beaf6316.jpg" alt="Alterando a senha do SA" width="655" height="588" /></p>
<p>Na aba (“página”) Status, clique na opção “Grant” em “Permission to connect to database engine” e “Enable” em “Login”.</p>
<p><img loading="lazy" title="Permission to connect to database engine" src="/blog/archive-media/c99ffffdc1e2d3b59a01.jpg" alt="Permission to connect to database engine" width="655" height="588" /></p>
<p>Outra maneira pratica de habilitar o usuário “sa” é por meio de script, exemplo:</p>
<pre class="brush: sql">ALTER LOGIN sa ENABLE;
GO
ALTER LOGIN sa WITH PASSWORD = 'P@ssw0rdM0del0';
GO</pre>
<p>Então, agora resta reiniciar o SQL Server. Para não ter que entrar nos Serviços do Windows ou SQL Server Configuration Manager ou qualquer variante como arquivos .bat ou SQL Server Surface Area.</p>
<p>Uma dica é clicar com o botão direito na instância do SQL Server na janela Object Explorer e “Restart”.</p>
<p><img loading="lazy" title="Restart" src="/blog/archive-media/e252eaa122045f0c78d7.jpg" alt="Restart" width="352" height="456" /></p>
<p>Clique em Yes nesta próxima janelinha, para dizer que você TEM CERTEZA QUE QUER REINICIAR O SERVIÇO…</p>
<p><img loading="lazy" title="Restart?" src="/blog/archive-media/22b637c9e52bae0941f8.jpg" alt="Restart?" width="611" height="125" /></p>
<p>Agora é só conectar com o usuário “sa” para testar.</p>
<p><img loading="lazy" title="Conectando com o SA" src="/blog/archive-media/f7acbbae3d317608421e.jpg" alt="Conectando com o SA" width="416" height="309" /></p>
<p>Até o próximo post!</p>