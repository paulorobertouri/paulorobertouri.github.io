> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Como é inevitável se falar de <a href="http://www.sqlfromhell.com/introducao-ao-service-broker-parte-1-monologo/" title="Introdução ao Service Broker – Parte 1 – Monólogo" target="_blank" rel="noopener noreferrer">Service Broker</a> sem falar em XML, vou abordar nos próximos artigos a arte de gerar XML por T-SQL, que é útil para formatar dados diretamente pelo banco de dados, principalmente no caso de criar mensagens para o Service Broker ou XML para as aplicações.</p>
<p>Abordarei inicialmente as quatro formas básicas de geração de XML por meio da clausula FOR XML, e de acordo com a evolução dos artigos, partiremos para as técnicas de leitura e otimização.</p>
<p>Neste primeiro passo conheceremos o FOR XML AUTO, que é a forma mais simples para gerar XML por meio de consultas, exemplo:</p>
<pre class="brush: sql; title: ; notranslate">
SELECT TOP (5)
	  FirstName
	, LastName
FROM
	Person.Contact
FOR XML AUTO</pre>
<pre class="brush: xml; title: ; notranslate">
&lt;Person.Contact FirstName="Gustavo" LastName="Achong" /&gt;
&lt;Person.Contact FirstName="Catherine" LastName="Abel" /&gt;
&lt;Person.Contact FirstName="Kim" LastName="Abercrombie" /&gt;
&lt;Person.Contact FirstName="Humberto" LastName="Acevedo" /&gt;
&lt;Person.Contact FirstName="Pilar" LastName="Ackerman" /&gt;
</pre>
<p>Com a consulta seguinte, criaremos um nó raiz para nosso XML:</p>
<pre class="brush: sql; title: ; notranslate">
SELECT TOP (5)
	  FirstName
	, LastName
FROM
	Person.Contact
FOR XML AUTO
	, ROOT('Person') -- nó raiz</pre>
<pre class="brush: xml; title: ; notranslate">
&lt;Person&gt; -- nó raiz
  &lt;Person.Contact FirstName="Gustavo" LastName="Achong" /&gt;
  &lt;Person.Contact FirstName="Catherine" LastName="Abel" /&gt;
  &lt;Person.Contact FirstName="Kim" LastName="Abercrombie" /&gt;
  &lt;Person.Contact FirstName="Humberto" LastName="Acevedo" /&gt;
  &lt;Person.Contact FirstName="Pilar" LastName="Ackerman" /&gt;
&lt;/Person&gt;
</pre>
<p>Separando as colunas em nós:</p>
<pre class="brush: sql; title: ; notranslate">
SELECT TOP (3)
	  FirstName
	, LastName
	, EmailAddress
FROM
	Person.Contact
FOR XML AUTO
	, ELEMENTS -- Separando em nós
	, ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">
&lt;Person&gt;
  &lt;Person.Contact&gt;
    &lt;FirstName&gt;Gustavo&lt;/FirstName&gt;
    &lt;LastName&gt;Achong&lt;/LastName&gt;
    &lt;EmailAddress&gt;gustavo0@adventure-works.com&lt;/EmailAddress&gt;
  &lt;/Person.Contact&gt;
  &lt;Person.Contact&gt;
    &lt;FirstName&gt;Catherine&lt;/FirstName&gt;
    &lt;LastName&gt;Abel&lt;/LastName&gt;
    &lt;EmailAddress&gt;catherine0@adventure-works.com&lt;/EmailAddress&gt;
  &lt;/Person.Contact&gt;
  &lt;Person.Contact&gt;
    &lt;FirstName&gt;Kim&lt;/FirstName&gt;
    &lt;LastName&gt;Abercrombie&lt;/LastName&gt;
    &lt;EmailAddress&gt;kim2@adventure-works.com&lt;/EmailAddress&gt;
  &lt;/Person.Contact&gt;
&lt;/Person&gt;
</pre>
<p>E como utilizar alias/apelidos para definir os nomes dos nós:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  [Name] = FirstName + ', ' + LastName -- Alias na coluna
	, [Email] = EmailAddress
FROM
	Person.Contact AS [Contact] -- Alias na tabela
FOR XML AUTO
	, ELEMENTS
	, ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">
