> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Já tratamos no blog duas formas de interação da .NET Framework com o SQL Server, sendo a primeira e principal forma interação, por <a title="ADO.NET: Introdução" href="https://sqlfromhell.wordpress.com/2009/10/31/ado-net-introducao/" target="_blank" rel="noopener noreferrer">ADO.NET para execução de comandos T-SQL</a>,  e a segunda forma, por <a title="Trabalhando com SQL CLR – Resumo" href="https://sqlfromhell.wordpress.com/2011/01/03/trabalhando-com-sql-clr/" target="_blank" rel="noopener noreferrer">SQL CLR para estender funcionalidades do SQL com .NET</a>.</p>
<p>Além destas duas formas de interação, temos o SMO (<a title="SQL Server Management Objects" href="https://sqlfromhell.wordpress.com/category/smo/" target="_blank" rel="noopener noreferrer">SQL Server Management Objects</a>) que nos permite gerenciar o SQL Server utilizando um coleção de assemblies .NET, que podem ser utilizados em scripts do <a title="PowerShell" href="https://sqlfromhell.wordpress.com/category/powershell/" target="_blank" rel="noopener noreferrer">PowerShell</a> ou em aplicações .NET de forma bem transparente.</p>
<p>Há alguns anos escrevi um artigo para revista <a title="Mundo.Net: Gerenciando o SQL Server através de aplicações .Net" href="https://sqlfromhell.wordpress.com/2010/02/24/mundo-net-gerenciando-o-sql-server-atraves-de-aplicacoes-net/" target="_blank" rel="noopener noreferrer">Mundo .NET</a> sobre este assunto, mas não demonstrei muito do potencial que temos com SMO.</p>
<p>A partir deste artigo, pretendo iniciar uma nova série de artigos que tratarão várias formas de utilizar SMO com .NET e também com <a title="PowerShell" href="https://sqlfromhell.wordpress.com/category/powershell/" target="_blank" rel="noopener noreferrer">PowerShell</a> (mais como um comparativo de como fazer com .NET e com PowerShell).</p>
<p>Hoje, vamos começar com uma aplicação .NET simples que ilustra bem a utilização do SMO.</p>
<p>Tento um projeto .NET, o primeiro passo será encontrar os assemblies que compõe a SMO, no caso do SQL Server 2008 (100). Eles podem ser encontrados nas pastas:</p>
<p><em>C:\Program Files\Microsoft SQL Server\100\SDK\Assemblies<br />
</em><em>C:\Program Files (x86)\Microsoft SQL Server\100\SDK\Assemblies</em></p>
<p><strong>Caso não os encontre, você pode instalá-los:</strong><br />
<a title="Microsoft SQL Server 2008 Management Objects" href="http://www.microsoft.com/download/en/details.aspx?id=16177#SMO" target="_blank" rel="noopener noreferrer">http://www.microsoft.com/download/en/details.aspx?id=16177#SMO</a><br />
(Microsoft SQL Server 2008 Management Objects)</p>
<p>Para a nossa primeira aplicação, precisaremos dos seguintes assemblies referenciados em nossa aplicação:</p>
<p><em>Microsoft.SqlServer.Smo.dll<br />
Microsoft.SqlServer.ConnectionInfo.dll<br />
Microsoft.SqlServer.Management.Sdk.Sfc.dll<br />
</em></p>
<p><img src="/blog/archive-media/31b17247753b66d2ccf6.png" alt="" /></p>
<p>Adicionadas as referencias ao projeto, será possível criar uma aplicação simples em .NET (em C# no meu caso) para relacionar os bancos de dados de uma determinada instancia do SQL Server:</p>
<pre class="brush: csharp; notranslate">using System;
using System.Linq;
using System.Security;
using Microsoft.SqlServer.Management.Smo;
using Microsoft.SqlServer.Management.Common;

namespace DemoSmo
{
    class Program
    {
        static void Main()
        {
            Console.WriteLine("Servidor:");
            var serverInstance = Console.ReadLine();
            Console.WriteLine();

            Console.WriteLine("Usuário:");
            var user = Console.ReadLine();
            Console.WriteLine();

            ServerConnection conn;

            if (!string.IsNullOrEmpty(user))
            {
                Console.WriteLine("Senha:");
                var pass = ReadPassword();
                Console.WriteLine();

                // Criando um objeto de conexão com SQL Authentication
                conn = new ServerConnection(serverInstance, user, pass);
            }
            else
            {
                // Criando um objeto de conexão com Windows Authentication
                conn = new ServerConnection(serverInstance);
            }

            // Criando um objeto que abstrai a instância do SQL Server
            var server = new Server(conn);

            Console.WriteLine("Carregando lista de bancos de dados ...");
            Console.WriteLine();

            try
            {
                // Recuperando a lista de banco de dados
                var lst = server.Databases;

                // Escrevendo a relação de banco de dados encontrados
                foreach (var db in lst.Cast&lt;Database&gt;().OrderBy(e =&gt; e.ID))
                {
                    Console.WriteLine("{0}. {1}", db.ID, db.Name);
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex.Message);
            }

            Console.WriteLine();
            Console.WriteLine("Concluído ...");
            Console.ReadKey();
        }

        // Método para evitar que a senha digitada apareça na tela da aplicação
        private static SecureString ReadPassword()
        {
            var pass = new SecureString();

            while (true)
            {
                var key = Console.ReadKey(true);

                if (key.Key == ConsoleKey.Enter) break;

                pass.AppendChar(key.KeyChar);

                Console.Write("*");
            }

            Console.WriteLine();

            return pass;
        }
    }
}
</pre>
<p>E por fim, executando a aplicação por <a title="Habilitando SQL Authentication e o usuário “sa”" href="https://sqlfromhell.wordpress.com/2009/05/24/habilitando-sql-authentication-e-o-usuario-sa/" target="_blank" rel="noopener noreferrer">SQL Authentication</a>:</p>
<p><img src="/blog/archive-media/8cb1fc53df36abff9301.png" alt="" /></p>
<p>E por Windows Authetication:</p>
<p><img src="/blog/archive-media/5fe9c60e8662b54fc3c9.png" alt="" /></p>
<p>Por enquanto não há muitos materiais no blog sobre <a title="SQL Server Management Objects" href="https://sqlfromhell.wordpress.com/category/smo/" target="_blank" rel="noopener noreferrer">SMO</a>, então você pode esperar novos artigos serem publicados, encontrar outras fontes pela internet ou comprar <a title="Mundo.Net: Gerenciando o SQL Server através de aplicações .Net" href="https://sqlfromhell.wordpress.com/2010/02/24/mundo-net-gerenciando-o-sql-server-atraves-de-aplicacoes-net/" target="_blank" rel="noopener noreferrer">a revista que tem o artigo que escrevi sobre SMO</a>.</p>
<p>Até o próximo artigo!</p>