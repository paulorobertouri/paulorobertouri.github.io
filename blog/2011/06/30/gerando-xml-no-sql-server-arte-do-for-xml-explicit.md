> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Seguindo com a Arte do FOR XML, nos deparamos com o <a href="http://www.sqlfromhell.com/gerando-xml-no-sql-server-arte-do-for-xml-raw/" title="Gerando XML no SQL Server – Arte do FOR XML RAW" target="_blank" rel="noopener noreferrer">FOR XML RAW</a>, que não se diferencia muito do <a href="http://www.sqlfromhell.com/gerando-xml-no-sql-server-arte-do-for-xml-auto/" title="Gerando XML no SQL Server – Arte do FOR XML AUTO" target="_blank" rel="noopener noreferrer">FOR XML AUTO</a>, mas aproveitamos este artigo para demonstrar outros aspectos interessantes tanto do FOR XML RAW quando do FOR XML AUTO (campos nulos, tipos binários e schemas).</p>
<p>Como primeiro passo, temos uma consulta RAW básica:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  FirstName
	, LastName
FROM
	Person.Contact
FOR XML RAW</pre>
<pre class="brush: xml; title: ; notranslate">&lt;row FirstName="Gustavo" LastName="Achong" /&gt;
&lt;row FirstName="Catherine" LastName="Abel" /&gt;
&lt;row FirstName="Kim" LastName="Abercrombie" /&gt;
&lt;row FirstName="Humberto" LastName="Acevedo" /&gt;
&lt;row FirstName="Pilar" LastName="Ackerman" /&gt;</pre>
<p>Seguida de outra um pouco mais customizada:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  [Name] = FirstName + ', ' + LastName
FROM
	Person.Contact
FOR XML RAW('Contact')
	, ELEMENTS
	, ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Gustavo, Achong&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Catherine, Abel&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Kim, Abercrombie&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Humberto, Acevedo&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Pilar, Ackerman&lt;/Name&gt;
  &lt;/Contact&gt;
&lt;/Person&gt;</pre>
<p>Uma questão importante de se verificar é o comportamento da geração do XML (AUTO e RAW) quando tratamos de campos NULL, assim temos a alternativa de não gerar os nós nulos (comportamento padrão):</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  [Name] = FirstName + ', ' + LastName
	, MiddleName
FROM
	Person.Contact
FOR XML RAW('Contact')
	, ELEMENTS ABSENT
	, ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Gustavo, Achong&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Catherine, Abel&lt;/Name&gt;
    &lt;MiddleName&gt;R.&lt;/MiddleName&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Kim, Abercrombie&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Humberto, Acevedo&lt;/Name&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Pilar, Ackerman&lt;/Name&gt;
  &lt;/Contact&gt;
&lt;/Person&gt;</pre>
<p>Ou utilizar <strong>XSINIL</strong> para que exista uma representação destes nós nulos:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (5)
	  [Name] = FirstName + ', ' + LastName
	, MiddleName
FROM
	Person.Contact
FOR XML RAW('Contact')
	, ELEMENTS XSINIL 
	, ROOT('Person')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Gustavo, Achong&lt;/Name&gt;
    &lt;MiddleName xsi:nil="true" /&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Catherine, Abel&lt;/Name&gt;
    &lt;MiddleName&gt;R.&lt;/MiddleName&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Kim, Abercrombie&lt;/Name&gt;
    &lt;MiddleName xsi:nil="true" /&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Humberto, Acevedo&lt;/Name&gt;
    &lt;MiddleName xsi:nil="true" /&gt;
  &lt;/Contact&gt;
  &lt;Contact&gt;
    &lt;Name&gt;Pilar, Ackerman&lt;/Name&gt;
    &lt;MiddleName xsi:nil="true" /&gt;
  &lt;/Contact&gt;
&lt;/Person&gt;</pre>
<p>Campos binários também podem ser problemáticos, exemplo o seguinte erro:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (1)
	ProductPhotoID
	, ThumbNailPhoto
FROM
	Production.ProductPhoto
