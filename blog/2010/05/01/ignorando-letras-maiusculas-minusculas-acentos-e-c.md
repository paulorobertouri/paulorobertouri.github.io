> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>No SQL Server, COLLATIONs são estruturas que definem regras para os algoritmos de pesquisa e ordenação das consultas, isso quer dizer que quando se compara textos no WHERE ou ordena as consultas no ORDER BY, o COLLATION do banco de dados definirá se o algoritmo da consulta diferenciará entre letras maiúsculo-minúsculas, acentos, ç-c e outras regras não muito úteis para idiomas latinos.</p>
<p>Existem três “hierarquias” básicas na utilização de COLLATIONs:</p>
<h3>Banco de dados</h3>
<p>Nível mais geral para especificar o COLLATE utilizado pelas consultas. Podemos identificar os COLLATEs de todos os banco de dados de uma instância por meio da seguinte query:</p>
<div><code>SELECT name, collation_name FROM sys.databases</code></div>
<p>E podemos definir na criação do banco de dados ou alterar com a DDL ALTER DATABASE, exemplo:</p>
<div><code>ALTER DATABASE BancoDeDados COLLATE Latin1_General_CS_AI</code></div>
<h3>Coluna</h3>
<p>Quando criamos uma coluna numa tabela e não definimos seu COLLATE, ela obedecerá ao COLLATE do banco de dados. Podemos identificar os COLLATEs das colunas por meio da seguinte query:</p>
<div><code>SELECT OBJECT_NAME(object_id), name, collation_name FROM sys.columns WHERE collation_name IS NOT NULL</code></div>
<p>E podemos definir o na criação ou alteração da tabela.</p>
<h3>Consulta</h3>
<p>Em nível de consulta, podemos utilizar COLLATEs específicos para comparação e ordenação, exemplos:</p>
<div><code>SELECT name FROM clients WHERE name LIKE 'A%' COLLATE Latin1_General_BIN<br />
SELECT name FROM clients ORDER BY name COLLATE Latin1_General_CI_AI</code></div>
<p>Tanto nas comparações de textos quanto nas ordenações, podemos alterar estas regras de COLLATE, se for necessário. Mas se for necessário alterar estas regras de COLLATE muitas vezes, verifique se não é melhor mudar o COLLATE do banco de dados ou alterar o COLLATE das colunas.</p>
<h3>Conhecendo um pouco da estrutura dos COLLATEs</h3>
<p>Quando os textos precisam ser idênticos a nível binário, podemos utilizar os COLLATEs terminados com BIN, exemplo:</p>
<div><code>SELECT<br />
CASE WHEN 'Produção' = 'Produção' COLLATE Latin1_General_BIN<br />
THEN 1<br />
ELSE 0 END</code></div>
<p>Quando os textos precisam ser idênticos em nível de minúsculas/maiúsculas, podemos utilizar os COLLATEs com CS:</p>
<div><code>SELECT<br />
CASE WHEN 'Produção' = 'Produção' COLLATE SQL_Latin1_General_CP1_CS_AS<br />
THEN 1<br />
ELSE 0 END</code></div>
<p>Para ignorar a diferença entre as letras maiúsculas e minúsculas, utilizamos COLLATEs com CI:</p>
<div><code>SELECT<br />
CASE WHEN 'Produção' = 'produção' COLLATE SQL_Latin1_General_CP1_CI_AS<br />
THEN 1<br />
ELSE 0 END</code></div>
<p>Quando precisamos ignorar acentos, COLLATES com AI (insensibilidade a acentos):</p>
<div><code>SELECT<br />
CASE WHEN 'Produção' = 'produçao' COLLATE SQL_Latin1_General_CP1_CI_AI<br />
THEN 1<br />
ELSE 0 END</code></div>
<p>Quando precisamos ignorar a diferença até do ç e c, recomendo a utilização de COLLATEs com CI e AI do sistema operacional, exemplo:</p>
<div><code>SELECT<br />
CASE WHEN 'Produção' = 'producao' COLLATE Latin1_General_CI_AI<br />
THEN 1<br />
ELSE 0 END</code></div>