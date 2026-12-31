> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Neste post de número <strong>100</strong>, para demonstrar como acessar um WebService com CLR-SQL, desenvolvi um projeto simples. Talvez vocês encontrem na internet outros exemplos, mas creio que esta é a forma mais prática de trabalhar com CLR-SQL com WebService no Visual Studio.</p>
<p><strong>Passo 1:</strong> Habilite o suporte à assembly no SQL Server (<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/" target="_blank" rel="noopener noreferrer">ver artigo</a>).</p>
<div><code>EXEC sp_configure 'clr enabled', 1<br />
RECONFIGURE<br />
GO</code></div>
<p><strong>Passo 2:</strong> Habilite a execução de assemblies External/Unsafe no seu banco de dados (<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/" target="_blank" rel="noopener noreferrer">ver artigo</a>).</p>
<div><code>ALTER DATABASE TesteDb<br />
SET TRUSTWORTHY ON<br />
GO</code></div>
<p><strong>Passo 3 e 4:</strong> Execute o Visual Studio 2005/2008 como administrador. Depois de criar sua solução CLR-SQL (<a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/" target="_blank" rel="noopener noreferrer">ver artigo</a>), adicione o projeto para seu WebService.</p>
<p><img loading="lazy" src="/blog/archive-media/d4a4e2486131209877f4.jpg" alt="" width="420" height="278" /></p>
<p><strong>Passo 5:</strong> O projeto no exemplo será do tipo “ASP.NET Web Service Application”.</p>
<p><img loading="lazy" src="/blog/archive-media/2a173cbdd3a7342f2db0.jpg" alt="" width="526" height="336" /></p>
<p><strong>Passo 6:</strong> Adicione um WebService.</p>
<p><img loading="lazy" src="/blog/archive-media/84e250a358fb0f790858.jpg" alt="" width="346" height="383" /></p>
<p><strong>Passo 6.1:</strong> Existem outros tipos de WebService no Visual Studio, mas no momento, vamos utilizar um WebService comum.</p>
<p><img loading="lazy" src="/blog/archive-media/c1bd7e9e6b9541627184.jpg" alt="" width="525" height="316" /></p>
<p><strong>Passo 6.2:</strong> Visualize o WebService no browser para evitar problemas nos próximos passos.</p>
<p><img loading="lazy" src="/blog/archive-media/df89f36002a6accf5cca.jpg" alt="" width="190" height="382" /></p>
<p>E como resultado:</p>
<p><img loading="lazy" src="/blog/archive-media/d5ae3a90e01faddb210d.jpg" alt="" width="474" height="454" /></p>
<p><strong>Passo 7:</strong> Voltando ao Visual Studio, adicione uma referência do WebService ao projeto CLR-SQL.</p>
<p><img loading="lazy" src="/blog/archive-media/958189c649a01eeaee34.jpg" alt="" width="190" height="279" /></p>
<p><strong>Passo 7.1:</strong> Visto que estamos em um ambiente de desenvolvimento, podemos utilizar um WebService que esteja vinculado a esta solução, mas nada impede de referenciado um WebService externo.</p>
<p><img loading="lazy" src="/blog/archive-media/c6f283589ed31cc10bbf.jpg" alt="" width="473" height="329" /></p>
<p><strong>Passo 7.2:</strong> Identifique o WebService que você deseja referenciar.</p>
<p><img loading="lazy" src="/blog/archive-media/47824e451f8de50c6715.jpg" alt="" width="472" height="328" /></p>
<p><strong>Passo 7.3:</strong> Nomeie a referência do seu WebService.</p>
<p><img loading="lazy" src="/blog/archive-media/767576b6c7b78ac375fd.jpg" alt="" width="478" height="332" /></p>
<p><strong>Passo 8:</strong> Adicionar uma função ao projeto CLR-SQL (<a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr/" target="_blank" rel="noopener noreferrer">ver artigo</a>).</p>
<p><img loading="lazy" src="/blog/archive-media/a5560e11ec85d11b0019.jpg" alt="" width="278" height="342" /></p>
<p><strong>Passo 9:</strong> Na função, crie uma instância do objeto WebService e chame o método desejado.</p>
<div><code>public partial class UserDefinedFunctions<br />
{<br />
  [Microsoft.SqlServer.Server.SqlFunction]<br />
  public static SqlString Test()<br />
  {<br />
    <strong>var ws = new SqlClrProject.WSProjectTest.Test();<br />
    return ws.HelloWorld();</strong><br />
  }<br />
};</code></div>
<p><strong>Passo 10:</strong> Agora será necessário alterar algumas configurações do projeto CLR-SQL:</p>
<p><img loading="lazy" src="/blog/archive-media/3b972faecbbb37069250.jpg" alt="" width="230" height="406" /></p>
<p><strong>Passo 10.1:</strong> Habilitar o nível de permissão “External” ao assembly:</p>
<p><img loading="lazy" src="/blog/archive-media/80a297ebf192223f8541.jpg" alt="" width="472" height="392" /></p>
<p><strong>Passo 10.2:</strong> Por ser utilizado um WebService (um objeto XML serializado), será necessário que um assembly adicional seja gerado pelo projeto. Basta alterar a opção “Generate Serialization Assembly” para “ON”.</p>
<p><img loading="lazy" src="/blog/archive-media/9647967e38f2324be310.jpg" alt="" width="472" height="553" /></p>
<p>Após o primeiro “Build” da solução, habilitando a opção “Show All Files” da “Solution Explorer”, você poderá encontrar o assembly adicional gerado pelo Visual Studio.</p>
<p><img loading="lazy" src="/blog/archive-media/0460768885042a54c1a6.jpg" alt="clip_image030[5]" width="192" height="255" /></p>
<p><strong>Obs.:</strong> Não se esqueça deste assembly ao publicar o projeto CLR-SQL no servidor.</p>
<p><strong>Artifício:</strong> No script de teste (<a href="https://sqlfromhell.wordpress.com/2009/10/03/debug-clr/" target="_blank" rel="noopener noreferrer">ver artigo</a>), será necessário adicionar este assembly adicional no SQL Server, assim você poderá utilizar como modelo o seguinte script:</p>
<div><code><span>--Criando o assembly adicional:</span><br />
CREATE ASSEMBLY [SqlClrProject.XmlSerializers]<br />
AUTHORIZATION [dbo]<br />
FROM 'D:\SqlClrProject\SqlClrProject\bin\Debug\SqlClrProject.XmlSerializers.dll'<br />
<span>-- Executando a função:</span><br />
PRINT dbo.Test()<br />
<span>-- Destruindo o assembly adicional:</span><br />
DROP ASSEMBLY [SqlClrProject.XmlSerializers]</code></div>
<p>Algumas vezes, projetos WebService e CLR-SQL no Visual Studio não se dão muito bem, mas é um ótimo recurso que o SQL Server 2005/2008 permite.</p>