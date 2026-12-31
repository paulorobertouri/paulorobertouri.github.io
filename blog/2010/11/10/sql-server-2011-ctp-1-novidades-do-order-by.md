> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Com o lançamento do Denali, finalmente irá acabar a era das paginações baseadas em sub consultas no SQL Server, surgindo algo semelhante ao LIMIT OFFSET que temos no MySQL e PostGreSQL, conforme demonstrado abaixo:</p>
<pre class="brush: sql; notranslate">
-- Primeira página
SELECT FirstName, LastName, ContactID
FROM Person.Contact
ORDER BY ContactID
	OFFSET 0 ROWS
	FETCH NEXT 10 ROWS ONLY

-- Próxima página
SELECT FirstName, LastName, ContactID
FROM Person.Contact
ORDER BY ContactID
	OFFSET 10 ROWS
	FETCH NEXT 10 ROWS ONLY
</pre>
<p>Mas como eram feitas as paginações antes do Denali?</p>
<p>Com ROW_NUMBER:</p>
<pre class="brush: sql; notranslate">
-- Primeira página
SELECT FirstName, LastName, ContactID
FROM (
	SELECT
		 ROW_NUMBER() OVER (ORDER BY ContactID)
			AS Registro
		,FirstName
		,LastName
		,ContactID
	FROM Person.Contact
) AS Contact
WHERE Registro BETWEEN 1 AND 10

-- Próxima página
SELECT FirstName, LastName, ContactID
FROM (
	SELECT
		 ROW_NUMBER() OVER (ORDER BY ContactID)
			AS Registro
		,FirstName
		,LastName
		,ContactID
	FROM Person.Contact
) AS Contact
WHERE Registro BETWEEN 11 AND 20
</pre>
<p>Com TOP:</p>
<pre class="brush: sql; notranslate">
-- Próxima página
SELECT FirstName, LastName, ContactID
FROM (
	SELECT TOP 10 FirstName, LastName, ContactID
	FROM (
		SELECT TOP 20
			 FirstName
			,LastName
			,ContactID
		FROM Person.Contact
		ORDER BY ContactID
	) AS Contact
	ORDER BY ContactID DESC
) AS Contact
ORDER BY ContactID
</pre>
<p>Com tabela temporária:</p>
<pre class="brush: sql; notranslate">
-- Próxima página
CREATE TABLE #TMP (
	 Registro INT IDENTITY(1, 1) PRIMARY KEY
	,FirstName NVARCHAR(100) NOT NULL
	,LastName NVARCHAR(100) NOT NULL
	,ContactID INT NOT NULL
)

INSERT INTO #TMP
SELECT TOP 20
	 FirstName
	,LastName
	,ContactID
FROM Person.Contact
ORDER BY ContactID

SELECT FirstName, LastName, ContactID
FROM #TMP
WHERE Registro BETWEEN 11 AND 20

DROP TABLE #TMP
</pre>
<p>Se alguém tiver alguma contribuição de outra forma de paginação das antigas versões do SQL Server, pode enviar, que ela poderá ser colocada no blog!</p>
<p>Hoje, comecei a acreditar no poder do MS Connect:<br />
<a target="_blank" href="https://connect.microsoft.com/SQLServer/feedback/details/124495/implement-limit-keyword" rel="noopener noreferrer">https://connect.microsoft.com/SQLServer/feedback/details/124495/implement-limit-keyword</a></p>