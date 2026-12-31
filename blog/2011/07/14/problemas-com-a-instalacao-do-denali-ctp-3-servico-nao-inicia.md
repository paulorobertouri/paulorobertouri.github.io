> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Azarado que sou, instalei o <a title="SQL Server Code Name &quot;Denali&quot; CTP3" href="http://www.microsoft.com/betaexperience/pd/SQLDCTP3CTA/enus/default.aspx" target="_blank" rel="noopener noreferrer">SQL Server Denali CTP 3</a> ontem por duas vezes, mas o serviço do SQL Server não quis iniciar. Assim corri para o Event Viewer (Windows Logs\Application) e identifiquei as seguintes mensagens de erro na inicialização do SQL Server:</p>
<p><img src="/blog/archive-media/f87110baf5388a1a34bf.png" alt="" /></p>
<p><span><em>FileMgr::StartLogFiles: Operating system error 2(The system cannot find the file specified.) occurred while creating or opening file ‘e:\sql11_main_t.obj.x86fre\sql\mkmastr\databases\objfre\i386\modellog.ldf’. Diagnose and correct the operating system error, and retry the operation.<br />
</em></span></p>
<p><span><em>FCB::Open failed: Could not open file e:\sql11_main_t.obj.x86fre\sql\mkmastr\databases\objfre\i386\model.mdf for file number 1. OS error: 3(The system cannot find the path specified.).<br />
</em></span></p>
<p><span><em>FileMgr::StartLogFiles: Operating system error 2(The system cannot find the file specified.) occurred while creating or opening file ‘e:\sql11_main_t.obj.x86fre\sql\mkmastr\databases\objfre\i386\MSDBLog.ldf’. Diagnose and correct the operating system error, and retry the operation.<br />
</em></span></p>
<p><span><em>FCB::Open failed: Could not open file e:\sql11_main_t.obj.x86fre\sql\mkmastr\databases\objfre\i386\MSDBData.mdf for file number 1. OS error: 3(The system cannot find the path specified.).<br />
</em></span></p>
<p>Bom, já tinha visto algo parecido com este problema uma vez quando moveram os bancos de dados de sistema (msdb, model e tempdb) para outro disco, então resolvi tentar solucionar este problema da mesma forma.</p>
<p>Identifico onde foram parar os bancos de dados de sistema:</p>
<p><img src="/blog/archive-media/8fca683cd36f1241cf08.png" alt="" /></p>
<p><em>(Este é um print screen após ter sido ajustado, pois o tempdb ainda não tinha sido criado pelo SQL Server quando tive o problema).</em></p>
<p>No meu caso, eles estavam na pasta:</p>
<p><em>C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA</em></p>
<p>Abri o prompt de comando (CMD) como administrador e iniciei manualmente o serviço do SQL Server com “/f /T3608”, para ser possível ajustar os bancos de dados de sistema:</p>
<p><em>NET START MSSQL$ NomeDaInstancia /f /T3608</em></p>
<p>Agora, iniciar o prompt do SQL Server:</p>
<p><em>SQLCMD -S NomeDoComputado\NomeDaInstancia -E</em></p>
<p>Seguido dos comandos para ajustar os bancos de dados de sistema para pasta correta:</p>
<pre class="brush: sql; notranslate">
ALTER DATABASE model MODIFY FILE (NAME = modeldev, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\model.mdf')

ALTER DATABASE model MODIFY FILE (NAME = modellog, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\modellog.ldf')

ALTER DATABASE msdb MODIFY FILE (NAME = msdbdata, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\msdbdata.mdf')

ALTER DATABASE msdb MODIFY FILE (NAME = msdblog, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\msdblog.ldf')

ALTER DATABASE tempdb MODIFY FILE (NAME = tempdev, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\tempdb.mdf')

ALTER DATABASE tempdb MODIFY FILE (NAME = templog, FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL11.DENALI\MSSQL\DATA\templog.ldf')

GO
</pre>
<p>Saí do SQLCMD (pelo comando EXIT), e parei o SQL Server:</p>
<p><em>NET STOP MSSQL$ NomeDaInstancia</em></p>
<p>Iniciei o serviço do SQL Server pelo Configuration Manager, e até ai, tudo ocorreu como esperado:</p>
<p><img src="/blog/archive-media/56d21586ddd451dae27e.png" alt="" /></p>
<p>Ao tentar logar com no SQL Server Management Studio tive a seguinte mensagem:</p>
<p><img src="/blog/archive-media/65856bcbae846187ef5d.png" alt="" /></p>
<p><span><em>Login failed for user ‘NomeDoComputador\NomeDoUsuario’. (Microsoft SQL Server, Error: 18456)<br />
</em></span></p>
<p>E a mesma resposta pelo SQLCMD:</p>
<p><img src="/blog/archive-media/65f2be25c1df02b6928a.png" alt="" /></p>
<p>Bom, então vou ter parar o SQL Server de novo, iniciar naquele modo emergencial e criar meu usuário como sysadmin:</p>
<p><em>NET STOP MSSQL$ NomeDaInstancia</em></p>
<p><em>NET START MSSQL$ NomeDaInstancia /f /T3608</em></p>
<p>Iniciar o prompt do SQL Server:</p>
<p><em>SQLCMD -S NomeDoComputado\NomeDaInstancia -E</em></p>
<p>Executar os seguintes comandos SQL:</p>
<pre class="brush: sql; notranslate">
CREATE LOGIN [NomeDoComputado\NomeDoUsuário] FROM WINDOWS;

GO

sp_addsrvrolemember 'NomeDoComputado\NomeDoUsuário', 'sysadmin'

GO
</pre>
<p>E parar o serviço do SQL Server:</p>
<p><em>NET STOP MSSQL$NomeDaInstancia</em></p>
<p><img src="/blog/archive-media/9044b362badaa8f2dca5.png" alt="" /></p>
<p>Novamente inicio o SQL Server pelo Configuration Manager, e feito isso, consegui me logar com o Management Studio sem maiores problemas:</p>
<p><img src="/blog/archive-media/a783cc1e7bc9ad3e7aa9.png" alt="" /></p>
<p>Visto que se trata de uma versão de Preview, é até comum que ocorra problemas, mas fico no aguardo de uma solução.</p>