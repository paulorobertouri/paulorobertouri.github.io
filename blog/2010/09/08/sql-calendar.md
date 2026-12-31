> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Eu sou aquele tipo de idealista que acredita que <strong>é possível fazer qualquer coisa, até mesmo sem a ferramenta certa</strong> e que o único limite que existe é o “ambiente”, no caso da informática, o hardware. Gosto de afirmar isso aos meus alunos e companheiros, e como desafio, gosto de propor a criação de algo inusitado (utilizando os recursos que estão aprendendo), provando assim que não sou o único louco deste mundo!</p>
<p>Para demonstrar o que seria este algo inusitado, meu exemplo de como utilizar CTE, PIVOT e funções de data para criar algo para o qual o SQL “não nasceu”, exemplo:</p>
<pre class="brush: sql; notranslate">DECLARE @Mes INT
,@Ano INT

SELECT @Mes = 8
,@Ano = 2010

;WITH CTE (Data) AS
(
  SELECT DATEADD(year, @Ano - 1900, DATEADD(month, @Mes - 1, 0))
  UNION ALL
  SELECT Data+1
  FROM CTE
  WHERE MONTH(Data + 1) = @Mes
)
SELECT
  [1] AS [Domingo]
, [2] AS [Segunda-Feira]
, [3] AS [Terça-Feira]
, [4] AS [Quarta-Feira]
, [5] AS [Quinta-Feira]
, [6] AS [Sexta-Feira]
, [7] AS [Sábado]
FROM (
	SELECT DAY(Data) AS Dia, DATEPART(weekday, Data) DiaSemana, DATEPART(week, Data) Semana
	FROM CTE
) AS Datas
PIVOT
(
	MAX(Dia) FOR DiaSemana
	IN ([1], [2], [3], [4], [5], [6], [7])
) AS A
</pre>
<p>E como resultado, o SQL Calendar:<br />
<img data-attachment-id="2308" data-permalink="https://sqlfromhell.wordpress.com/2010/09/08/sql-calendar/sql_calendar/" data-orig-file="/blog/archive-media/e714055df74ffc160b98.jpg" data-orig-size="522,136" data-image-title="sql_calendar" data-image-description data-image-caption data-large-file="/blog/archive-media/e714055df74ffc160b98.jpg" title="SQL Calendar" src="/blog/archive-media/e714055df74ffc160b98.jpg" alt="SQL Calendar" /></p>