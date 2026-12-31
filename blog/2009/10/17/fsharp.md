> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>No artigo desta semana, estarei demonstrando a criação de funções UNSAFE em um ambiente de integração CLR com o SQL Server. Um detalhe importante é o uso do F#, uma das novas linguages suportadas pelo Visual Studio 2008 e 2010.<strong> </strong></p>
<p>Para aqueles que desejam aprender um pouco mais sobre F#, abaixo segue o link de um artigo muito bom do Ted Neward:<br />
<a href="http://msdn.microsoft.com/pt-br/magazine/cc164244.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/pt-br/magazine/cc164244.aspx</a></p>
<p><strong>Microsoft F# May 2009 CTP</strong></p>
<p>Para esta demonstração, estarei utilizando o Visual Studio 2008 com Microsoft F# May 2009 CTP, esta distribuição do F# além de ser bem diferente das primeiras, possui uma boa integração com o Visual Studio. Abaixo o link para download:<br />
<a href="http://www.microsoft.com/downloads/details.aspx?FamilyID=7bb32f32-9fac-4f34-ad56-b0bda130cf00&amp;displaylang=en" target="_blank" rel="noopener noreferrer">http://www.microsoft.com/downloads/details.aspx?FamilyID=7bb32f32-9fac-4f34-ad56-b0bda130cf00&amp;displaylang=en</a></p>
<p><strong>Criando um assembly CLR com F#:</strong></p>
<p>Após instalar o CTP, além dos templates convencionais do Visual Studio 2008, haverá três modelos para trabalhar com o F#, o que utilizarei será o “F# Library”:</p>
<p><img src="/blog/archive-media/83fc6fc54031a7670e1d.jpg" alt="" /></p>
<p>Como comentei no segundo artigo de Integração CLR, são necessárias algumas DLLs para o desenvolvimento dos competentes CLR para o SQL Server. Visto que nem todas as DLLs necessárias estão referenciadas no projeto desta demonstração, será necessário adicioná-las, clicando com o botão direito do mouse sobre “References”, opção “Add References…”:</p>
<p><img src="/blog/archive-media/a39bcaeb675623c05af5.jpg" alt="" /> </p>
<p>A primeira referencia é a System.Data, que é responsável pelas bibliotecas ADO.Net:</p>
<p><img src="/blog/archive-media/c90a71390489f35b2bb0.jpg" alt="" /></p>
<p>E a segunda, System.Xml, responsável pelos objetos que estarão presentes na comunicação do SQL-CLR.</p>
<p><img src="/blog/archive-media/3825f67bfd24aff1870b.jpg" alt="" /></p>
<p>Para o desenvolvimento de um assembly semelhante ao do <a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/" target="_blank" rel="noopener noreferrer">segundo artigo de Integração CLR</a>, criarei um arquivo com extensão “fs” (lembrando que nos projetos F#, o nome do arquivo corresponde ao nome da classe no assembly).</p>
<p>Neste arquivo, primeiramente adicionarei as referencias aos tipos e entidades do SQL Server (semelhante ao using do C#):</p>
<div><code>open System.Data.SqlTypes<br />
open Microsoft.SqlServer.Server</code></div>
<p>Em seguida, escreverei a função que calculará Pitagoras em F#:</p>
<div><code>[&lt;SqlFunction&gt;]<br />
let Pitagoras (ab : SqlDouble, bc : SqlDouble) =<br />
    let AB = ab.Value<br />
    let BC = bc.Value<br />
    let AC = sqrt((AB * AB) + (BC * BC))<br />
    AC</code></div>
<p>Para a publicação, será necessária também a DLL da FSharp.Core. De forma a agilizar o processo, acessarei as propriedades da referência FSharp.Core:</p>
<p><img src="/blog/archive-media/186e349ee465c59455cd.jpg" alt="" /> </p>
<p>Em seguida habilitando a propriedade “Copy Local”:</p>
<p><img src="/blog/archive-media/af5848bc8ad7a4e79c45.jpg" alt="" /></p>
<p>Após criar uma release do projeto, na pasta bin\Release estarão os dois assemblies necessários para a integração.</p>
<p><img src="/blog/archive-media/e4df137329338f0c524f.jpg" alt="" /></p>
<p><strong>Publicando os assemblies no SQL Server:</strong> </p>
<p>Agora no SQL Server, habilitarei a integração com CLR:</p>
<div><code>sp_configure 'clr enabled', 1<br />
RECONFIGURE<br />
GO</code></div>
<p>E no banco de dados, habilitarei a utilização de assemblies UNSAFE:</p>
<div><code>ALTER DATABASE [Nome do banco de dados]<br />
SET TRUSTWORTHY ON<br />
GO</code></div>
<p>Depois será necessário adicionar os dois assemblies com a opção de PERMISSION_SET = UNSAFE, conforme a sintaxe:</p>
<div><code>USE [Nome do banco de dados]<br />
GO<br />
CREATE ASSEMBLY [Nome do assembly]<br />
FROM 'Caminho do assembly'<br />
WITH PERMISSION_SET = UNSAFE<br />
GO</code></div>
<p>Primeiramente, criarei o para FSharp.Code.dll e em seguida a DLL do componente, exemplo:</p>
<div><code>USE [SqlFromHell]<br />
GO<br />
CREATE ASSEMBLY [FSharp.Core]<br />
FROM 'D:\FSharp.Core.dll'<br />
WITH PERMISSION_SET = UNSAFE<br />
GO<br />
CREATE ASSEMBLY [FS_SQL]<br />
FROM 'D:\FS_SQL.dll'<br />
WITH PERMISSION_SET = UNSAFE<br />
GO</code></div>
<p>Para a criação da função SQL é possível utilizar a seguinte sintaxe:</p>
<div><code>CREATE FUNCTION [dbo].[Nome da função SQL]<br />
RETURNS [float]<br />
AS<br />
EXTERNAL NAME [Nome do assembly].[Nome da classe].[Nome da função]<br />
GO</code></div>
<p>Exemplo:</p>
<div><code>CREATE FUNCTION [dbo].[Pitagoras] (@AB [float], @BC [float])<br />
RETURNS [float]<br />
AS<br />
EXTERNAL NAME [FS_SQL].[Pitagoras].[Pitagora<strong>s]<br />
GO</strong></code></div>
<p>Depois, basta testar:</p>
<div><code>SELECT dbo.Pitagoras(3,2)</code></div>
<p><strong>Considerações finais:</strong></p>
<p>Na realidade, a DLL que é considera UNSAFE pelo SQL Server é a FSharp.Core, mas como o componente desenvolvido faz uso da FSharp.Code, ela somente necessitará ser considerada UNSAFE para ser executada.</p>
<p>Para as futuras release da .Net Framework e do Visual Studio, acredito que também existirá os mesmos templates que existem para o C#, J# e VB.Net também para o F#, visto que na internet existem diversos exemplo de implementação do com aplicações Windows, Web e até mesmo com SilverLight.</p>
<p>Finalizando esta séria de artigos sobre CLR, é perceptível como existem muitas possibilidades com o SQL Server tão pouco exploradas pelos profissionais de banco de dados e até mesmo desconhecidas pelos desenvolvedores.</p>
<p>As facilidades de integração com SQL Server também estão presentes em outras formas de integração como o SMO, ADO.Net e serviços do SQL Server como Integration Services e Reporting Services, permitindo os profissionais de banco de dados e desenvolvedores utilizarem o máximo de sua criatividade para criar soluções para o mundo coorporativo.</p>
<p>Ainda estou pensando se vou terminar por aqui a série de artigos sobre SQL-CLR, então se tiverem alguma dúvida ou dica para um novo artigo, poderá ser grandemente útil para elaboração dos próximos artigos.</p>
<p><strong>Artigos relacionados:</strong></p>
<p>Habilitando CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/</a></p>
<p>Criando funções CLR para o SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/">https://sqlfromhell.wordpress.com/2009/09/26/<span>funcoes-clr</span>/</a></p>
<p>Debug de funções CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/10/03/debug-clr/">https://sqlfromhell.wordpress.com/2009/10/03/debug-clr/</a></p>
<p>Publicando Assemblies e Funções CLR no SQL Server<br />
<a href="https://sqlfromhell.wordpress.com/2009/10/10/publicando-clr/">https://sqlfromhell.wordpress.com/2009/10/10/publicando-clr/</a></p>
<p><strong>O melhor site de F# que já encontrei:</strong></p>
<p>FSharp.it – Functional programming on .Net<br />
<a href="http://fsharp.it/" target="_blank" rel="noopener noreferrer">http://fsharp.it/</a></p>