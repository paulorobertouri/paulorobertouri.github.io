> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Após entendermos como utilizar o método de Script dos objetos do SMO com a finalidade de gerar <a title="Gerando scripts do banco de dados por .NET – Passo 1" href="https://sqlfromhell.wordpress.com/2012/01/17/gerando-scripts-do-banco-de-dados-por-net-passo-1/">scripts dos objetos do SQL Server</a>, esta semana veremos como utilizar o Script, um objeto um pouco mais complexo com a finalidade de gerar o script de vários objetos de uma só vez.</p>
<p>Antes de conhecermos o objeto Scripter, é importante entender que os objetos do SQL Server no SMO possuem uma URN, um caminho para identifica-los no SQL Server, exemplo:</p>
<blockquote>
<p>{Server[@Name=’SERVIDOR\INSTANCIA’]/<br />
Database[@Name=’BANCO DE DADOS’]/<br />
TipoDoObjeto[@Name=’OBJETO’ …]}</p>
</blockquote>
<p>Com o nosso objeto Scripter, poderemos gerar scripts tanto informando os objetos que serão “scriptados” ou as URNs destes. Visto que as URN são uma forma mais simples de referenciar os objetos a serem “scriptados”, trabalharemos o nosso exemplo de utilização do Scripter com URNs:</p>
<pre class="brush: csharp; notranslate">using System;
using System.IO;
using System.Linq;
using Microsoft.SqlServer.Management.Smo;

namespace DemoSmo
{
    class DemoScripter
    {
        static void Main()
        {
            const string serverName = @".\SQLEXPRESS";

            const string databaseName = "DemoAspNet";

            const string scriptPath = @"C:\TEMP\DemoAspNet.sql";

            var server = new Server(serverName);

            var database = server.Databases[databaseName];

            var urn = new UrnCollection();

            Console.WriteLine("Carregando roles...");

            var roles = database.Roles.Cast&lt;DatabaseRole&gt;()
                .Where(obj =&gt; !obj.IsFixedRole)
                .Select(obj =&gt; obj.Urn);

            urn.AddRange(roles);

            Console.WriteLine("Carregando schemas...");

            var schemas = database.Schemas.Cast&lt;Schema&gt;()
                .Where(obj =&gt; !obj.IsSystemObject)
                .Select(obj =&gt; obj.Urn);

            urn.AddRange(schemas);

            Console.WriteLine("Carregando tables...");

            var tables = database.Tables.Cast&lt;Table&gt;()
                .Where(obj =&gt; !obj.IsSystemObject)
                .Select(obj =&gt; obj.Urn);

            urn.AddRange(tables);

            Console.WriteLine("Carregando views...");

            var views = database.Views.Cast&lt;View&gt;()
                .Where(obj =&gt; !obj.IsSystemObject)
                .Select(obj =&gt; obj.Urn);

            urn.AddRange(views);

            Console.WriteLine("Carregando procedures...");

            var procs = database.StoredProcedures.Cast&lt;StoredProcedure&gt;()
                .Where(obj =&gt; !obj.IsSystemObject)
                .Select(obj =&gt; obj.Urn);

            urn.AddRange(procs);

            using (var file = new StreamWriter(scriptPath))
            {
                Console.WriteLine("Script do banco de dados...");

                foreach (var str in database.Script())
                {
                    file.WriteLine(str);
                    file.WriteLine("GO");
                }

                file.WriteLine("USE [{0}]", database.Name);
                file.WriteLine("GO");

                Console.WriteLine("Script dos objetos...");

                //Definindo o Scripter e o ScriptOptions
                var scripter = new Scripter(server) { Options = { DriAll = true } };

                foreach (var str in scripter.Script(urn))
                {
                    file.WriteLine(str);
                    file.WriteLine("GO");
                }
            }

            Console.WriteLine("Script concluído ...");

            Console.ReadKey();
        }
    }
}
</pre>
<p>Neste exemplo, gerei o script das roles, schemas, tabelas, views e procedures de um banco de dados simples que possuo, mas de acordo com seu cenário, também será possível/necessário relacionar functions, índices e triggers da mesma forma que foi realizado com os outros objetos.</p>