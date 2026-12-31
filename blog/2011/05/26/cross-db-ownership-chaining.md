> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma solução muito comum para situações onde temos um usuário que precisa executar uma procedure ou VIEW que relaciona dados de outro banco de dados, mas este usuário não deve ter acesso direto a este outro banco de dados, é utilizar a opção de Cross DB Ownership Chaining (SQL Server 2005+).</p>
<p>Como exemplo desta funcionalidade, vamos criar no primeiro banco de dados, uma tabela e no segundo banco de dados, uma VIEW que retorna os valores desta tabela do primeiro banco dados:</p>
<pre class="brush: sql; notranslate">
USE DB01
GO
CREATE TABLE SuperTabela (Id INT)
GO

USE DB02
GO
CREATE VIEW SuperVisao AS
SELECT * FROM DB01.dbo.SuperTabela
WHERE ID &gt; 10
GO
</pre>
<p>Vamos criar um LOGIN para a Maria e um USER em cada um dos bancos de dados do nosso cenário:</p>
<pre class="brush: sql; notranslate">
USE [master]
GO
CREATE LOGIN Maria WITH PASSWORD = '9455w0rd'
GO

USE DB01
GO
CREATE USER Maria FOR LOGIN Maria
GO

USE DB02
GO
CREATE USER Maria FOR LOGIN Maria
GO
</pre>
<p>Em seguida, damos permissão de SELECT na VIEW que criamos ao usuário da Maria:</p>
<pre class="brush: sql; notranslate">
USE DB02
GO
GRANT SELECT ON dbo.SuperVisao TO Maria
GO
</pre>
<p><strong>Sem Cross DB Ownership Chaining</strong></p>
<p>Com o Cross DB Ownership Chaining desabilitado nos bancos de dados, primeiramente testamos se ela não tem acesso diretamente à tabela (acesso negado):</p>
<pre class="brush: sql; notranslate">
-- Desabilitando o Cross DB Ownership Chaining
USE [master]
GO
ALTER DATABASE DB01 SET DB_CHAINING OFF
GO
ALTER DATABASE DB02 SET DB_CHAINING OFF
GO

USE DB02
GO
EXECUTE AS LOGIN = 'Maria';
GO
SELECT * FROM SuperTabela
GO
REVERT
GO
</pre>
<p><span><em>Msg 229, Level 14, State 5, Line 1</em></span><br />
<span> <em> The SELECT permission was denied on the object ‘SuperTabela’, database ‘DB01’, schema ‘dbo’.</em></span></p>
<p>E testamos o acesso dela na View e teremos como retorno que ela não tem acesso a tabela:</p>
<pre class="brush: sql; notranslate">
USE DB02
GO
EXECUTE AS LOGIN = 'Maria';
GO
SELECT * FROM SuperVisao
GO
REVERT
GO
</pre>
<p><span><em>Msg 229, Level 14, State 5, Line 1</em></span><br />
<span> <em> The SELECT permission was denied on the object ‘SuperTabela’, database ‘DB01’, schema ‘dbo’.</em></span></p>
<p><strong>Com Cross DB Ownership Chaining</strong></p>
<p>Habilitamos o Cross DB Ownership Chaining, e testamos o acesso dela à tabela (acesso negado):</p>
<pre class="brush: sql; notranslate">
-- Habilitando o Cross DB Ownership Chaining
USE [master]
GO
ALTER DATABASE DB01 SET DB_CHAINING OFF
GO
ALTER DATABASE DB02 SET DB_CHAINING OFF
GO

USE DB02
GO
EXECUTE AS LOGIN = 'Maria';
GO
SELECT * FROM SuperTabela
GO
REVERT
GO
</pre>
<p><span><em>Msg 229, Level 14, State 5, Line 1</em></span><br />
<span> <em> The SELECT permission was denied on the object ‘SuperTabela’, database ‘DB01’, schema ‘dbo’.</em></span></p>
<p>Agora, testamos o acesso á VIEW, e ela terá o acesso sem problemas:</p>
<pre class="brush: sql; notranslate">
USE DB02
GO
EXECUTE AS LOGIN = 'Maria';
GO
SELECT * FROM SuperVisao
GO
REVERT
GO
</pre>
<p><span><em>Id</em></span><br />
<span><em> ———–</em></span><br />
<span><em> (0 row(s) affected)</em></span></p>
<p>Caso você dar o acesso da Maria á tabela do primeiro banco de dados, não será necessário utilizar a opção “Cross DB Ownership Chaining”.</p>
<p>Também é possível habilitar esta opção em todo o servidor com o seguinte comando:</p>
<pre class="brush: sql; notranslate">
sp_configure 'cross db ownership chaining', 1
GO
RECONFIGURE
GO
</pre>
<p><strong>Referências:</strong><br />
<a href="http://msdn.microsoft.com/en-us/library/ms188694.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms188694.aspx</a></p>