> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas, como tenho recebido alguns e-mails pedindo para mostrar “como fazer para que outros computadores acessem o meu banco de dados” e “habilitar o acesso remoto do SQL Server 2008”, então vamos à demonstração!</p>
<p>Antes de começar, se o servidor estiver fora de um “domínio” ou você não saiba o que é “domínio”, dê uma olhada neste artigo:<br />
<a title="Habilitando SQL Authentication e o usuário SA" href="http://www.sqlfromhell.com/habilitando-sql-authentication-e-o-usuario-sa/">http://www.sqlfromhell.com/habilitando-sql-authentication-e-o-usuario-sa/</a></p>
<p>Em seguida, habilitamos o Firewall do Windows (permitindo exceções). Mas para ambientes de teste não há problema em deixá-lo desabilitado.</p>
<p><img src="/blog/archive-media/1835a68b674fd96ca204.jpg" alt="Firewall" /></p>
<p>Dentre as diversas exceções, adicionamos mais uma porta:</p>
<p><img src="/blog/archive-media/96e21e20163228d31b36.jpg" alt="Portas" /></p>
<p>Para boa parte dos cenários, a porta TCP 1433 já vai suprir as necessidades:</p>
<p><img src="/blog/archive-media/18bd66ea9a27a7bdcb96.jpg" alt="Porta TCP 1433 e UPD 1434" /></p>
<p>Em outros cenários mais específicos, pode existir a necessidade de habilitar as portas UPD 1434, TCP 1434 e outras (at. <a href="http://msdn.microsoft.com/en-us/library/ms175483.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms175483.aspx</a> ).</p>
<p>No SQL Server Management Studio, verifique se nas propriedades do servidor esta habilitada a opção “Allow remote connections to this server”. Caso não esteja habilitada, será necessário habilitá-la.</p>
<p><img src="/blog/archive-media/44c319dd4aced53734c7.jpg" alt="Allow remote connections to this server" /></p>
<p>No SQL Server Configuration Manager, mais precisamente nos protocolos da sua instância (ex.: SQLEXPRESS, SQL2005, MSSQLSERVER…), entre nas propriedades do protocolo TCP/IP:</p>
<p><img src="/blog/archive-media/ba5161c5ae0e67207441.jpg" alt="SQL Server Configuration Manager" /></p>
<p>E habilite o protocolo TCP/IP. <del>Em alguns cenários também se faz necessário habilitar o protocolo “Named Pipes”.</del></p>
<p><img src="/blog/archive-media/3912f9cfc9246673a3b4.jpg" alt="Protocolo TCP/IP" /></p>
<p>E recomendo definir a porta de conexão:</p>
<p><img src="/blog/archive-media/505dbc2c8517e5d3681a.jpg" alt="Portas de acesso" /></p>
<p>Se você quiser configurar outras portas para o SQL Server, dê uma olhada neste artigo:<br />
<a href="http://www.sqlfromhell.com/alterando-as-portas-de-conexao-do-sql-server/">http://www.sqlfromhell.com/alterando-as-portas-de-conexao-do-sql-server/</a></p>
<p>Reinicie o serviço do SQL Server da sua instância e o SQL Server Browser, depois em uma máquina cliente, tente se conectar ao servidor com um usuário válido:</p>
<p><img src="/blog/archive-media/ee7987ed498e5bcbad6b.jpg" alt="SQL Server Browser" /></p>
<p>Se tudo ocorrer como previsto, teremos a conexão:</p>
<p><img src="/blog/archive-media/a4ba5c8d2aa95f92e60c.jpg" alt="Conexão" /></p>
<p>Bem, estou usando uma VM “zerada” que até o momento tem o Windows Server 2003 R2 e o SQL Server 2008, assim existe grande possibilidade de não funcionar em outros cenários.</p>
<p>Pontos a levar em consideração para tratar outros cenários:</p>
<ul>
<li>Se você não conseguir ao menos dar um “ping” ou compartilhar uma pasta do servidor à rede ou conectar remoto com o Remote Desktop Connection (mstsc.exe), isso pode ser sinal que tem algo errado com o firewall ou a rede ou até mesmo com o Windows (então não é culpa do SQL Server, ainda…).</li>
<li>Programas de Antivírus ou Firewall de terceiros, também são grandes culpados por problemas com o acesso remoto, tanto no servidor como no cliente.</li>
<li>O usuário que você esta utilizando para se conectar pode não ter permissão para se conectar ou o servidor não esta no domínio (at. <a title="Habilitando SQL Authentication e o usuário SA" href="http://www.sqlfromhell.com/habilitando-sql-authentication-usuario-sa/">http://www.sqlfromhell.com/habilitando-sql-authentication-usuario-sa/</a> ). Para “testar”, no servidor tente se conectar ao SQL Server com o usuário que você esta utilizando na máquina cliente.</li>
<li>Para “testar”, não utilize o SQL Server Management Studio antigo para se conectar a um SQL Server mais novo, pois algumas vezes isso não dá muito certo.</li>
</ul>
<p>Mais uma coisa, se eu não responder um comentário em 24h é sinal que não estou com acesso à internet, pois possivelmente estarei preso na ilha de LOST (<em>probabilidade 0,001%</em>) ou estou numa “missão” extraordinária pelo Exército Brasileiro (<em>probabilidade 4%</em>) ou estou apagando algum incêndio em alguma consultoria (<em>probabilidade 85%</em>) ou dedicado a algum trabalho acadêmico (<em>probabilidade 10%</em>), então também vale a pena procurar os fóruns do MSDN e/ou o suporte da Microsoft.</p>