> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Por questões pessoais acabei não sendo muito fã de WHILE (laço de repetição) em código T-SQL, principalmente pelo fato de WHILE lembrar CURSOR e CURSOR levam a algumas rotinas nada performáticas, no lugar de desenvolver consultas SQL um pouco mais elaboradas.</p>
<p>Para popular tabelas de testes e demonstração é comum encontrar exemplo com WHILE, mas quero deixar minha proposta utilizando CTE.</p>
<p>No código abaixo crio uma tabela comum encontrada em demonstrações de Sql Tuning, por utilizar uma coluna do tipo char de tamanho quase absurdo.</p>
<p><em>Obs.: Se for utilizar WHILE, utilize “SET NOCOUNT ON” para evitar ter receber um monte de mensagens de “linhas afetadas”.</em></p>
<div><code>CREATE TABLE TabelaDeTestes<br />
(<br />
  idTab INT,<br />
  textoTab CHAR(5000)<br />
)<br />
GO</code></div>
<p>Declaro a variável que será incrementada durante a execução do WHILE:</p>
<div>DECLARE @I INT<br />
SET @I = 0</div>
<p>Enfim o desenvolvo o WHILE populando a tabela de teste com a variável incrementada e um texto gerado pela função NEWID (Função responsável por gerar GUID no T-SQL).</p>
<div><code>WHILE @I &lt; 1000<br />
BEGIN<br />
  SET @I = @I + 1<br />
  INSERT INTO TabelaDeTestes (idTab, textoTab)<br />
  VALUES (@I, NEWID())<br />
END<br />
GO</code></div>
<p> Ok, feito o método tradicional com WHILE, vamos para a minha proposta com CTE. Primeiramente crio um CTE recursivo. </p>
<div><code>;WITH Cte (idTab, textoTab)<br />
AS<br />
(<br />
SELECT 1, NEWID()<br />
UNION ALL<br />
SELECT idTab + 1, NEWID() FROM Cte<br />
WHERE idTab &lt;= 1000<br />
)</code></div>
<p>Depois um tradicional “INSERT INTO tabela SELECT” com um HINT para aumentar o limite de recursividade da CTE para 1000. </p>
<div><code>INSERT INTO TabelaDeTestes (idTab, textoTab)<br />
SELECT idTab, textoTab FROM Cte<br />
<span>OPTION (MAXRECURSION 1000)</span></code></div>
<p>De qualquer forma CTE possui várias limitações, seja pelo número de recursividades que por padrão é 100 e com o HINT utilizado até 32767, mas seu desempenho é muito superior as ronitas desenvolvidas com o WHILE, vale a pena testar.</p>
<p>Espero que tenham gostado do post e os motivado a desenvolver consultas bem elaboradas em SQL, deixando sempre como última alternativa utilização de estruturas WHILE e afins, então pessoas até o próximo post!</p>
<p> </p>
<p><strong>Posts relacionados:</strong></p>
<p>Gerando lista de meses e dias da semana com CTE:<br />
<a href="https://sqlfromhell.wordpress.com/2009/08/15/trabalhando-com-datas-lista-de-meses-e-dias-da-semana/">https://sqlfromhell.wordpress.com/2009/08/15/trabalhando-com-datas-lista-de-meses-e-dias-da-semana/</a></p>
<p>Gerando consultas desordenadas e aleatórias:<br />
<a href="https://sqlfromhell.wordpress.com/2009/07/25/consultas-desordenadas-e-aleatorias/">https://sqlfromhell.wordpress.com/2009/07/25/consultas-desordenadas-e-aleatorias/</a></p>