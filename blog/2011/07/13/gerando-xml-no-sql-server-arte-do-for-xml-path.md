> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Partimos para o FOR XML PATH, que torna a Arte do FOR XML extremamente flexível, permitindo que o FOR XML PATH seja adequado para suprir qualquer necessidade de geração de XML por meio de T-SQL.</p>
<p>Vamos para o primeiro exemplo desta facilidade, onde criaremos um XML simples a partir de uma consulta, na qual as colunas relacionadas serão os nós filhos:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (3)
	  FirstName
	, LastName
FROM
	Person.Contact
FOR XML PATH('Contacts'), ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;Contacts&gt;
    &lt;FirstName&gt;Gustavo&lt;/FirstName&gt;
    &lt;LastName&gt;Achong&lt;/LastName&gt;
  &lt;/Contacts&gt;
  &lt;Contacts&gt;
    &lt;FirstName&gt;Catherine&lt;/FirstName&gt;
    &lt;LastName&gt;Abel&lt;/LastName&gt;
  &lt;/Contacts&gt;
  &lt;Contacts&gt;
    &lt;FirstName&gt;Kim&lt;/FirstName&gt;
    &lt;LastName&gt;Abercrombie&lt;/LastName&gt;
  &lt;/Contacts&gt;
&lt;/Person&gt;</pre>
<p>E com uma pequena variação (@), temos ao invés de nós filhos, atributos:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (3)
	  FirstName AS [@FirstName]
	, LastName AS [@LastName]
FROM
	Person.Contact
FOR XML PATH('Contacts'), ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;Contacts FirstName="Gustavo" LastName="Achong" /&gt;
  &lt;Contacts FirstName="Catherine" LastName="Abel" /&gt;
  &lt;Contacts FirstName="Kim" LastName="Abercrombie" /&gt;
&lt;/Person&gt;</pre>
<p>Para quem já percebeu com os exemplos anteriores, com o FOR XML PATH temos uma interpretação simplificada do XPATH na geração dos nós e atributos, assim podemos criar facilmente caminhos com atributos, elementos e até comentários de forma totalmente livre:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (3)
	  LastName AS [Name/@LastName] -- Atributo
	, FirstName AS [Name/text()] -- Texto
	, EmailAddress AS [Contact/Email/text()] -- Texto
	, Phone AS [Contact/Phone] -- Texto, sem 'text()'
	, ModifiedDate AS [comment()] -- Comentário
FROM
	Person.Contact
FOR XML PATH('Contacts'), ROOT('Person')
</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;Contacts&gt;
    &lt;Name LastName="Achong"&gt;Gustavo&lt;/Name&gt;
    &lt;Contact&gt;
      &lt;Email&gt;gustavo0@adventure-works.com&lt;/Email&gt;
      &lt;Phone&gt;398-555-0132&lt;/Phone&gt;
    &lt;/Contact&gt;
    &lt;!--2005-05-16T16:33:33.060--&gt;
  &lt;/Contacts&gt;
  &lt;Contacts&gt;
    &lt;Name LastName="Abel"&gt;Catherine&lt;/Name&gt;
    &lt;Contact&gt;
      &lt;Email&gt;catherine0@adventure-works.com&lt;/Email&gt;
      &lt;Phone&gt;747-555-0171&lt;/Phone&gt;
    &lt;/Contact&gt;
    &lt;!--2005-05-16T16:33:33.077--&gt;
  &lt;/Contacts&gt;
  &lt;Contacts&gt;
    &lt;Name LastName="Abercrombie"&gt;Kim&lt;/Name&gt;
    &lt;Contact&gt;
      &lt;Email&gt;kim2@adventure-works.com&lt;/Email&gt;
      &lt;Phone&gt;334-555-0137&lt;/Phone&gt;
    &lt;/Contact&gt;
    &lt;!--2005-05-16T16:33:33.077--&gt;
  &lt;/Contacts&gt;
