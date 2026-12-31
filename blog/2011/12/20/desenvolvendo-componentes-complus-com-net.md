> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quando se trabalha com .NET em sistemas mistos com plataformas legadas, como ASP Classic, VB, VBScript, Delphi ou até mesmo Ole Automation do SQL Server, o .NET ainda permite interoperabilidade com estes sistemas por meio de componentes COM+, seja o .NET consumindo COM+ ou a plataforma legada consumindo um COM+ desenvolvido em .NET.</p>
<p>Como existem poucos artigos em português para explicar como desenvolver COM+ com .NET, procurei a demonstrar a criação de componente simples com C# no Visual Studio 2010.</p>
<p>Para a criação do componente, utilizei um projeto do tipo Class Library:</p>
<p><img src="/blog/archive-media/24260c258a21408e30bd.png" alt="" /></p>
<p>A este projeto adicionei referência à System.EnterpriseServices:</p>
<p><img src="/blog/archive-media/907998e0d36c49d34a1b.png" alt="" /></p>
<p>Nas propriedades do projeto, editei a “Assembly Information”,</p>
<p><img src="/blog/archive-media/84fa5e87d4223f1e59a6.png" alt="" /></p>
<p>especificando o Assembly como COM-Visible:</p>
<p><img src="/blog/archive-media/6c9a3efd0d6d0933d21c.png" alt="" /></p>
<p>De acordo com a plataforma do sistema legado (x64, x86) que o COM+ irá trabalhar, defini esta em Plataform target:</p>
<p><img src="/blog/archive-media/29733dc2dcf9e40dd8a8.png" alt="" /></p>
<p><em>Obs.: Esta opção é muito importante, pois é muito comum criar um componente em x64 e este não ser visível para uma aplicação VB x86, assim como tentar criar componentes x86 para tentar acessar por um VBScript que será executado em uma plataforma x64.</em></p>
<p>Por fim, criei uma chave “strong name” para o projeto:</p>
<p><img src="/blog/archive-media/038ef6f81b1f87c84747.png" alt="" /></p>
<p>Para uma classe .NET ser considerada componente, ela deverá ser herdada de System.EnterpriseServices.ServicedComponent, conforme abaixo, onde temos uma classe simples cujo o seu único método retorna um texto:</p>
<pre class="brush: csharp; notranslate">
using System.EnterpriseServices;

namespace DemoCom
{
    public class Objeto : ServicedComponent
    {
        public string Teste()
        {
            return "Demo COM+ //By SQL From Hell";
        }
    }
}
</pre>
<p>Após realizar o build do projeto, utilizei o regsvcs de acordo com a plataforma x86/x64 e versão da .NET Framework do projeto, informando o caminho do seu assembly (DLL) onde esta “$(TargetPath)”.</p>
<p><em>C:\Windows\Microsoft.NET\Framework\v4.0.30319\regsvcs.exe $(TargetPath)</em></p>
<p><em>C:\Windows\Microsoft.NET\Framework64\v4.0.30319\regsvcs.exe $(TargetPath)</em></p>
<p><img src="/blog/archive-media/60dba938db823af7c776.png" alt="" /></p>
<p>Após a instalação do componente, este será visível na relação de COM+ Applications no Component Services:</p>
<p><img src="/blog/archive-media/e4d978bd5c24d91a13fe.png" alt="" /></p>
<p>Para testar o COM+, utilizarei um VBScript simples:</p>
<pre class="brush: vb; notranslate">
Dim obj
Set obj = CreateObject("DemoCom.Objeto")
MsgBox obj.Teste
</pre>
<p><img src="/blog/archive-media/ac28781a4616fb6f8d5e.png" alt="" /></p>
<p>Também sendo possível por Ole Automation do SQL Server:</p>
<pre class="brush: sql; notranslate">
DECLARE @obj INT

DECLARE @return INT, @text NVARCHAR(4000)

-- Criando a 'instância' do componentes

EXEC @return = sp_OACreate 'DemoCom.Objeto', @obj OUT

-- Verificando se a chamada obteve sucesso.

IF @return = 0 PRINT 'COM: OK'

-- Chamando o método Teste

EXEC @return = sp_OAMethod @obj, 'Teste', @text OUT

IF @return = 0 PRINT 'Teste: OK'

PRINT 'Resultado: ' + @text
</pre>
<p>E por fim, para desinstalar o componente, bastará utilizar o mesmo regsvcs informando “/u”.</p>
<p><em>C:\Windows\Microsoft.NET\Framework\v4.0.30319\regsvcs.exe /u $(TargetPath)</em></p>
<p><em>C:\Windows\Microsoft.NET\Framework64\v4.0.30319\regsvcs.exe /u $(TargetPath)</em></p>
<p><img src="/blog/archive-media/d6c9d2b878396d334f58.png" alt="" /></p>
<p><strong>Artigos relacionados:</strong></p>
<p><a title="Acessando dados de Web Service com Ole Automation Procedures" href="https://sqlfromhell.wordpress.com/2011/09/29/ole-automation-procedures/" target="_blank" rel="noopener noreferrer">Acessando dados de Web Service com Ole Automation Procedures</a></p>