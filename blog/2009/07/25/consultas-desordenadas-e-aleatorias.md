> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>A idéia inicial deste post é trabalhar com ordem desordenada! Não se surpreenda, nem diga que estou louco, mas o que estou tratando é algo comum do dia-a-dia.</p>
<p>Vamos à situação, imagina que você possui uma tabela de categoria de produtos, com os seguintes dados:</p>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td><strong>Código</strong></td>
<td><strong>Nome</strong></td>
</tr>
<tr>
<td>1</td>
<td>Sapatos</td>
</tr>
<tr>
<td>2</td>
<td>Cintos</td>
</tr>
<tr>
<td>3</td>
<td>Chapeis</td>
</tr>
<tr>
<td>4</td>
<td>Calçar</td>
</tr>
<tr>
<td>5</td>
<td>Casacos</td>
</tr>
<tr>
<td>6</td>
<td>Camisas</td>
</tr>
<tr>
<td>7</td>
<td>Meias</td>
</tr>
<tr>
<td>8</td>
<td>Pijamas</td>
</tr>
<tr>
<td>9</td>
<td>Outros</td>
</tr>
</tbody>
</table>
<p> </p>
<p>Mas agora o cliente deseja que sempre a categoria “Outros” apareça em primeiro em um determinado relatório. Ok, você em minutos vai à query:</p>
<div><code>SELECT Código, Nome FROM Categoria</code></div>
<p>E altera para:</p>
<div><code>SELECT Código, Nome FROM Categoria ORDER BY Código DESC</code></div>
<p>Resultado disso, agora o cliente te avisa que quer as categorias bagunçadas… Possivelmente isso quer dizer, que ele quer que a categoria “Outros” fique como primeira, mas que as outras continuem em alguma ordem (possivelmente por nome). Agora temos as seguintes soluções:</p>
<p>Criar uma coluna nova na tabela para determinar a ordem da tabela? Ok, é uma ótima idéia, se você possui acesso para alterar a estrutura das tabelas do banco de dados. Sem contar que será necessário reordenar os valores da coluna a cada nova categoria.</p>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td><strong>Código</strong></td>
<td><strong>Nome</strong></td>
<td><strong>Ordem</strong></td>
</tr>
<tr>
<td>1</td>
<td>Sapatos</td>
<td>9</td>
</tr>
<tr>
<td>2</td>
<td>Cintos</td>
<td>6</td>
</tr>
<tr>
<td>3</td>
<td>Chapeis</td>
<td>5</td>
</tr>
<tr>
<td>4</td>
<td>Calçar</td>
<td>2</td>
</tr>
<tr>
<td>5</td>
<td>Casacos</td>
<td>4</td>
</tr>
<tr>
<td>6</td>
<td>Camisas</td>
<td>3</td>
</tr>
<tr>
<td>7</td>
<td>Meias</td>
<td>7</td>
</tr>
<tr>
<td>8</td>
<td>Pijamas</td>
<td>8</td>
</tr>
<tr>
<td>9</td>
<td>Outros</td>
<td>1</td>
</tr>
</tbody>
</table>
<p> </p>
<p>Ou fazer união do registro “Outros” com os outros resultados:</p>
<div><code>SELECT Código, Nome FROM Categoria<br />
  WHERE Código = 9<br />
<span>UNION<br />
</span>SELECT Código, Nome FROM Categoria<br />
  WHERE Código &lt;&gt; 9</code></div>
<p>Ok, não funcionou a união… Então o jeito é apelar:</p>
<div><code>SELECT Código, Nome, <span>'' AS Ordem</span> FROM Categoria<br />
  WHERE Código = 9<br />
UNION <span><br />
</span>SELECT Código, Nome, <span>Nome AS Ordem</span> FROM Categoria<br />
  WHERE Código &lt;&gt; 9<br />
<span>ORDER BY Ordem</span></code></div>
<p>Bem, segue agora minha idéia de solução, ela executa 20% mais rápido, possui um plano de execução bem menor, mais a facilidade de manutenção:</p>
<div><code>SELECT Código, Nome FROM Categoria<br />
ORDER BY<br />
  CASE Código<br />
    WHEN 8 THEN ''<br />
    ELSE Nome<br />
  END;</code></div>
<p>Propostas as soluções, agora é escolher a melhor e aplicá-la.</p>
<p>A possibilidade de usar CASE ou funções para ordenação permite solucionar necessidades diversas de ordenação, como gerar uma consulta ordenada aleatoriamente:</p>
<div><code>SELECT * FROM Tabela<br />
ORDER BY <span>NEWID()</span></code></div>
<p>E algumas queries estranhas:</p>
<div><code>SELECT * FROM Tabela<br />
ORDER BY<br />
  CASE<br />
    WHEN Código &gt; 5 THEN 0 – Código<br />
    ELSE Código<br />
  END;</code></div>
<p>Se alguém tiver alguma outra proposta, por favor, informem.</p>
<p>Até o próximo post!</p>