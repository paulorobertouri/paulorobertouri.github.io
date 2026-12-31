> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoal!</p>
<p>Estive pensando sobre algumas formas de ajudar vocês em necessidades do dia-dia, assim tive a idéia de nas próximas semanas trazer uma relação de queries que facilitam estas necessidades. Uma que eu sempre me deparo é gerar listas numéricas, assim elaborei este artigo para ajuda-los a nesta situação.</p>
<p>Então para uma lista de valores numéricos e tenho as seguintes alternativas:</p>
<p>1. Criar tabela temporária e inserir os registros um a um dentro de um WHILE? Inserir os registros um a um não será tão perfomático, mas se o fizer, não posso esquecer do NOCOUNT, para evitar as mensagens de ‘linhas afetadas’:</p>
<div><code>SET NOCOUNT ON;</code></div>
<p>2. Fazer uma consulta com vários UNIONs? Mas quantas linhas mesmo eu vou ter que digitar? Algo em torno de duas linhas para cada valor numérico? Para listas grandes… Nem pensar…</p>
<div><code>--Criando uma lista de 0-9 sem recursividade.<br />
SELECT 0 AS ID<br />
UNION ALL<br />
  SELECT 1<br />
UNION ALL<br />
  SELECT 2<br />
UNION ALL<br />
  SELECT 3<br />
UNION ALL<br />
  SELECT 4<br />
UNION ALL<br />
  SELECT 5<br />
UNION ALL<br />
  SELECT 6<br />
UNION ALL<br />
  SELECT 7<br />
UNION ALL<br />
  SELECT 8<br />
UNION ALL<br />
  SELECT 9</code></div>
<p>3. Fazer uma CTE recursiva? Pode ser, a única desvantagem será algo próximo a 9,13 leituras por linha durante a execução do código e o limite de recursividade.</p>
<div><code>--Criando uma lista de 0-9 com recursividade.<br />
;WITH Lista AS<br />
(<br />
  SELECT 0 AS ID<br />
UNION ALL<br />
  SELECT ID + 1<br />
  FROM Lista<br />
  WHERE ID &lt; 9<br />
)<br />
SELECT * FROM Lista</code></div>
<p>4. Então vamos tornar o processo prático e deixar o código mais “limpo”, criarei uma função que retornara uma lista gerada com CTE, passando como argumentos o range a ser utilizado.</p>
<div><code>--Função<br />
CREATE FUNCTION Lista(@inicial INT, @final INT)<br />
RETURNS @Resultado TABLE (valor INT)<br />
AS<br />
BEGIN <br />
  IF @inicial &lt;= @final<br />
  BEGIN<br />
    WITH CTE AS<br />
    (<br />
      SELECT @inicial AS valor<br />
      UNION ALL<br />
        SELECT valor + 1<br />
        FROM CTE<br />
        WHERE valor &lt; @final<br />
    )<br />
    INSERT INTO @Resultado (valor)<br />
      SELECT valor<br />
      FROM CTE<br />
      OPTION (MAXRECURSION 0)<br />
  END<br />
  ELSE <br />
  BEGIN<br />
    WITH CTE AS<br />
    (<br />
      SELECT @inicial AS valor<br />
      UNION ALL<br />
        SELECT valor - 1<br />
        FROM CTE<br />
        WHERE valor &gt; @final<br />
    )<br />
    INSERT INTO @Resultado (valor)<br />
      SELECT valor<br />
      FROM CTE<br />
      OPTION (MAXRECURSION 0)<br />
  END   <br />
  RETURN;<br />
END;</code></div>
<p>E as chamadas para os ranges variados.</p>
<div><code>SELECT valor FROM dbo.Lista(-10, 100000);</code></div>
<div><code>SELECT valor FROM dbo.Lista(10, -100000);</code></div>
<p>5. Mas no final a melhor alternativa é criar uma tabela no banco de dados com os valores que serão utilizados.</p>
<p>Se alguém tiver alguma outra alternativa, estou disposto a testar. Para o próximo artigo, estou pensando em funções para validação de valores numéricos.</p>
<p><strong>Artigos relacionados:</strong></p>
<p>CTE – Introdução:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/20/cte-introducao/">https://sqlfromhell.wordpress.com/2009/09/20/cte-introducao/</a></p>
<p>WHILE vs CTE – Popular tabela de testes:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/12/while-vs-cte-popular-tabela-de-testes/">https://sqlfromhell.wordpress.com/2009/09/12/while-vs-cte-popular-tabela-de-testes/</a></p>
<p>Trabalhando com Datas – Lista de meses e dias da semana:<br />
<a href="https://sqlfromhell.wordpress.com/2009/08/15/trabalhando-com-datas-lista-de-meses-e-dias-da-semana/">https://sqlfromhell.wordpress.com/2009/08/15/trabalhando-com-datas-lista-de-meses-e-dias-da-semana/</a></p>