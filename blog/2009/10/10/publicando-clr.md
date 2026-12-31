> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Com este artigo, vou demonstrar como publicar manualmente no SQL Server as funções que tenham sido desenvolvido em um projeto SQL-CLR. Visto que não foram de tanta utilidade os links que eu enviei para aqueles que me questionaram por email, eu acredito que este artigo ajudará resolver estas necessidades.</p>
<p>Antes de iniciar com a demonstração, é necessário que entendam que o Visual Studio/.NET Framework gera o Assembly CLR (uma DLL, como preferir), que será necessário ser incorporada (referenciado) às outras Assembly já presentes no banco de dados. Antes de incorporar este Assembly, será necessário que seja habilitado o suporte/integração CLR presente no SQL Server (isso é uma configuração que vale para toda a instância do SQL Server e já foi demonstrada no artigo “<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/" target="_blank" rel="noopener noreferrer">Habilitando CLR no SQL Server</a>”).</p>
<p>O Assembly é incorporado á um banco de dados e não a toda a instância do SQL Server, desta forma, se quiser utilizar este assembly em outro banco, será necessário incorporar o assembly a este outro banco.</p>
<p>Todas as funcionalidades (stored procedures, funções…) do Assembly deverão ser referenciadas também no banco de dados, pois não são automaticamente criadas quando é incorporado o assembly.</p>
<p> </p>
<p><strong>Publicando Assemblies CLR no SQL Server</strong></p>
<p>Para publicações manuais, é recomendável optar pela opção “Release”, feito isso, clique na opção build do projeto.</p>
<p><img src="/blog/archive-media/91756a97dbaec9cd23e0.png" alt="" /></p>
<p>Você poderá encontrar o Assembly CLR do projeto na pasta “bin\Release” do projeto. Para chegar até esta pasta mais rapidamente, você pode clicar com o botão direito sobre o projeto e chamar o item “Open Folder in Windows Explorer”.</p>
<p><img src="/blog/archive-media/2c4cf4da644089c6683c.png" alt="" /> </p>
<p>Na pasta de release, você encontrará o assembly de seu projeto, agora mova este arquivo para uma pasta dentro do servidor de banco de dados.</p>
<p><img src="/blog/archive-media/6d656ede6b7806bbc7ed.png" alt="" /></p>
<p>No SQL Server, precisaremos referenciar o Assembly CLR ao banco de dados. Para executar este procedimento, é possível optar pelo SQL Server Management Studio, onde clicando com o botão direito em “Databases\[Nome do banco de dados]\Programmabiliby\Assemblies”, chamando o item “New Assembly” (conforme a figura abaixo), será aberto o painel de configurações para o novo assembly.</p>
<p><img src="/blog/archive-media/648ad4f448c820b9687f.png" alt="" /></p>
<p>Conforme a figura abaixo, informe o caminho para seu banco de dados e algumas configurações adicionais, que algumas vezes podem ser necessárias.</p>
<p><img src="/blog/archive-media/e1c5414eb2970ac0de8e.png" alt="" /></p>
<p>Ou se preferir, é possivel criar este novo assembly de forma semelhante por código, conforme o exemplo:</p>
<div><code>CREATE ASSEMBLY [CS_SQL] FROM 'D:\CS_SQL.dll'<br />
WITH PERMISSION_SET = SAFE</code></div>
<p>Pronto, agora você possui seu assembly dentro de seu banco de dados.</p>
<p><img src="/blog/archive-media/20fce073334496342d91.png" alt="" /> </p>
<p>Para criar as referencias às funções do Assembly CLR dentro do banco de dados, utilizarei o seguinte exemplo, onde é criada uma função SQL que possui características semelhantes as da função CLR por ela referenciada em EXTERNAL NAME.</p>
<div><code>CREATE FUNCTION [dbo].[Pitagoras](@ab [float], @bc [float])<br />
RETURNS [float]<br />
AS<br />
EXTERNAL NAME [CS_SQL].[UserDefinedFunctions].[Pitagoras]<br />
GO</code></div>
<p>Feito isso, basta testar.</p>
<div><code>SELECT dbo.Pitagoras(3,2) AS Resultado;</code></div>
<p> </p>
<p>Para finalizar esta série sobre CLR, no próximo artigo estarei trabalhando outra opção de integração CLR, ainda “unsafe”, mas uma opção interessante para trabalhar com cálculos pesados.</p>
<p> </p>
<p><strong>Artigos relacionados:</strong></p>
<p>Habilitando CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/</a></p>
<p>Criando funções CLR para o SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/">https://sqlfromhell.wordpress.com/2009/09/26/<span>funcoes-clr</span>/</a></p>
<p>Debug de funções CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/10/03/debug-clr/">https://sqlfromhell.wordpress.com/2009/10/03/debug-clr/</a></p>