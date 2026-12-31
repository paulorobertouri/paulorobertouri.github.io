> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Neste artigo trabalharei dois outros objetos muito importantes no ADO.Net, o DataReader e o Transaction, responsáveis pela leitura de dados no banco e pela <a href="http://pt.wikipedia.org/wiki/ACID" target="_blank" rel="noopener noreferrer">ACID</a> (Atomicidade, Consistência, Isolamento, Durabilidade) na manipulação de dados repectivamente.</p>
<p>Quando se espera o resultado de uma consulta SQL com mais de uma célula, pode ser utilizado objetos DataReader como forma de executar uma consulta no banco de dados retornando gradualmente o resultado, mantendo a conexão com o banco de dados até que a conexão seja encerrada.</p>
<p><strong>DataReader:</strong> Recomendado em situações onde há a necessidade de ler o resultado de uma consulta. Abaixo dois exemplos típicos de como realizar consultas com o DataReader:</p>
<div><code>//Consulta de várias linhas.<br />
Dictionary&lt;int, string&gt; dic = new Dictionary&lt;int, string&gt;();<br />
string queryString = "SELECT id, nome FROM pessoa";<br />
using (SqlConnection connection = new SqlConnection(connectionString))<br />
{<br />
  connection.Open();<br />
  SqlCommand command = new SqlCommand(queryString, connection);<br />
  using (SqlDataReader reader = command.ExecuteReader())<br />
  {<br />
<strong>    while</strong> (reader.Read())<br />
    {<br />
      dic.Add((int)reader[0], (string)reader[1]);<br />
    }<br />
  }<br />
}<br />
return dic;</code></div>
<div><code>//Consulta de uma única linha<br />
string result = string.Empty;<br />
string queryString = "SELECT id, nome FROM pessoa";<br />
using (SqlConnection connection = new SqlConnection(connectionString))<br />
{<br />
  connection.Open();<br />
  SqlCommand command = new SqlCommand(queryString, connection);<br />
  using (SqlDataReader reader = command.ExecuteReader())<br />
  {<br />
<strong>    if</strong> (reader.Read())<br />
    {<br />
      result = String.Format("{0} - {1}", reader[0], reader[1]));<br />
    }<br />
  }<br />
}<br />
return result;</code></div>
<p>Visto a dependência da conexão com o banco de dados, o DataReader pode ser adaptado para fechar a conexão automaticamente ao finalizar a leitura, utilizando “CommandBehavior.CloseConnection”.</p>
<div><code>//Consulta de uma única linha<br />
string queryString = "SELECT id, nome FROM pessoa";<br />
SqlConnection connection = new SqlConnection(connectionString);<br />
connection.Open();<br />
SqlCommand command = new SqlCommand(queryString, connection);<br />
return command.ExecuteReader(<strong>CommandBehavior.CloseConnection</strong>);</code></div>
<p>O DataReader pode retornar mais de uma consulta, que pode ser acessada facilmente com o método NextResult:</p>
<div><code>//Consulta de várias linhas<br />
Dictionary&lt;int, string&gt; dic = new Dictionary&lt;int, string&gt;();<br />
string queryString = "SELECT id, nome FROM pessoa1;\n"<br />
  + "SELECT id, nome FROM pessoa2;";<br />
using (SqlConnection connection = new SqlConnection(connectionString))<br />
{<br />
  connection.Open();<br />
  SqlCommand command = new SqlCommand(queryString, connection);<br />
  using (SqlDataReader reader = command.ExecuteReader())<br />
  {<br />
    while (reader.Read())<br />
    {<br />
      dic.Add((int)reader[0], (string)reader[1]);}<br />
<strong>      reader.NextResult();</strong><br />
      while (reader.Read())<br />
      {<br />
        dic.Add((int)reader[0], (string)reader[1]);<br />
      }<br />
    }<br />
  }<br />
}<br />
return dic;</code></div>
<p>ou</p>
<div><code>//Consulta de várias linhas<br />
Dictionary&lt;int, string&gt; dic = new Dictionary&lt;int, string&gt;();<br />
string queryString = "SELECT id, nome FROM pessoa1;\n"<br />
  + "SELECT id, nome FROM pessoa2;";<br />
using (SqlConnection connection = new SqlConnection(connectionString))<br />
{<br />
  connection.Open();<br />
  SqlCommand command = new SqlCommand(queryString, connection);<br />
  using (SqlDataReader reader = command.ExecuteReader())<br />
  {<br />
    do<br />
    {<br />
      while (reader.Read())<br />
      {<br />
        dic.Add((int)reader[0], (string)reader[1]);<br />
      }<br />
    } while(reader.NextResult());<br />
  }<br />
}<br />
return dic;</code></div>
<p><strong>Transaction:</strong> Para situações onde é necessário inserir ou alterar muitos registros no banco de dados de uma só vez e desfazer estas inserções ou alterações caso ocorra algum erro, é recomendado o uso de transação (Transaction).</p>
<p>Conforme o exemplo abaixo, é aberta uma conexão e criada uma transação pelo método “BeginTransaction”. Dentro da transação são executados dois métodos de inserção, caso algum deles dê erro será executado o método “RollBack” que desfará as inserções no banco de dados. Caso não haja erro, será necessário executar o método “Commit” para que as inserções tenham efeito.</p>
<div><code>using (SqlConnection connection = new SqlConnection(connectionString))<br />
{<br />
  connection.Open();<br />
  using (<strong>SqlTransaction transaction = connection.BeginTransaction())<br />
</strong>  {<br />
    SqlCommand command = connection.CreateCommand();<br />
    command.Connection = connection;<br />
<strong>    command.Transaction = transaction;<br />
</strong>    try<br />
    {<br />
<em>      command.CommandText = "INSERT INTO tabela VALUES ('valor')";<br />
</em><em>      command.ExecuteNonQuery();</em><br />
<em>      command.CommandText = "INSERT INTO tabela VALUES ('valor')"; </em><br />
<em>      command.ExecuteNonQuery();</em><br />
<strong>      transaction.Commit();</strong><br />
    }<br />
    catch<br />
    {<br />
<strong>      transaction.Rollback();</strong><br />
    }<br />
  }<br />
}</code></div>
<p>Transações não possuem “segredo”, são simples de serem utilizadas, mas em compensação, a execução dos comandos SQL podem demorar um pouco mais, afim de garantir atomicidade, consistência, isolamento, durabilidade do que esta sendo executado. Mas não se preocupe com situações simples, como a execução de um único comando de delete, insert ou update, pois o SQL Server possui transações implícitas nestes comandos, para evitar situações como alterar, deletar ou inserir “pela metade”.</p>