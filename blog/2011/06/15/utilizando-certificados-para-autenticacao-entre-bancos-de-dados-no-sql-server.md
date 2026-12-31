> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma alternativa mais saudável para cenários onde é necessário executar stored procedures, funções, triggers e assemblies que requerem utilizar objetos de outros bancos de dados, é a utilização de certificados, ao invés da já conhecida configuração de <a title="Cross DB Ownership Chaining" href="https://sqlfromhell.wordpress.com/2011/05/26/cross-db-ownership-chaining/" target="_blank" rel="noopener noreferrer">Cross DB Ownership Chaining</a>.</p>
<p>A desvantagem dos certificados se dá a complexidade na utilização dos mesmos, mas com a demonstração a seguir, acredito que vocês terão poucas dúvidas.</p>
<p>Para o início da demonstração, temos dois bancos de dados com <a title="Cross DB Ownership Chaining" href="https://sqlfromhell.wordpress.com/2011/05/26/cross-db-ownership-chaining/" target="_blank" rel="noopener noreferrer">Cross DB Ownership Chaining</a> desabilitado (configuração padrão em muitos cenários), onde teremos uma stored procedure em um banco tentando acessar uma tabela de outro.</p>
<pre class="brush: sql; notranslate">-- Criando os bancos de dados
CREATE DATABASE DB01;

ALTER DATABASE DB01 SET DB_CHAINING OFF;

CREATE DATABASE DB02;

ALTER DATABASE DB02 SET DB_CHAINING OFF;
GO

-- Criando a tabela
USE DB01;
GO
CREATE TABLE SuperTabela (Id INT);
GO

-- Criando a stored procedure
USE DB02;
GO
CREATE PROC SuperProc AS
	SELECT * FROM DB01.dbo.SuperTabela
	WHERE ID &gt; 10;
GO</pre>
<p>A nossa usuária Maria somente terá acesso á stored procedure, mas não a tabela, logo numa tentativa de utilizar o usuário dela para executar a stored procecure teremos um erro por falta de permissão:</p>
<pre class="brush: sql; notranslate">-- Criando a usuária Maria
USE [master];
GO
CREATE LOGIN Maria WITH PASSWORD = '9455w0rd';
GO

USE DB02;
GO
CREATE USER Maria FOR LOGIN Maria;
GO

-- Permitindo o acesso à stored procedure
USE DB02;
GO
GRANT EXEC ON dbo.SuperProc TO Maria;
GO

-- Executando a stored procedure
USE DB02;
GO
EXECUTE AS LOGIN = 'Maria';
GO
EXEC dbo.SuperProc;
GO
REVERT;
GO</pre>
<p><span><em>Msg 916, Level 14, State 1, Procedure SuperProc, Line 2</em></span><br />
<span><em> The server principal “Maria” is not able to access the database “DB01” under the current security context.<br />
Ah “Maria” sua n00b!!</em></span></p>
<p>Agora para resolver a questão da permissão, criaremos um certificado no banco de dados onde esta a tabela que precisamos de acesso, e permitimos acesso a esta tabela por meio de um usuário criado a partir deste certificado:</p>
<pre class="brush: sql; notranslate">USE DB01;
GO

-- Criando o certificado
CREATE CERTIFICATE CERT_DB01
	ENCRYPTION BY PASSWORD = '5up3r53nh4'
	WITH SUBJECT = 'CERT_DB01';

-- Criando um usuário a partir do certificado
CREATE USER USU_CERT_DB01
	FOR CERTIFICATE CERT_DB01;

-- Permitindo acesso do usuário à tabela
GRANT SELECT ON dbo.SuperTabela
	TO USU_CERT_DB01;</pre>
<p>Salvamos o certificado para o movimentarmos para o outro banco de dados:</p>
<pre class="brush: sql; notranslate">-- Salvando o certificado para movimentar para o outro banco de dados
BACKUP CERTIFICATE CERT_DB01
	TO FILE = 'C:\Projetos\CERT_DB01.cer'
	WITH PRIVATE KEY (
		DECRYPTION BY PASSWORD = '5up3r53nh4',
		FILE = 'C:\Projetos\CERT_DB01.pvk',
		ENCRYPTION BY PASSWORD = '5up3r53nh4-01'
	);

-- Apagando a chave privada do certificado
ALTER CERTIFICATE CERT_DB01
	REMOVE PRIVATE KEY;
GO</pre>
<p>Restauramos o certificado onde esta a stored procedure, e assinamos a stored procedure com o certificado:</p>
<pre class="brush: sql; notranslate">USE DB02;
GO

-- Restaurando o ceritificado no banco de dados
CREATE CERTIFICATE CERT_DB01
	FROM FILE = 'C:\Projetos\CERT_DB01.cer'
	WITH PRIVATE KEY (
		DECRYPTION BY PASSWORD = '5up3r53nh4-01',
		FILE = 'C:\Projetos\CERT_DB01.pvk',
		ENCRYPTION BY PASSWORD = '5up3r53nh4'
	);
GO

-- Assinando a stored procedure com o certificado
ADD SIGNATURE TO dbo.SuperProc
	BY CERTIFICATE CERT_DB01
	WITH PASSWORD = '5up3r53nh4';
GO</pre>
<p>Agora podemos executar a stored procedure com o usuário da Maria sem problemas:</p>
<pre class="brush: sql; notranslate">-- Executando a stored procedure
USE DB02;
GO
EXECUTE AS LOGIN = 'Maria';
GO
EXEC dbo.SuperProc;
GO
REVERT;
GO</pre>
<p>Por fim, finalizamos o cenário:</p>
<pre class="brush: sql; notranslate">-- Finalizando o cenário
USE [master];

DROP DATABASE DB01;

DROP DATABASE DB02;

DROP LOGIN Maria;
GO</pre>