FOR XML RAW</pre>
<p><span><em>Msg 6829, Level 16, State 1, Line 1<br />
FOR XML EXPLICIT and RAW modes currently do not support addressing binary data as URLs in column ‘ThumbNailPhoto’. Remove the column, or use the BINARY BASE64 mode, or create the URL directly using the ‘dbobject/TABLE[@PK1=”V1″]/@COLUMN’ syntax.</em></span></p>
<p>Assim, utilizamos das declarações <strong>BINARY BASE64</strong> para tratar este problema:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (1)
	ProductPhotoID
	, ThumbNailPhoto
FROM
	Production.ProductPhoto
FOR XML RAW
	, BINARY BASE64</pre>
<pre class="brush: xml; title: ; notranslate">&lt;row ProductPhotoID="1" ThumbNailPhoto="R0lGODlhUAA..." /&gt;</pre>
<p>Por fim, temos a necessidade de gerar Schemas ou alguma forma de representação dos tipos de dados que estão presentes no XML, onde podemos utilizar do <strong>XMLDATA</strong> para uma representação simples dos dados:</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (1)
	  [Name] = FirstName + ', ' + LastName
	, [Email] = EmailAddress
FROM
	Person.Contact
FOR XML RAW
	, XMLDATA</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Schema name="Schema2" xmlns="urn:schemas-microsoft-com:xml-data" xmlns:dt="urn:schemas-microsoft-com:datatypes"&gt;
  &lt;ElementType name="row" content="empty" model="closed"&gt;
    &lt;AttributeType name="Name" dt:type="string" /&gt;
    &lt;AttributeType name="Email" dt:type="string" /&gt;
    &lt;attribute type="Name" /&gt;
    &lt;attribute type="Email" /&gt;
  &lt;/ElementType&gt;
&lt;/Schema&gt;
&lt;row xmlns="x-schema:#Schema2" Name="Gustavo, Achong" Email="gustavo0@adventure-works.com" /&gt;</pre>
<p>Ou <strong>XMLSCHEMA</strong>, para a declaração mais apropriada com Xml Schema definition language (<strong>XSD</strong>):</p>
<pre class="brush: sql; title: ; notranslate">SELECT TOP (1)
	  [Name] = FirstName + ', ' + LastName
	, [Email] = EmailAddress
FROM
	Person.Contact
FOR XML RAW('Contact')
	, ROOT('Person')
	, XMLSCHEMA('PersonContact')</pre>
<pre class="brush: xml; title: ; notranslate">&lt;Person&gt;
  &lt;xsd:schema targetNamespace="PersonContact" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:sqltypes="http://schemas.microsoft.com/sqlserver/2004/sqltypes" elementFormDefault="qualified"&gt;
    &lt;xsd:import namespace="http://schemas.microsoft.com/sqlserver/2004/sqltypes" schemaLocation="http://schemas.microsoft.com/sqlserver/2004/sqltypes/sqltypes.xsd" /&gt;
    &lt;xsd:element name="Contact"&gt;
      &lt;xsd:complexType&gt;
        &lt;xsd:attribute name="Name" use="required"&gt;
          &lt;xsd:simpleType&gt;
            &lt;xsd:restriction base="sqltypes:nvarchar" sqltypes:localeId="1033" sqltypes:sqlCompareOptions="IgnoreCase IgnoreNonSpace IgnoreKanaType IgnoreWidth" sqltypes:sqlCollationVersion="2"&gt;
              &lt;xsd:maxLength value="102" /&gt;
            &lt;/xsd:restriction&gt;
          &lt;/xsd:simpleType&gt;
        &lt;/xsd:attribute&gt;
        &lt;xsd:attribute name="Email"&gt;
          &lt;xsd:simpleType&gt;
            &lt;xsd:restriction base="sqltypes:nvarchar" sqltypes:localeId="1033" sqltypes:sqlCompareOptions="IgnoreCase IgnoreNonSpace IgnoreKanaType IgnoreWidth" sqltypes:sqlCollationVersion="2"&gt;
              &lt;xsd:maxLength value="50" /&gt;
            &lt;/xsd:restriction&gt;
          &lt;/xsd:simpleType&gt;
        &lt;/xsd:attribute&gt;
      &lt;/xsd:complexType&gt;
    &lt;/xsd:element&gt;
  &lt;/xsd:schema&gt;
  &lt;Contact xmlns="PersonContact" Name="Gustavo, Achong" Email="gustavo0@adventure-works.com" /&gt;
&lt;/Person&gt;</pre>