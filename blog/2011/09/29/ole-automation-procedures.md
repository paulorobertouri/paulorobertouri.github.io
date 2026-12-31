> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas,</p>
<p>Como nem sempre será possível usar <a title="WebService e funções CLR no SQL Server" href="https://sqlfromhell.wordpress.com/2010/03/07/webservice-e-funes-clr-no-sql-server/" target="_blank" rel="noopener noreferrer">SQL CLR para acessar um Web Service no SQL Server 2005+</a>, seja pelo fato de você estar trabalhando com um SQL Server 2000 ou por não permitirem usar SQL CLR em alguns cenários, nos restam poucas alternativas.</p>
<p>Uma alternativa “simples” e forma a manter este processo em T-SQL, é o uso de os componentes COM+ ou OLE (como preferir), com o qual teremos um script T-SQL um pouco estranho, inseguro e instável na maioria das vezes, semelhante a um script feito em VBScript ou ASP Classic.</p>
<p>Se não conhecem VBScript, abaixo segue um exemplo de script para ler o retorno de <a href="http://www.webservicex.net/globalweather.asmx" target="_blank" rel="noopener noreferrer">Web Service que recupera dados sobre a temperatura de uma determinada cidade</a>:</p>
<pre class="brush: vb; notranslate">Dim objHTTP, strResponse, url

set objHTTP = CreateObject("Microsoft.XMLHTTP")

'set objHTTP = CreateObject("Msxml2.XMLHTTP")

url = "http://www.webservicex.net/globalweather.asmx/GetWeather?CityName=CURITIBA&amp;CountryName=BRAZIL"

objHTTP.Open "get", url, False

objHTTP.Send()

strResponse = objHTTP.responseText

MsgBox strResponse</pre>
<p>No SQL Server, o uso de componentes COM+ é feito por procedures específicas, as <a title="OLE Automation Stored Procedures (Transact-SQL)" href="http://msdn.microsoft.com/en-us/library/ms190501.aspx" target="_blank" rel="noopener noreferrer">Ole Automation Procedures</a>, que não estão habilitadas por padrão (ainda bem). Logo se faz necessário habilitá-las, já que vamos fazer uso delas neste artigo:</p>
<pre class="brush: sql; notranslate">EXEC sp_configure 'show advanced options', 1
GO
RECONFIGURE
GO
EXEC sp_configure 'Ole Automation Procedures', 1
GO
RECONFIGURE
GO
EXEC sp_configure 'show advanced options', 0
GO
RECONFIGURE
GO</pre>
<p>Por padrão as Ole Automation Procedures são exclusivas do “sysadmin”, mas é possível dar permissão para executá-las aos usuários do banco de dados “master”, exemplo (para permissão destas procedures em outros bancos de dados, confira os artigos relacionados):</p>
<pre class="brush: sql; notranslate">USE master
GO

CREATE LOGIN [Maria] WITH PASSWORD=N'1234'
, CHECK_EXPIRATION=OFF
, CHECK_POLICY=OFF
GO

CREATE USER [Maria] FOR LOGIN [Maria]
GO

GRANT EXECUTE ON sys.sp_OACreate TO [Maria]
GO

GRANT EXECUTE ON sys.sp_OAMethod TO [Maria]
GO

GRANT EXECUTE ON sys.sp_OADestroy TO [Maria]
GO

EXECUTE AS LOGIN = 'Maria'
GO</pre>
<p>Para o nosso exemplo, vou utilizar a mesma ideia do que foi feito em VBScript, para recuperar a temperatura da cidade de Curitiba do Web Service pelo SQL Server:</p>
<pre class="brush: sql; notranslate">DECLARE @objHTTP INT, @url VARCHAR(255)

DECLARE @return INT, @responseXml INT, @text NVARCHAR(4000), @xml XML

-- Criando a 'instância' do componentes

EXEC @return = sp_OACreate 'Microsoft.XMLHTTP', @objHTTP OUT

-- Componente alternativo

-- EXEC @return = sp_OACreate 'Msxml2.XMLHTTP', @objHTTP OUT

-- Verificando se a chamada obteve sucesso.

IF @return = 0 PRINT 'COM... OK'

SET @url = 'http://www.webservicex.net/globalweather.asmx/GetWeather?CityName=CURITIBA&amp;CountryName=BRAZIL'

-- Chamando o método Open, informando a url

EXEC @return = sp_OAMethod @objHTTP, 'Open', NULL, 'GET', @url, 0

IF @return = 0 PRINT 'Open... OK'

-- Chamando o método Send

EXEC @return = sp_OAMethod @objHTTP, 'Send'

IF @return = 0 PRINT 'Send... OK'

-- Recuperando a resposta do Web Service

EXEC @return = sp_OAMethod @objHTTP, 'ResponseXML', @responseXml OUT

IF @return = 0 PRINT 'ResponseXML... OK'

-- Extraindo uma parte específica da resposta

EXEC @return = sp_OAMethod @responseXml, 'Text', @text OUT

IF @return = 0 PRINT 'Text... OK'

-- Recuperando a temperatura

SET @xml = CAST(@text AS XML)

SELECT @xml.value('(/CurrentWeather/Temperature)[1]', 'varchar(20)')

GO</pre>
<p>Assim como qualquer outra feature, use-a com moderação, e esperamos que ela não venha mais existir em futuras versão do SQL Server já que pode ser facilmente e melhor substituida por <a title="Trabalhando com SQL CLR – Resumo" href="https://sqlfromhell.wordpress.com/2011/01/03/trabalhando-com-sql-clr/" target="_blank" rel="noopener noreferrer">SQL CLR</a>.</p>
<p><strong>Artigos relacionados:</strong></p>
<p><a title="Utilizando certificados para autenticação entre bancos de dados no SQL Server" href="https://sqlfromhell.wordpress.com/2011/06/15/utilizando-certificados-para-autenticacao-entre-bancos-de-dados-no-sql-server/" target="_blank" rel="noopener noreferrer">Delegando permissões e acesso entre bancos de dados por meio de certificados no SQL Server</a></p>
<p><a title="Cross DB Ownership Chaining" href="https://sqlfromhell.wordpress.com/2011/05/26/cross-db-ownership-chaining/" target="_blank" rel="noopener noreferrer">Delegando permissões e acesso entre bancos de dados por meio do Cross DB Ownership Chaining no SQL Server</a></p>