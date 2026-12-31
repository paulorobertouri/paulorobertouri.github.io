> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>É muito comum aparecer no dia a dia, muitas necessidades estranhas para trabalhar com SQL, principalmente quando se trabalha com os campos de data. Mas a sensação de superar obstáculos somente pode ter sentido com estes pequenos e mirabolantes desafios aparecem, e a vontade de dar um jeitinho no SQL começa aparecer.</p>
<p>Para enterrar o tópico “Trabalhando com datas”, segue dois desafios legais que já encontrei.</p>
<p>Retornando o primeiro dia da mês:</p>
<div><code>DECLARE @DATA DATETIME<br />
SET @DATA = GETDATE()<br />
SELECT CONVERT(VARCHAR, @DATA - DAY(@DATA) + 1, 103) as PrimeiroDiaDoMes<br />
<span>Ou</span><br />
SELECT CONVERT(VARCHAR, @DATA - DATEPART(DAY, @DATA) + 1, 103) as PrimeiroDiaDoMes</code></div>
<p>Retornando o número da semana do mês:</p>
<div><code>DECLARE @DATA DATETIME<br />
SET @DATA = GETDATE()<br />
SELECT DATEPART(WK, @DATA) - DATEPART(WK, @DATA - DAY(@DATA) + 1) + 1 as SemanaDoMes<br />
<span>Ou</span><br />
SELECT DATEPART(WEEK, @DATA) - DATEPART(WEEK, @DATA - DATEPART(DAY, @DATA) + 1) + 1 as SemanaDoMes</code></div>
<p>Valeu Maikel pelo desafio e por liberar que fosse postado!</p>