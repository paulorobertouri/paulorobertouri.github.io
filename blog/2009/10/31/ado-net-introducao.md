> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Com o advento Framework.Net, se possibilitou novos recursos de acessos a dados, de forma a facilitar do desenvolvimento até migração entre plataformas de SGDB.</p>
<p>O ADO.Net, principal recurso de acesso a banco de dados na plataforma .Net, se popularizou por sua arquitetura orientada a objeto e o suporte as principais plataforma de SGDB do mercado, como Oracle e SQL Server, além de suporte a OleDb e ODBC, que possibilitam a integração com Excel, DB2, Interbase, PostGree, Firebird e MySQL, sem a necessidade de utilizar qualquer componente de terceiros.</p>
<p>Também existem outros recursos desenvolvidos que estendem ou reimplementam a arquitetura de acessos a SGDB de forma especializada, como no caso da Oracle, do Firebird e do MySQL, que desenvolvem suas próprias extensões do ADO.Net, afim de atender necessidade específicas de suas plataformas. Em relação ao SQL Server, a Framework.Net possui outros recursos exclusivos para prover integração com CLR.</p>
<p>Existem duas formas básicas de trabalhar com o ADO.Net, por meio de classes conectadas e desconectadas.</p>
<p>As classes conectadas permitem o acesso ao SGBD, por meio do .Net Data Provider, que constitui basicamente das seguintes entidades:</p>
<p><strong>Connection:</strong> Responsável pela conexão ao SGDB, esta classe varia SGDB para SGDB (ex. SQLConnection, OracleConnection, OleDbConnection e OdbcConnection), possuindo métodos e propriedades que facilitam criar a conexão com cada um dos SGDB.</p>
<p>Por questões de arquitetura, para exigir que a conexão se feche depois de realizada a operação é recomendado o uso do bloco “Using”, exemplo:</p>
<div><code>// Criando o objeto de conexão ao banco de dados<br />
using (SqlConnection conn = new SqlConnection("string de conexão"))<br />
{<br />
  // Chamando o método responsável pela abertura da conexão.<br />
  conn.Open();<br />
}</code></div>
<p>Recomendável não utilizar nenhum retorno de métodos dentro de blocos “Using”:</p>
<div><code>// Criando o objeto de conexão ao banco de dados<br />
using (SqlConnection conn = new SqlConnection("string de conexão"))<br />
{<br />
  // Chamando o método responsável pela abertura da conexão.<br />
  conn.Open();<br />
<span><strong>  // Nunca faça isso:</strong><br />
<strong>  return true;</strong></span><br />
}</code></div>
<p>String de conexão: É responsável por identificar o endereço do SGDB, formas de autenticação e configurações de acesso.</p>
<p>Em aplicações Web, normalmente esta string é armazenada no arquivo web.config ou aplicações Windows e Windows Mobile no arquivo app.config, por questões de reaproveitamento e para facilitar alterações. Exemplo:</p>
<div><code>&lt;!--web.config--&gt;<br />
&lt;?xml version="1.0"?&gt;<br />
&lt;configuration&gt;<br />
  &lt;connectionStrings&gt;<br />
    &lt;add name="nome" connectionString="Data Source=in;Initial Catalog=db;User=us;Password=sn;"/&gt;<br />
  &lt;/connectionStrings&gt;<br />
