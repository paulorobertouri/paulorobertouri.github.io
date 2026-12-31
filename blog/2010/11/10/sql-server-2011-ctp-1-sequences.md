> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Se você já trabalhou com Oracle ou PostGreSql, já deve ter ouvido a respeito das Sequences… Bem, para quem não conhece, ela basicamente é um enumerador que inicia de um determinado valor e vai incrementa até chegar a um determinado limite.</p>
<p>Como assim, fizeram outra estrutura para fazer o que o IDENTITY já faz? Não é bem assim, as identities ainda permanecem, mas para situações mais complexas e customizadas, agora existem as sequences no SQL Server.</p>
<p><img src="/blog/archive-media/699e97f34b3466f40ee1.png" alt="" /></p>
<p>Abaixo um exemplo de uma sequence semelhante a um IDENTITY(1, 1):</p>
<p><img src="/blog/archive-media/393cd2627bc6e5d2bf8a.png" alt="" /></p>
<p>Também é possível criá-la por SQL:</p>
<pre class="brush: sql; notranslate">CREATE SEQUENCE [SEQ_Categorias]
START WITH 1
INCREMENT BY 1</pre>
<p>E para recuperar um valor dela, basta utilizar o comando NEXT VALUE FOR:</p>
<pre class="brush: sql; notranslate">DECLARE @Codigo INT
SET @Codigo = NEXT VALUE FOR [SEQ_Categorias]
SELECT @Codigo</pre>
<p>Para reiniciá-la:</p>
<pre class="brush: sql; notranslate">ALTER SEQUENCE [SEQ_Categorias]
RESTART</pre>
<p>Para criar uma coluna que utiliza uma sequence, será necessário definir o NEXT VALUE FOR como valor DEFAULT da coluna:</p>
<pre class="brush: sql; notranslate">CREATE TABLE [Categorias] (
    Codigo int DEFAULT NEXT VALUE FOR [SEQ_Categorias] NOT NULL,
    Descricao varchar(50) NOT NULL
)</pre>
<p>Ou utilizar o processo manual:</p>
<pre class="brush: sql; notranslate">INSERT INTO Categorias (Codigo, Descricao)
SELECT NEXT VALUE FOR [SEQ_Categorias], 'Frutas'</pre>
<p>Uma das principais vantagens que identifiquei, é a utilização de sequences cíclicas (CYCLE), que a torna fixa a um determinado range de valores, exemplo, uma sequence que inicia de 1 incrementa até 10 e recomeça após chegar ao seu limite.</p>
<p><img src="/blog/archive-media/cae8e1da15a4800cc8fb.png" alt="" /></p>
<p>Abaixo um artigo que possui exemplos bons sobre sequences do SQL Server 2011 CTP 1 e onde descobri a façanha do NEXT VALUE FOR:<br />
<a href="http://blogs.lessthandot.com/index.php/DataMgmt/DataDesign/a-first-look-at-sequences-in-sql-server">http://blogs.lessthandot.com/index.php/DataMgmt/DataDesign/a-first-look-at-sequences-in-sql-server</a></p>
<p>Ainda esta semana, mais artigos sobre o SQL Server 2011!</p>