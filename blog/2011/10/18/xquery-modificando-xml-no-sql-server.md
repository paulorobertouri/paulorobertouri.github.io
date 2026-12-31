> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas, estou de volta esta semana com mais um artigo sobre a utilização do XQuery no SQL Server, sendo este já o terceiro artigo desta série, mostrando como <a title="Iniciando com XQuery – Lendo XML no SQL Server" href="http://www.sqlfromhell.com/xquery-lendo-xml-no-sql-server/">é possível fazer leituras de XML com SQL</a>, <a title="Iniciando com XQuery – Gerando XML no SQL Server" href="http://www.sqlfromhell.com/xquery-gerando-xml-no-sql-server/">gerar XML com XQuery</a> e agora, modificando XML com XQuery.</p>
<p>Para executar modificações em XML com XQuery, precisaremos de dois elementos básicos, sendo o primeiro o método modify() da variável/coluna do tipo XML, e o segundo elemento, no caso de variáveis será o SET, conforme a sintaxe:</p>
<pre class="brush: sql">SET @VariavelXml.modify('... XQuery ...')
</pre>
<p>E no caso de colunas será o SET do UPDATE:</p>
<pre class="brush: sql">UPDATE Tabela
SET ColunaXml.modify('... XQuery ...')
</pre>
<p>Para o nosso primeiro exemplo de XQuery para o método modify, partimos para a alteração do valor de um determinado atributo:</p>
<pre class="brush: sql">DECLARE @X XML
SET @X = '
	
		
			Nike
			Puma
			Freeway
		
	'

-- Modificando Id 1 por 4
SET @X.modify('replace value of (//Produto)[1]/@Id with ("4")')

--Resultado:
--
--	
--		Nike
--		Puma
--		Freeway
--	
--
</pre>
<p>E como alterar o texto de determinado elemento ou nó do XML:</p>
<pre class="brush: sql">-- Modificando Nike por Adidas
SET @X.modify('replace value of (//Produto/text())[1] with ("Adidas")')

--Resultado:
--
--	
--		Adidas
--		Puma
--		Freeway
--	
--
</pre>
<p>Utilizando os conceitos de <a title="Iniciando com XQuery – Gerando XML no SQL Server" href="http://sqlfromhell.wordpress.com/2011/08/08/gerando-xml-no-sql-server-iniciando-com-xquery/" target="_blank" rel="noopener noreferrer">geração de XML por XQuery</a>, vamos criar um novo elemento em nosso XML depois de um determinado nó:</p>
<pre class="brush: sql">-- Adicionando All Star depois de Freeway
SET @X.modify('insert All Star after (//Produto)[3]')

--Resultado:
--
--	
--		Adidas
--		Puma
--		Freeway
--		All Star
--	
--
</pre>
<p>E de forma simples, removemos um elemento ou nó:</p>
<pre class="brush: sql">-- Deletando Puma
SET @X.modify('delete (//Produto)[2]') 

--Resultado:
--
--	
--		Adidas
--		Freeway
--		All Star
--	
--
</pre>
<p>Criamos um novo elemento ou nó em nosso XML antes de um determinado nó:</p>
<pre class="brush: sql">-- Adicionando Nike antes de Adidas
SET @X.modify('insert Nike before (//Produto)[1]')

--Resultado:
--
--	
--		Nike
--		Adidas
--		Freeway
--		All Star
--	
--
</pre>
<p>Criamos como primeiro elemento de um nó:</p>
<pre class="brush: sql">-- Adicionando Reebok na primeira posição
SET @X.modify('insert Reebok as first into (//Armario)[1]')

--Resultado:
--
--	
--		Reebok
--		Nike
--		Adidas
--		Freeway
--		All Star
--	
--
</pre>
<p>Ou como último elemento, e com um atributo cujo o valor será a função MAX de um determinado caminho + 1 (já complicando um pouco):</p>
<pre class="brush: sql">-- Adicionando Olympus na última posição com o valor do Id maior + 1
SET @X.modify('insert Olympus as last into (//Armario)[1]')

--Resultado:
--
--	
--		Reebok
--		Nike
--		Adidas
--		Freeway
--		All Star
--		Olympus
--	
--
</pre>
<p>Modificando o atributo do primeiro elemento segundo uma determinada regra:</p>
<pre class="brush: sql">-- Modificando o Id de Reebok pelo valor do Id maior + 1
SET @X.modify('
	replace value of (//Produto)[1]/@Id
		with (
			let $i := max((//Produto)/@Id)
			return $i + 1
		)')

--Resultado:
--
--	
--		Reebok
--		Nike
--		Adidas
--		Freeway
--		All Star
--		Olympus
--	
--
</pre>
<p>Reordenando os elemento, utilizando o conceito do artigo de <a title="Iniciando com XQuery – Gerando XML no SQL Server" href="http://sqlfromhell.wordpress.com/2011/08/08/gerando-xml-no-sql-server-iniciando-com-xquery/" target="_blank" rel="noopener noreferrer">criação de XML por XQuery</a> e um “for” com “order by”:</p>
<pre class="brush: sql">-- Gerando um novo XML para ordenação dos Ids
SET @X = @X.query('
	
		
			{
				for $p in //Produto
				order by $p/@Id
					return $p
			}
		
	')

--Resultado:
--
--	
--		All Star
--		Freeway
--		Adidas
--		Nike
--		Olympus
--		Reebok
--	
--
</pre>
<p>Por fim, inserindo um elemento antes de um determinado elemento que se situa a posição [2]:</p>
<pre class="brush: sql">-- Adicionando Puma antes de Freeway
SET @X.modify('insert Puma before (//Produto)[2]')

--Resultado:
--
--	
--		All Star
--		Puma
--		Freeway
--		Adidas
--		Nike
--		Olympus
--		Reebok
--	
--
</pre>
<p>Espero que tenham gostado, pois acabei elaborando uma quantidade relativamente grande de exemplos para demonstrar as principais formas de se utilizar XQuery para modificar um XML no SQL Server, tentando evitar ao máximo de complexidade.</p>
<p><strong>Artigos relacionados:</strong></p>
<p><a title="Iniciando com XQuery – Lendo XML no SQL Server" href="http://sqlfromhell.wordpress.com/2011/08/02/lendo-xml-no-sql-server-iniciando-com-xquery/" target="_blank" rel="noopener noreferrer">Iniciando com XQuery – Lendo XML no SQL Server</a></p>
<p><a title="Iniciando com XQuery – Gerando XML no SQL Server" href="http://sqlfromhell.wordpress.com/2011/08/08/gerando-xml-no-sql-server-iniciando-com-xquery/" target="_blank" rel="noopener noreferrer">Iniciando com XQuery – Gerando XML no SQL Server</a></p>