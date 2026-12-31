> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>No artigo da semana passada, tivemos uma breve <a title="Gerenciando o SQL Server por meio de aplicações .NET – Primeiros passos" href="https://sqlfromhell.wordpress.com/2012/01/05/gerenciando-o-sql-server-por-meio-de-aplicacoes-net-primeiros-passos/" target="_blank" rel="noopener noreferrer">introdução à biblioteca SMO</a>, que pode ser tanto utilizada pelo .NET quanto pelo PowerShell para criar aplicações ou scripts para gerenciar o SQL Server.</p>
<p>Nesta semana, demonstrarei como utilizar as classes Smo.Backup e Smo.BackupDeviceItem, de um outro assembly do SMO, o SmoExtended, que poderá ser encontrado no caminho:</p>
<p><em>C:\Program Files\Microsoft SQL Server\100\SDK\Assemblies\Microsoft.SqlServer.SmoExtended.dll<br />
</em></p>
<p>As classes Smo.Backup e Smo.BackupDeviceItem são responsáveis respectivamente por gerar backup e determinar onde este será salvo.</p>
<p>Para demonstrar a utilização destas classes, adequei o <a title="Gerenciando o SQL Server por meio de aplicações .NET – Primeiros passos" href="https://sqlfromhell.wordpress.com/2012/01/05/gerenciando-o-sql-server-por-meio-de-aplicacoes-net-primeiros-passos/" target="_blank" rel="noopener noreferrer">exemplo da semana passada</a>, que relacionava os bancos de dados de uma determinada instancia do SQL Server, para também possibilitar identificar a data de ultimo backup de um determinado banco de dados e realizar o backup do mesmo:</p>
<p><img src="/blog/archive-media/32bac632cda188fd7255.png" alt="" /></p>
<p>Ajuste realizado:</p>
<pre class="brush: csharp; notranslate">// Gerando a classe Smo.Backup
var backup = new Backup { Database = database.Name };

// Definindo com o Smo.BackupDeviceItem onde será salvo o backup
var path = string.Format(@"C:\Temp\{0}_{1:yyyy-MM-dd HH_mm_ss}.bak", database.Name, DateTime.Now);

backup.Devices.AddDevice(path, DeviceType.File);

// Executando o backup
backup.SqlBackup(server);</pre>
<p>Código completo:</p>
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
                var lst = server.Databases.Cast&lt;Database&gt;().OrderBy(db =&gt; db.ID).ToArray();

                // Escrevendo a relação de banco de dados encontrados
                foreach (var db in lst) Console.WriteLine("{0}. {1}", db.ID, db.Name);

                // Recuperando o banco de dados por meio do número informado pelo usuário
                Console.WriteLine();
                Console.WriteLine("Digite o número do banco de dados:");

                var key = Console.ReadLine();

                int id;

                if (!int.TryParse(key, out id)) return;

                var database = lst.FirstOrDefault(db =&gt; db.ID == id);

                if (database == null) return;

                Console.WriteLine();

                // Recuperando informações do último backup do banco de dados
                if (database.LastBackupDate == DateTime.MinValue)
                {
                    Console.WriteLine("Nenhum backup encontrado.");
                }
                else
                {
                    Console.WriteLine("Último backup: {0:yyyy-MM-dd HH:mm:ss}", database.LastBackupDate);
                }
                Console.WriteLine();
                Console.WriteLine("Aperte ENTER para gerar um backup, ou qualquer outra tecla para sair.");

                if (Console.ReadKey().Key != ConsoleKey.Enter) return;

                // Gerando a classe Smo.Backup
                var backup = new Backup { Database = database.Name };

                // Definindo com o Smo.BackupDeviceItem onde será salvo o backup
                var path = string.Format(@"C:\Temp\{0}_{1:yyyy-MM-dd HH_mm_ss}.bak", database.Name, DateTime.Now);

                backup.Devices.AddDevice(path, DeviceType.File);

                // Executando o backup
                backup.SqlBackup(server);

                Console.WriteLine();
                Console.WriteLine("Backup concluído ...");
                Console.ReadKey();
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex.Message);
            }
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
}</pre>