&lt;/Person&gt;</pre>
<p>Dai iniciam os desafios para gerar uma HTML TABLE com várias colunas no FOR XML PATH, sendo as próximas consultas não obtendo o resultado esperado:</p>
<p><strong>Erro 1:</strong> Representação de duas colunas no mesmo path gera texto concatenado:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (3)
	  FirstName AS [TD]
	  ,LastName AS [TD]
FROM
	Person.Contact
FOR XML PATH('TR'), ROOT('TABLE')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;TABLE&gt;
  &lt;TR&gt;
    &lt;TD&gt;GustavoAchong&lt;/TD&gt;
  &lt;/TR&gt;
  &lt;TR&gt;
    &lt;TD&gt;CatherineAbel&lt;/TD&gt;
  &lt;/TR&gt;
  &lt;TR&gt;
    &lt;TD&gt;KimAbercrombie&lt;/TD&gt;
  &lt;/TR&gt;
&lt;/TABLE&gt;</pre>
<p><strong>Erro 2:</strong> Texto com nós XML é transformado (encode):</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (3)
	  '&lt;TD&gt;' + FirstName + '&lt;/TD&gt;',
	  '&lt;TD&gt;' + LastName + '&lt;/TD&gt;'
FROM
	Person.Contact
FOR XML PATH('TR'), ROOT('TABLE')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;TABLE&gt;
  &lt;TR&gt;&amp;lt;TD&amp;gt;Gustavo&amp;lt;/TD&amp;gt;&amp;lt;TD&amp;gt;Achong&amp;lt;/TD&amp;gt;&lt;/TR&gt;
  &lt;TR&gt;&amp;lt;TD&amp;gt;Catherine&amp;lt;/TD&amp;gt;&amp;lt;TD&amp;gt;Abel&amp;lt;/TD&amp;gt;&lt;/TR&gt;
  &lt;TR&gt;&amp;lt;TD&amp;gt;Kim&amp;lt;/TD&amp;gt;&amp;lt;TD&amp;gt;Abercrombie&amp;lt;/TD&amp;gt;&lt;/TR&gt;
&lt;/TABLE&gt;</pre>
<p><strong>Solução:</strong> Para solução deste problema, temos as seguintes alternativas:</p>
<pre class="brush: sql; title: ; notranslate">-- Gerando um path vazio, exigindo do SQL Server a criação de dois nós separados
SELECT TOP (3)
	  FirstName AS [TD]
	, NULL AS [text()]
	, LastName AS [TD]
FROM
	Person.Contact
FOR XML PATH('TR'), ROOT('TABLE')

-- Gerando o XML por conversão de dados
SELECT TOP (3)
	  CAST('&lt;TD&gt;' + FirstName + '&lt;/TD&gt;&lt;TD&gt;' + LastName + '&lt;/TD&gt;' AS XML)
FROM
	Person.Contact
FOR XML PATH('TR'), ROOT('TABLE')

-- Gerando o XML por subconsulta
SELECT TOP (3)
	  (SELECT FirstName AS [text()] FOR XML PATH('TD'), TYPE)
	, (SELECT LastName AS [text()] FOR XML PATH('TD'), TYPE)
FROM
	Person.Contact
FOR XML PATH('TR'), ROOT('TABLE')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;TABLE&gt;
  &lt;TR&gt;
    &lt;TD&gt;Gustavo&lt;/TD&gt;
    &lt;TD&gt;Achong&lt;/TD&gt;
  &lt;/TR&gt;
  &lt;TR&gt;
    &lt;TD&gt;Catherine&lt;/TD&gt;
    &lt;TD&gt;Abel&lt;/TD&gt;
  &lt;/TR&gt;
  &lt;TR&gt;
    &lt;TD&gt;Kim&lt;/TD&gt;
    &lt;TD&gt;Abercrombie&lt;/TD&gt;
  &lt;/TR&gt;
&lt;/TABLE&gt;</pre>