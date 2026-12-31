> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Depois de ter visto o artigo do <a href="http://twitter.com/rhartskeerl" target="_blank" rel="noopener noreferrer">@rhartskeerl</a> sobre Contained Database (ref.: <a href="http://wp.me/p15RME-13" target="_blank" rel="noopener noreferrer">http://wp.me/p15RME-13</a>) do SQL Server 2011, resolvi testar a possibilidade de criar usuário <strong>com senha</strong> no banco de dados, isso mesmo, sem a necessidade de login para o usuário ter senha e por consequência, sem usuários órfãos!</p>
<p>O primeiro passo é configurar o servidor para permitir SQL Authentication:<br />
<a href="https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa</a></p>
<p><img src="/blog/archive-media/0daf670bc00f27f25cbf.png" alt="" /></p>
<p>E habilitar “Contained Databases”:</p>
<p><img src="/blog/archive-media/ff7f20168b22373b382b.png" alt="" /></p>
<p>Por SQL:</p>
<pre class="brush: sql; notranslate">
sp_configure 'show advanced options', 1
GO
RECONFIGURE
GO
sp_configure 'contained database authentication', 1
GO
sp_configure 'show advanced options', 0
GO
RECONFIGURE
GO
</pre>
<p>Depois de reiniciar o serviço do SQL Server para aplicar a configuração do SQL Authentication, vamos configurar o banco de dados para Containment type “Partial”:</p>
<p><img src="/blog/archive-media/ed4187804a0810771bdc.png" alt="" /></p>
<p>Por SQL:</p>
<pre class="brush: sql; notranslate">
USE [master]
GO
ALTER DATABASE [Quitanda] SET CONTAINMENT = PARTIAL WITH NO_WAIT
GO
</pre>
<p>Depois de configurado o banco de dados, é possível verificar novas configurações habilitadas no nível de banco de dados, conforme demonstrado acima (basicamente, configurações de trigger e idiomas).</p>
<p>E agora, um novo tipo de usuário no nível de banco de dados estará disponível, “SQL user with password”:</p>
<p><img src="/blog/archive-media/101a2d8cbd1e3b8a066c.png" alt="" /></p>
<p>Por SQL:</p>
<pre class="brush: sql; notranslate">
USE [Quitanda]
GO
CREATE USER [Vendedor] WITH PASSWORD=N'123', DEFAULT_SCHEMA=[dbo]
GO
</pre>
<p>Para se conectar com este novo usuário, é necessário informar o nome do usuário e senha:</p>
<p><img src="/blog/archive-media/d771fcf4cba56d5e7f17.png" alt="" /></p>
<p>E nas opções da conexão, informar qual o banco de dados que este usuário irá se conectar, ou a conexão falhará:</p>
<p><img src="/blog/archive-media/3c7ad73dcc1d4fae2eeb.png" alt="" /></p>
<p>Por fim, a conexão é realizada:</p>
<p><img src="/blog/archive-media/e5483aaa3c6b83cdcd68.png" alt="" /></p>
<p>Caso já exista um login do SQL Server com o mesmo nome do usuário do Contained Database, não haverá conflito, mas é importante lembrar que a autenticação no Contained Database (no caso, informando o “Connect to database”) valerá da autenticação mais específica, no caso o usuário do banco de dados, falhando a tentativa de autenticação com o login, se esta autenticação for realizada sobre um banco de dados que já possua um usuário com o mesmo nome deste login e senha distinta.</p>