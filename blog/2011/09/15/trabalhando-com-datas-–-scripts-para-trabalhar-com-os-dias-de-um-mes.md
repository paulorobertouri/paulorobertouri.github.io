> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas,</p>
<p>Nestes dias, dando uma olhada em alguns rascunhos do blog, encontrei quatro scripts que considero interessante compartilhar, principalmente pelo fato deles evoluírem de um para outro de forma bem clara.</p>
<p>O primeiro script recupera o último dia do mês:</p>
<pre class="brush: sql; notranslate">DECLARE @Mes INT = 2, @Ano INT = 2011

DECLARE @DtaFinal DATETIME

SET @DtaFinal = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes, 0)) - 1

SELECT CONVERT(VARCHAR, @DtaFinal, 103) AS [Último dia de um determinado mês]

GO</pre>
<p>Este segundo, usa a função DATEPART para recuperar a quantidade de dias do mês:</p>
<pre class="brush: sql; notranslate">DECLARE @Mes INT = 2, @Ano INT = 2011

DECLARE @DtaFinal DATETIME

SET @DtaFinal = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes, 0)) - 1

SELECT DATEPART(DAY, @DtaFinal) AS [Número de dias de um determinado mês]

GO</pre>
<p>Este terceiro script, usa uma CTE para relacionar os dias de um determinado mês:</p>
<pre class="brush: sql; notranslate">DECLARE @Mes INT = 2, @Ano INT = 2011

DECLARE @Num INT
DECLARE @DtaInicio DATETIME
DECLARE @DtaFinal DATETIME

SET @DtaInicio = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes - 1, 0))
SET @DtaFinal = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes, 0)) - 1

;WITH CTE (Dta) AS (
	SELECT @DtaInicio
	UNION ALL
	SELECT Dta + 1
	FROM CTE
	WHERE Dta &lt; @DtaFinal
)

SELECT Dta AS [Dia] FROM CTE

GO</pre>
<p>E este ultimo script, usa um CASE em combinação de um COUNT para contar a quantidade de sábados e domingos de um determinado mês:</p>
<pre class="brush: sql; notranslate">DECLARE @Mes INT = 2, @Ano INT = 2011

DECLARE @Num INT
DECLARE @DtaInicio DATETIME
DECLARE @DtaFinal DATETIME

SET @DtaInicio = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes - 1, 0))
SET @DtaFinal = DATEADD(YEAR, @Ano - 1900, DATEADD(MONTH, @Mes, 0)) - 1

;WITH CTE (Dta) AS (
	SELECT @DtaInicio
	UNION ALL
	SELECT Dta + 1
	FROM CTE
	WHERE Dta &lt; @DtaFinal
)

--DATEPART(W, Dta) = 1 // Domingo
--DATEPART(W, Dta) = 7 // Sábado
SELECT @Num = COUNT(CASE WHEN DATEPART(W, Dta) IN (1, 7) THEN 1 END) FROM CTE

SELECT @Num AS [Número de sábado e domingos de um determinado mês]

GO</pre>
<p><strong>Artigos relacionados:</strong></p>
<p><a title="Trabalhando com datas – Cálculos com meses" href="https://sqlfromhell.wordpress.com/2009/08/22/trabalhando-com-datas-desafio/" target="_blank" rel="noopener noreferrer">Descobrindo o primeiro dia e o número de semanas de um mês</a></p>
<p><a title="Trabalhando com datas – Lista de meses e dias da semana" href="https://sqlfromhell.wordpress.com/2009/08/15/trabalhando-com-datas-lista-de-meses-e-dias-da-semana/" target="_blank" rel="noopener noreferrer">Lista de meses e dias da semana</a></p>
<p><a title="Trabalhando com datas – Extraindo informações" href="https://sqlfromhell.wordpress.com/2009/08/08/trabalhando-com-datas-extraindo-informacoes/" target="_blank" rel="noopener noreferrer">Recuperando informações de dia, mes, ano, hora, minuto, segundo de datas</a></p>
<p><a title="Trabalhando com datas – dia/mes/ano" href="https://sqlfromhell.wordpress.com/2009/08/01/trabalhando-com-datas/" target="_blank" rel="noopener noreferrer">Trabalhando com formatação de datas</a></p>
<p><a title="Query 4 Fun – SQL Calendar!!!" href="https://sqlfromhell.wordpress.com/2010/09/08/sql-calendar/" target="_blank" rel="noopener noreferrer">Criando um calendário pelo SQL</a></p>