&lt;Person&gt;
  &lt;Contact&gt; -- Alias da tabela
    &lt;Name&gt;Gustavo, Achong&lt;/Name&gt; -- Alias da coluna
    &lt;Email&gt;gustavo0@adventure-works.com&lt;/Email&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Catherine, Abel&lt;/Name&gt;
    &lt;Email&gt;catherine0@adventure-works.com&lt;/Email&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Kim, Abercrombie&lt;/Name&gt;
    &lt;Email&gt;kim2@adventure-works.com&lt;/Email&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Humberto, Acevedo&lt;/Name&gt;
    &lt;Email&gt;humberto0@adventure-works.com&lt;/Email&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Pilar, Ackerman&lt;/Name&gt;
    &lt;Email&gt;pilar1@adventure-works.com&lt;/Email&gt;
  &lt;/Contact&gt;
&lt;/Person&gt;
</pre>
<p>Para ficar mais complexo o cenário, a utilização de JOINs, que segundo a ordem dos elementos que forem informados no SELECT, alteraremos a ordem da “hierarquia” dos nós:</p>
<p>Exemplo 1: PC como pai, PSC como filho:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  PC.Name, -- Pai
	  PSC.Name -- Filho
FROM
	Production.ProductCategory AS PC
	INNER JOIN Production.ProductSubcategory AS PSC
	ON PC.ProductCategoryID = PSC.ProductCategoryID
FOR XML AUTO
	, ROOT('P1')</pre>
<pre class="brush: xml; title: ; notranslate">
&lt;P1&gt;
  &lt;PC Name="Accessories"&gt; -- Pai
    &lt;PSC Name="Bike Racks" /&gt; -- Filho
    &lt;PSC Name="Bike Stands" /&gt;
    &lt;PSC Name="Bottles and Cages" /&gt;
    &lt;PSC Name="Cleaners" /&gt;
    &lt;PSC Name="Fenders" /&gt;
  &lt;/PC&gt;
&lt;/P1&gt;
</pre>
<p>Exemplo 2: PSC como pai, PC como filho:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  PSC.Name, -- Pai
	  PC.Name -- Filho
FROM
	Production.ProductCategory AS PC
	INNER JOIN Production.ProductSubcategory AS PSC
	ON PC.ProductCategoryID = PSC.ProductCategoryID
FOR XML AUTO
	, ROOT('P1')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;P1&gt;
  &lt;PSC Name="Bike Racks"&gt; -- Pai
    &lt;PC Name="Accessories" /&gt; -- Filho
  &lt;/PSC&gt;
  &lt;PSC Name="Bike Stands"&gt;
    &lt;PC Name="Accessories" /&gt;
  &lt;/PSC&gt;
  &lt;PSC Name="Bottles and Cages"&gt;
    &lt;PC Name="Accessories" /&gt;
  &lt;/PSC&gt;
  &lt;PSC Name="Cleaners"&gt;
    &lt;PC Name="Accessories" /&gt;
  &lt;/PSC&gt;
  &lt;PSC Name="Fenders"&gt;
    &lt;PC Name="Accessories" /&gt;
  &lt;/PSC&gt;
&lt;/P1&gt;
</pre>
<p>Obs.: Veja que a ordem do JOIN não afeta em nada, pois somente foi alterada a ordem do SELECT do primeiro exemplo para o segundo.</p>
<p>Exemplo 3: Vários níveis:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (2)
	  PSC.Name, -- Pai
	  PC.Name, -- Filho
	  PSC2.Name -- Neto
FROM
	Production.ProductCategory AS PC
	INNER JOIN Production.ProductSubcategory AS PSC
	ON PC.ProductCategoryID = PSC.ProductCategoryID
	INNER JOIN Production.ProductSubcategory AS PSC2
	ON PSC2.ProductSubcategoryID = PSC.ProductSubcategoryID
FOR XML AUTO
	, ROOT('P1')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;P1&gt;
  &lt;PSC Name="Bike Racks"&gt; -- Pai
    &lt;PC Name="Accessories"&gt; -- Filho
      &lt;PSC2 Name="Bike Racks" /&gt; -- Neto
    &lt;/PC&gt;
  &lt;/PSC&gt;
  &lt;PSC Name="Bike Stands"&gt;
    &lt;PC Name="Accessories"&gt;
      &lt;PSC2 Name="Bike Stands" /&gt;
    &lt;/PC&gt;
  &lt;/PSC&gt;
&lt;/P1&gt;
</pre>