&lt;/configuration&gt;</code></div>
<p>Método responsável por retornar a string de conexão do web.config, as vezes se faz necessário adicionar a referência a System.Configuration ao projeto.</p>
<div><code>ConfigurationManager.ConnectionStrings["nome"].ToString();</code></div>
<div><code>// Criando o objeto de conexão ao banco de dados<br />
string connectionString = ConfigurationManager.ConnectionStrings["nome"].ToString()<br />
using (SqlConnection conn = new SqlConnection(connectionString))<br />
{<br />
  // Chamando o método responsável pela abertura da conexão.<br />
  conn.Open();<br />
}</code></div>
<p>Também existem formas de gerar a connection string em tempo de execução.<br />
(at. <a href="http://msdn.microsoft.com/en-us/library/ms254947(VS.80).aspx">http://msdn.microsoft.com/en-us/library/ms254947(VS.80).aspx</a> )</p>
<p>Alguns exemplos de string de conexão para SQL Server e outros bancos de dados:<br />
<a href="https://sqlfromhell.wordpress.com/2009/08/04/connection-strings/">https://sqlfromhell.wordpress.com/2009/08/04/connection-strings/</a><br />
<a href="http://msdn.microsoft.com/en-us/library/ms254500.aspx">http://msdn.microsoft.com/en-us/library/ms254500.aspx</a></p>
<p><strong>Command:</strong> Depois de estabelecida a conexão com o SGDB, esta classe é o responsável por executar comandos e consultas no banco de dados. Seus objetos podem ser instanciado da forma tradicional por meio de um construtor ou chamando o método CreateCommand de objetos de conexão.Exemplo:</p>
<div><code>using (SqlConnection conn= new SqlConnection(""))<br />
{<br />
  using (SqlCommand cmd = new SqlCommand())<br />
  {<br />
    cmd.Connection = conn;<br />
  }<br />
}</code></div>
<p>Ou</p>
<div><code>using (SqlConnection conn= new SqlConnection(""))<br />
{<br />
  using (SqlCommand cmd = conn.CreateCommand())<br />
  {<br />
  }<br />
}</code></div>
<p>Estes comandos podem ser comandos em SQL, nomes de StoredProcedures ou nomes de tabelas, para define qual o tipo comando é possível definir por meio do enumerador CommandType. Ex.:</p>
<div><code>// Para comandos SQL<br />
cmd.CommandType = CommandType.Text;<br />
cmd.CommandText = "SELECT * FROM tabela";</code></div>
<div><code>// Para stored procedure<br />
cmd.CommandType = CommandType.StoredProcedure;<br />
cmd.CommandText = "SpTabelaSel";</code></div>
<div><code>// Para tabela<br />
cmd.CommandType = CommandType.TableDirect;<br />
cmd.CommandText = "tabela";</code></div>
<p><strong>Parâmetros:</strong> É a forma ideal de passar valores para comandos SQL e Stored Procedures. São eficazes para combater possíveis ataques de “SQL-Injection”. Exemplos:</p>
<div><span><code>//Forma de <strong>errada</strong> de passar valores para os comandos<br />
cmd.CommandText = "INSERT INTO tabela (valor1) VALUES " + valor + ")";</code></span></div>
<div><code>//Utilizando parâmetros para inserir dados<br />
cmd.CommandText = "INSERT INTO tabela (valor1) VALUES (@nome_parametro)";<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro", valor);</code></div>
<div><code>//Utilizando parâmetros para excluir<br />
cmd.CommandText = "DELETE FROM tabela WHERE valor1 = @nome_parametro";<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro", valor);</code></div>
<div><code>//Utilizando parâmetros para alterar<br />
cmd.CommandText = "UPDATE tabela SET valor1 = @nome_parametro1 WHERE valor2 = @nome_parametro2";<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro1", valor1);<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro2", valor2);</code></div>
<div><code>//Utilizando parâmetros para consultas<br />
cmd.CommandText = "SELECT * FROM tabela WHERE valor1 = @nome_parametro";<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro", valor);</code></div>
<div><code>//Utilizando parâmetros para StoreProcedures<br />
cmd.CommandText = " SpTabelaSel";<br />
cmd.Parameters.Add(new SqlParameter("@nome_parametro", valor);</code></div>
<p>A forma ideal de criar parâmetros é definir o tipo, tamanho e valor de forma separada.</p>
<div><code>//Forma ideal de criar um parâmetro<br />
SqlParameter parameter = new SqlParameter();<br />
parameter.ParameterName = "@nome_parametro";<br />
parameter.SqlDbType = SqlDbType.VarChar;<br />
parameter.Size = 90;<br />
parameter.Value = valor;</code></div>
<p>ou</p>
<div><code>SqlParameter parameter = new SqlParameter("@nome_parametro", SqlDbType.VarChar, 90);<br />
parameter.Value = valor;</code></div>
<p><strong><em>Métodos de execução:</em></strong> Para comandos que não são esperados retornos é recomendado o uso do método ExecuteNonQuery, cujo o retorno é um inteiro especificando o número de linhas afetadas. Exemplo:</p>
<div><code>cmd.CommandText = "INSERT INTO tabela (coluna) VALUES ('valor')";<br />
cmd.ExecuteNonQuery();</code></div>
<p>Para comandos que se espera uma única célula, exemplo a execução das funções SQL, COUNT, SUM, MAX, MIN ou qualquer outra consulta que ternar somente um valor, é recomendado o uso do método ExecuteScalar. Exemplo:</p>
<div><code>cmd.CommandText = "SELECT COUNT(*) FROM tabela";<br />
int count = (int)cmd.ExecuteScalar();</code></div>