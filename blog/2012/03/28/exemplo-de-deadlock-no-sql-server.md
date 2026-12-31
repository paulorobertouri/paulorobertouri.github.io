> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><a title="Deadlock" href="http://pt.wikipedia.org/wiki/Deadlock" target="_blank" rel="noopener noreferrer">Deadlock</a> acontece quando dois ou mais processos são impedidos de prosseguir pois um estar bloqueando o outro, como exemplo, duas pessoas estão querendo usar o mesmo telefone para ligar para números diferentes, enquanto uma delas não ceder sua vez, nenhuma irá conseguir ligar.</p>
<p>No nível de transações de banco de dados não é muito diferente, teremos duas tabelas em nosso banco de dados:</p>
<pre class="brush: sql; notranslate">
CREATE TABLE Pagamentos (ID INT PRIMARY KEY)
GO
CREATE TABLE Contas (ID INT PRIMARY KEY)
GO</pre>
<p>Agora, imagine que um cliente, o senhor 52, irá abrir uma transação para inserir um registro na tabela de pagamentos:</p>
<pre class="brush: sql; notranslate">
BEGIN TRAN
GO
INSERT INTO Pagamentos VALUES(1)
GO</pre>
<p>E ao mesmo tempo, outro cliente, o senhor 55, irá inserir um registro na tabela de contas:</p>
<pre class="brush: sql; notranslate">
BEGIN TRAN
GO
INSERT INTO Contas VALUES(1)
GO</pre>
<p>Até ai, tudo bem, as transações estão abertas, o senhor 55 e o senhor 52 estão utilizando tabelas totalmente diferentes. Mas o senhor 55 lembra que além de inserir um registro na tabela de contas, ele precisa inserir um registro na tabela de pagamentos na mesma transação, assim ele terá que esperar que o senhor 52 termine a transação dele primeiro.</p>
<pre class="brush: sql; notranslate">
INSERT INTO Pagamentos VALUES(1)
GO</pre>
<p><img src="/blog/archive-media/5da7d83a696d6bbe40cc.png" alt="Executando..." /></p>
<p>Por enquanto nada crítico, é só um cliente esperando o outro terminar.</p>
<p>Mas o senhor 52 também inventa de querer inserir um registro na tabela de Contas:</p>
<pre class="brush: sql; notranslate">
INSERT INTO Contas VALUES(1)
GO</pre>
<p>Dai acontece o Deadlock, o senhor 52 esperando o senhor 55 terminar a transação dele, e o senhor 55 esperando o senhor 52. Como se trata de uma Deadlock bem simples, o SQL Server vai rapidamente escolher qual dos dois clientes tem a preferência, e por consequência definirá sua vítima, que é o cliente que terá que morrer para que aquele que possui preferência consiga terminar seu processo.</p>
<p>E assim, no meu cenário, senhor 52 foi brutalmente assassinado (a transação sofre um ROLLBACK pelo próprio SQL Server, de forma que todos os rastros da vítima sejam apagados):</p>
<p><img title="RIP" src="/blog/archive-media/859472c96f7f1cd03196.png" alt="RIP" /></p>
<p><span><em>Msg 1205, Level 13, State 47, Line 4<br />
Transaction (Process ID 52) was deadlocked on lock resources with another process and has been chosen as the deadlock victim. Rerun the transaction.<br />
</em></span></p>
<p>E em homenagem a todos os processos que diariamente são vítimas de Deadlock:</p>
<p><img src="/blog/archive-media/35321719ded75c07ce19.jpg" alt="Em homenagem a todos os processos que diariamente são vítimas de Deadlock" /></p>
<p>|| EDIT 2012-03-29<br />
|| Via: <a title="Exemplo de Deadlock no SQL Server" href="http://pessoalex.wordpress.com/2012/03/29/exemplo-de-deadlock-no-sql-server/" target="_blank" rel="noopener noreferrer">http://pessoalex.wordpress.com/2012/03/29/exemplo-de-deadlock-no-sql-server/</a></p>
<p><img loading="lazy" title="Deadlock" alt="Deadlock" src="https://pessoalex.files.wordpress.com/2012/03/deadlock.jpg?w=448&amp;h=315" width="448" height="315" /></p>