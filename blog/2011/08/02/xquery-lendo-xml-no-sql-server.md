> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma das vantagens de se trabalhar com tipo XML no XML Server é a facilidade de recuperar partículas de dados no formato XML, por meio de consultas, denominadas XQuery.</p>
<p>Tendo uma variável XML, vamos caminhar para as primeiras consultas com XQuery:</p>
<pre class="brush: sql">DECLARE @XML XML
SET @XML = '
&lt;note&gt;
	&lt;id&gt;1&lt;/id&gt;
	&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;
	&lt;from mail="ana@email.com"&gt;ana&lt;/from&gt;
	&lt;heading&gt;Reminder&lt;/heading&gt;
	&lt;body&gt;Happy Birthday&lt;/body&gt;
	&lt;date&gt;2011-01-01&lt;/date&gt;
&lt;/note&gt;
&lt;note&gt;
	&lt;id&gt;2&lt;/id&gt;
	&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;
	&lt;from mail="maria@email.com"&gt;maria&lt;/from&gt;
	&lt;heading&gt;RE: Reminder&lt;/heading&gt;
	&lt;body&gt;Thanks&lt;/body&gt;
	&lt;date&gt;2011-01-01&lt;/date&gt;
&lt;/note&gt;
&lt;note&gt;
	&lt;id&gt;3&lt;/id&gt;
	&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;
	&lt;from mail="ana@email.com"&gt;ana&lt;/from&gt;
	&lt;heading&gt;RE: RE: Reminder&lt;/heading&gt;
	&lt;body&gt;Party?&lt;/body&gt;
	&lt;date&gt;2011-01-02&lt;/date&gt;
&lt;/note&gt;
'
</pre>
<p> </p>
<h4>Método “query()”</h4>
<p>Para recuperar certas partículas de um XML, mantendo ainda este formato, se torna facilmente praticável com o método query. Para uma simples demonstração (não exibindo ainda todo potencial deste método), vamos recuperar informações de um determinado caminho (XPath):</p>
<pre class="brush: sql">--1. Recuperando XML de um caminho simples
SELECT @XML.query('note/to')

--Resultado:
--&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;

--

--2. Recuperando XML de um caminho específico
-- , no caso, o primeiro caso da tag "note"
SELECT @XML.query('note[1]/to')

--Resultado:
--&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;

--

--3. Recuperando XML de um caminho específico
-- , onde from possui o texto "maria"
SELECT @XML.query('note[from=''maria'']/to')

--Resultado:
--&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;

--

--4. O mesmo caso anterior, especificando o termo "text()"
SELECT @XML.query('note[from/text()=''maria'']/to')

--Resultado:
--&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;

--

--5. O mesmo caso anterior, filtrando por um atributo
SELECT @XML.query('note[from/@mail=''maria@email.com'']/to')

--Resultado:
--&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;
</pre>
<p> </p>
<h4>Método “value()”</h4>
<p>O método value permite recuperar valores de caminhos bem específicos de um XML:</p>
<pre class="brush: sql">--1. Recuperando o valor de um "id", do tipo INT
SELECT @XML.value('(note/id)[1]', 'int')

--Resultado:
--1

--

--2. Recuperando o valor de um atributo mail, do tipo "varchar"
SELECT @XML.value('(note/to)[1]/@mail', 'varchar(45)')

--Resultado:
--maria@email.com

--

--3. Recuperando o valor de um atributo mail, do tipo "varchar"
SELECT @XML.value('(note[from/@mail=''maria@email.com'']/to)[1]/@mail', 'varchar(45)')

--Resultado:
--ana@email.com

--

--4. Recuperando datas de uma caminho específico
SELECT @XML.value('(note/date)[1]', 'date')
UNION ALL
SELECT @XML.value('(note/date)[3]', 'date')
UNION ALL
SELECT @XML.value('(note/date)[5]', 'date')

--Resultado:
--2011-01-01
--2011-01-02
--NULL
</pre>
<p> </p>
<h4>Método “exist()”</h4>
<p>O método exist verifica se o caminho informado existe:</p>
<pre class="brush: sql">--1. Verificando a existência de um caminho específico
SELECT @XML.exist('note/date')

--Resultado
--1 (Existe)

--

--2. Verificando a existência de um caminho específico
SELECT @XML.exist('(note/date)[3]')

--Resultado
--1 (Existe)

--

--3. Verificando a existência de um caminho específico
SELECT @XML.exist('(note/date)[5]')

--Resultado
--0 (Não existe)
</pre>
<p> </p>
<h4>Método “nodes()”</h4>
<p>O método nodes permite executar consultas sobre um XML com apoio dos métodos anteriores:</p>
<pre class="brush: sql">--1. Consulta simples
SELECT C.query('.')
FROM @XML.nodes('note/to') AS T(C)

--Resultado
--&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;
--&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;
--&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;

--

--2. Consulta com mais critérios
SELECT
 C.value('id[1]', 'int'),
 C.value('date[1]', 'date'),
 C.value('from[1]/@mail', 'varchar(25)'),
 C.query('to')

FROM @XML.nodes('note') AS T(C)

WHERE C.exist('to') = 1

--Resultado
--1	2011-01-01	ana@email.com	&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;
--2	2011-01-01	maria@email.com	&lt;to mail="ana@email.com"&gt;ana&lt;/to&gt;
--3	2011-01-02	ana@email.com	&lt;to mail="maria@email.com"&gt;maria&lt;/to&gt;
</pre>
<p>…</p>
<pre class="brush: sql; title: ; notranslate">--FIM</pre>