> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas,</p>
<p>Este final de semana, fiquei com um pouco de saudades do PHP e resolvi ‘brincar’ com ele. Faz quase 2 anos que parei de desenvolver com PHP, foi bem “nostálgico” escrever algumas linhas (até coloquei aquela música “Purple Rain” do Prince neste momento #OLD), pois acompanhei desde a evolução da versão 3 até a 5.</p>
<p>A principal novidade que identifiquei foi a compatibilidade com FastCGI funcionando 100% no IIS (antes era Apache ou funcionando ‘meia-boca’ no modo CGI do IIS), código-fonte do PHP feito no Visual Studio 2008 (antes Visual C++ 6) e instalador que funciona 100% no Windows x64, conforme comprovo com o artigo, instalando no Windows 7 x64.</p>
<p>Como eu já tinha o ‘IIS 7.5’ instalado por causa do SSRS 2005 (<a href="https://sqlfromhell.wordpress.com/2009/10/24/ssrs/" target="_blank" rel="noopener noreferrer">ver artigo</a>), a única opção adicional que marquei foi em Recursos de Desenvolvimento de Aplicativos a opção CGI, pois caso ela não esteja marcada, só será possível instalar no modo CGI tradicional.</p>
<p><img src="/blog/archive-media/4fba4ac138076f0a3215.png" alt="" /></p>
<p>Depois de baixar uma versão do PHP no site <a href="http://windows.php.net/download/" target="_blank" rel="noopener noreferrer">http://windows.php.net/download/</a> vamos à instalação, no caso estou utilizando a versão “VC9 x86 Thread Safe – Installer”:</p>
<p><img src="/blog/archive-media/bf5b6e136ad9b31e7b60.png" alt="" /></p>
<p>Selecione a pasta de destino, não tem problema instalar no local sugerido:</p>
<p><img src="/blog/archive-media/c2c831dca24aecf90c2f.png" alt="" /></p>
<p>Já que foi habilitada a opção CGI no IIS, é possível instalar no modo “IIS FastCGI”:</p>
<p><img src="/blog/archive-media/1f75df56636fb2b18c78.png" alt="" /></p>
<p>Determine o que as extensões e extras que deseja instalar. Como padrão as extensões já trazem marcadas as DLL do PostGreSQL e do MySQL:</p>
<p><img src="/blog/archive-media/db7dde21cea1c86deaa2.png" alt="" /></p>
<p>Concluída a instalação vamos realizar o primeiro teste, para isso crie na pasta das aplicações web do IIS (por padrão, C:\inetpub\wwwroot ) um arquivo ‘index.php’ com o seguinte código:</p>
<div><code>&lt;?php<br />
phpinfo();<br />
?&gt;</code></div>
<p> <br />
E como resultado:</p>
<p><img loading="lazy" src="/blog/archive-media/4e79d6f4874df4c4b4ac.png" alt="" width="575" height="320" /></p>
<p>Agora, vamos à instalação das extensões do SQL Server. No site de downloads da Microsoft (<a href="http://www.microsoft.com/downloads" target="_blank" rel="noopener noreferrer">http://www.microsoft.com/downloads</a>) procure “SQL Server PHP”, se você encontrar o “<a href="http://www.microsoft.com/downloads/details.aspx?displaylang=en&amp;FamilyID=ccdf728b-1ea0-48a8-a84a-5052214caad9" target="_blank" rel="noopener noreferrer">SQL Server Driver for PHP 1.1 CTP – October 2009</a>”, pode ficar tranqüilo que ele funciona. Mas se preferir uma versão mais segura tente o “<a href="http://www.microsoft.com/downloads/details.aspx?displaylang=en&amp;FamilyID=61bf87e0-d031-466b-b09a-6597c21a2e2a" target="_blank" rel="noopener noreferrer">SQL Server Driver for PHP 1.0 Cumulative Update – April 2009</a>”.</p>
<p>Na instalação do SQL Server Driver for PHP (se possível, execute como administrador o instalador), recomendo informar uma pasta temporária, pois você somente precisará de uma das DLLs que serão instaladas.</p>
<p><img src="/blog/archive-media/f0edff1b3a979ba9e1e2.png" alt="" /></p>
<p>Feita a instalação (normalmente ela dá erro, mas não se preocupe as DLLs vão para a pasta corretamente, mesmo com erro), copie a DLL de acordo com a versão do PHP, exemplo “PHP <strong>5.3 VC9</strong> x86 <strong>Thread Safe</strong>” é “php_sqlsrv_<strong>53</strong>_<strong>ts</strong>_<strong>vc9</strong>.dll” e coloque na pasta de extensões do PHP (normalmente ‘C:\Program Files (x86)\PHP\ext’) e adicione no arquivo php.ini (normalmente na pasta ‘C:\Program Files (x86)\PHP’) as linhas seguintes, conforme o nome de sua DLL:</p>
<div><code>[PHP_SQLSRV]<br />
extension=php_sqlsrv_53_ts_vc9.dll</code></div>
<p>Procure colocar estas linhas junto às outras definições de extensões, deixando o arquivo manutenível em futuras necessidades.</p>
<p>Antes de testar, se caso o computador não tiver o SQL Server instalado na mesma máquina, instale o SQL Server Native Client:<br />
<a href="http://www.microsoft.com/downloads/details.aspx?FamilyId=C6C3E9EF-BA29-4A43-8D69-A2BED18FE73C&amp;displaylang=en" target="_blank" rel="noopener noreferrer">http://www.microsoft.com/downloads/details.aspx?FamilyId=C6C3E9EF-BA29-4A43-8D69-A2BED18FE73C&amp;displaylang=en</a></p>
<p>Outro detalhe antes de testar, reinicie o serviço do IIS (por desencargo de consciência), depois veja novamente aquele arquivo PHP que criado anteriormente. Se tudo der certo, procurando “sqlsrv”, você encontrará o detalhamento da extensão do SQL Server:</p>
<p><img src="/blog/archive-media/a1943f96b1e6ea6f0cea.png" alt="" width="575" /></p>
<p>Para um teste (no caso utilizei um usuário “sa” com senha “123456”, o SQL Server na máquina “localhost”, com SQL Authentication habilitado – <a href="https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa/" target="_blank" rel="noopener noreferrer">ver artigo</a>), crei o seguinte código:</p>
<div><code>&lt;pre&gt;<br />
&lt;?php<br />
//Definição do servidor (no caso "." pode substituir "localhost")<br />
$serverName = ".";<br />
//Definição de banco de dados, usuário e senha<br />
$connectionInfo = array(<br />
 "Database"=&gt;"master",<br />
 "UID"=&gt;"sa",<br />
 "PWD"=&gt;"123456"<br />
);<br />
$conn = sqlsrv_connect($serverName, $connectionInfo);<br />
if($conn === false)<br />
{<br />
 echo "Bug: Alguma coisa errada na conexão.\n";<br />
 print_r(sqlsrv_errors());<br />
}<br />
else<br />
{<br />
 //Query modelo<br />
 $tsql = "SELECT name FROM sys.all_views WHERE name LIKE 'dm%' ORDER BY name";<br />
 $stmt = sqlsrv_query($conn, $tsql);<br />
 if ($stmt)<br />
 {<br />
  echo "Resultado:\n";<br />
  //Loop para os resultados<br />
  while($row = sqlsrv_fetch_array($stmt, SQLSRV_FETCH_NUMERIC))<br />
  {<br />
   echo $row[0] . "\n";<br />
  }<br />
  //Importante: Fechar a query<br />
  sqlsrv_free_stmt($stmt); <br />
 }<br />
 else<br />
 {<br />
  echo "Bug: Alguma coisa errada na query.\n";<br />
  print_r(sqlsrv_errors());<br />
 } <br />
 // Importante: Fechar a conexão<br />
 sqlsrv_close($conn);<br />
}<br />
?&gt;<br />
&lt;/pre&gt;<br />
</code></div>
<p>E como resultado:</p>
<p><img src="/blog/archive-media/aea9f06bcba40be71842.png" alt="" width="575" /></p>
<p>A partir daqui, o material no site do MSDN será de grande utilidade para entender como funciona as funções do SQL Server Driver for PHP:<br />
<a href="http://msdn.microsoft.com/en-us/library/ee229548(SQL.10).aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ee229548(SQL.10).aspx</a></p>
<p>As mudanças dos métodos para trabalhar com SQL Server no PHP ficaram ótimas, creio que para quem já esta acostumado a trabalhar com o MySQL não terá muitas dificuldades. Bem que o SQL Server poderia já ser nativo no PHP já que é feito no VS2008…</p>
<p>Bem pessoal, acho que com este artigo pago minhas dívidas com o PHP, linguagem que me ajudou a pagar a faculdade e alguns periféricos para meu PC. Tenho algumas dívidas para com o MySQL, Oracle e PostGreSQL, mas como o blog ainda é novo, ainda vou ter muitas oportunidades de falar sobre eles.</p>
<p>Qualquer dúvida sobre o artigo, comentários, reclamações ou elogios, fiquem a vontade de comentar ou até mesmo me procurarem por email (se for muito urgente). Então até o próximo artigo!</p>