> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas!</p>
<p>Dentre as diversas facilidades existentes no grupo de ferramentas que compõe o SQL Server, duas que se mostram interessante estão relacionadas às questões de integração e extensibilidade.</p>
<p>A principal idéia, que temos ao trabalhar com banco de dados no que trata de integração, é o acesso a dados. Para o acesso a dados encontramos várias ferramentas, como ODBC, OLEDB, ADO.NET e outros “conectores”, onde comandos T-SQL fazem a ponte entre a aplicação e o banco de dados.</p>
<p>Por outro lado, temos a extensibilidade, na qual a integração CLR presente no SQL Server permite criar novas features (como funções, tipos, stored procedures e triggers), onde de forma prática facilita o desenvolvimento de algoritmos complexos no lado do banco de dados.</p>
<p>Também existem outras formas de integração e extensibilidade, mas elas não vêm ao caso no momento.</p>
<p>Para iniciar esta série de posts sobre CLR, vou demonstrar como habilitar a integração CLR no SQL Server e tratar algumas peculiaridades presentes nesta atividade.</p>
<p> </p>
<p><strong>Habilitando a integração CLR no SQL Server</strong></p>
<p>Para quem trabalhou e trabalha com o SQL Server 2005, já deve estar acostumado com o Surface Area Configuration, mas como esta ferramenta não existe nas versões pós-2005, vamos aprender como habilitar a integração CLR por meio de script.</p>
<p>Basicamente o script é o seguinte:</p>
<div><code>sp_configure 'clr enabled', 1<br />
GO<br />
RECONFIGURE<br />
GO</code></div>
<p> </p>
<p><strong>Funcionamento da “sp_configure”</strong></p>
<p>Mas para entender como funciona a “sp_configure”, vamos seguir um processo um pouco diferente. Esta procedure possui duas funcionalidades no SQL Server, a primeira é exibição das configurações da instancia do SQL Server e a segunda é a alteração das configurações.</p>
<p>Caso você execute o comando “EXEC sp_configure” ou simplesmente “sp_configure” você terá como resultado uma consulta de todas as configurações não-avançadas do SQL Server. Mas você pode especificar qual configuração que deseja exibir, detalhando-a como o primeiro argumento desta stored procedure, exemplo:</p>
<div><code>sp_configure 'clr enabled'<br />
GO</code></div>
<p>E como resultado:</p>
<p><img src="/blog/archive-media/1cd9a76e9bf2d2cc0fe1.png" alt="" /></p>
<p>Repare que temos as seguintes colunas:</p>
<ul>
<li>Name: o nome da configuração propriamente dita.</li>
<li>Minimum e Maximum: os valores mínimos e máximos desta configuração.</li>
<li>Config_value e Run_value: os valores atuais desta configuração.</li>
</ul>
<p>Mas como temos dois valores atuais para esta configuração?  Para entendermos isso, precisaremos alterar o valor desta configuração, utilizando a mesma stored procedure, mas passando como argumentos o nome da configuração e um valor válido.</p>
<div><code>sp_configure 'clr enabled'<br />
GO<br />
<span>sp_configure 'clr enabled', 1</span><br />
GO<br />
sp_configure 'clr enabled'<br />
GO</code></div>
<p>Como resultado:</p>
<p><img src="/blog/archive-media/b8852c85a835e4684278.png" alt="" /></p>
<p>Repare que após a execução da procedure de alteração “sp_configure ‘clr enabled’, 1”, o valor da coluna config_value foi alterado para o mesmo valor o argumento da procedure de alteração. Isso quer dizer que após a execução desta procedure de alteração, o SQL Server simplesmente entendeu que as configurações atuais do servidor serão as que você passou como argumente, mas ainda não aplicará aos processos atuais da instância, assim ainda não será possível utilizar a integração CLR.</p>
<p>Para aplicar estas configurações será necessário chamar pós a procedure de alteração o “RECONFIGURE”, adicionando ao exemplo anterior as seguintes linhas:</p>
<div><span><code>RECONFIGURE</code></span><code><br />
GO<br />
sp_configure 'clr enabled'<br />
GO</code></div>
<p>Como resultado, teremos o SQL Server habilitado com a nova configuração.</p>
<p><img src="/blog/archive-media/550a23dfbfe0a231cc82.png" alt="" /></p>
<p> </p>
<p><strong>Sobre os acessos para alterar as configurações</strong></p>
<p>Caso não tenha conseguido configurar a integração CLR, verifique se seu usuário possui permissão “ALTER SETTINGS” ou esta na roles de “sysadmin” ou “serveradmin”. Mesmo que a integração CLR somente pode ser habilitada com as permissões anteriores, lembre-se que caso você dê este nível de acesso a um usuário, você estará dando acesso completo ao SQL Server. Então se for necessário que o usuário utilize desta integração deixe-a previamente configurada.</p>
<p> </p>
<p><strong>Sobre a visualização das configurações</strong></p>
<p>Uma das configurações interessantes é a “show advanced option” que permite trabalhar com opções avançadas com a procedure “sp_configure”.</p>
<p>Para visualizar as configurações também é possível utilizar a system view/catalog “sys.configurations”, que possui descrições sobre as configurações.</p>
<div><code>SELECT * FROM sys.configurations</code></div>
<p> </p>
<p><strong>Forçando configurações não recomendadas</strong></p>
<p>Caso deseje passar um valor não recomendado para alguma das configurações do servidor, é possível chamar “RECONFIGURE WITH OVERRIDE”, mas tome muito cuidado.</p>
<p> </p>
<p><strong>Habilitando permissões para UNSAFE e EXTERAL_ACCESS</strong></p>
<p>Caso precise trabalhar com assemblies CLR com opções UNSAFE ou EXTERNAL_ACCESS, será necessário habilitar a configuração “TRUSTWORTHY” do banco de dados.</p>
<div><code>ALTER DATABASE [MeuBancoDeDados]<br />
SET TRUSTWORTHY ON<br />
GO</code></div>
<p> </p>
<p><strong>Considerações finais</strong></p>
<p>Para esta demonstração estive utilizando o SQL Server 2008 e o Windows 7, mas não encontrei incompatibilidades com o SQL Server 2005 e o SQL Server 2008 R2, assim como com outras versões do Windows suportadas por estas versões do SQL Server.</p>
<p>Espero que tenham aprendido um pouco mais sobre as configurações do SQL Server, assim como adquirido preparo para os próximos posts sobre SQL-CLR que eu estarei publicando a partir da próxima semana.</p>