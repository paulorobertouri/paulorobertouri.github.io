> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Na semana passada vimos um <a title="Exemplo de Deadlock no SQL Server" href="https://sqlfromhell.wordpress.com/2012/03/28/exemplo-de-deadlock-no-sql-server/" target="_blank" rel="noopener noreferrer">exemplo de Deadlock com SQL Server</a>, e para monitorar e rastrear eventos deste gênero podemos optar por várias alternativas, dentre elas a utilização de <a href="http://msdn.microsoft.com/en-us/library/ms178104.aspx" target="_blank" rel="noopener noreferrer">Trace Flags </a>e <a href="http://www.sqlmag.com/article/sql-server-profiler/gathering-deadlock-information-with-deadlock-graph" target="_blank" rel="noopener noreferrer">SQL Server Profiler</a>, e também podemos monitorar de forma bem transparente com os eventos do SMO.</p>
<p>De uma maneira bem simples, o código abaixo monitora os eventos de Deadlock de uma determinada instancia do SQL Server, e quando ocorre uma Deadlock, ele informa os SPID que estão relacionadas a este evento, e gera um Deadlock File para obter maiores detalhes sobre o deadlock.</p>
<pre class="brush: csharp; notranslate">using System;
using System.IO;
using System.Linq;
using System.Xml.Linq;
using Microsoft.SqlServer.Management.Smo;

namespace DemoSmo
{
    static class DemoEvent3
    {
        public static void Run()
        {
            const string serverName = @".\SQLEXPRESS";

            var server = new Server(serverName);

            var eventSet = new ServerTraceEventSet(
                ServerTraceEvent.LockDeadlock,
                ServerTraceEvent.LockDeadlockChain,
                ServerTraceEvent.DeadlockGraph
                );

            server.Events.SubscribeToEvents(eventSet, OnDeadlock);

            server.Events.StartEvents();

            Console.ReadKey();

            server.Events.StopEvents();

            server.Events.UnsubscribeFromEvents(eventSet);
        }

        private static void OnDeadlock(object sender, ServerEventArgs e)
        {
            switch (e.EventType)
            {
                case EventType.DeadlockGraph:
                    DeadlockGraph(e);
                    break;
                case EventType.LockDeadlockChain:
                    LockDeadlockChain(e);
                    break;
                case EventType.LockDeadlock:
                    Console.WriteLine("Data/Hora: {0:dd/MM/yyyy HH:mm}", e.PostTime);
                    Console.WriteLine("Vítima escolhida: SPID {0}", e.Spid);
                    break;
            }

            Console.WriteLine();
        }

        private static void LockDeadlockChain(ServerEventArgs e)
        {
            var textData = e.Properties.FirstOrDefault(prop =&gt; prop.Name == "TextData");

            if (textData == null) return;

            Console.WriteLine("Data/Hora: {0:dd/MM/yyyy HH:mm}", e.PostTime);
            Console.WriteLine(((string)textData.Value).TrimEnd());
        }

        private static void DeadlockGraph(ServerEventArgs e)
        {
            var path = string.Format(@"C:\TEMP\{0}.xdl", Guid.NewGuid());

            var textData = e.Properties.FirstOrDefault(prop =&gt; prop.Name == "TextData");

            if (textData == null) return;

            var xml = XDocument.Parse(((string)textData.Value))
                .Elements("TextData")
                .Elements("deadlock-list")
                .FirstOrDefault();

            if (xml == null) return;

            using (var file = new StreamWriter(path)) file.Write(xml.ToString(SaveOptions.DisableFormatting));

            Console.WriteLine("Data/Hora: {0:dd/MM/yyyy HH:mm}", e.PostTime);
            Console.WriteLine("Arquivo gerado: {0}", path);
        }
    }
}
</pre>
<p>A execução do código:</p>
<p><img title="Monitorando Deadlock com SMO" src="/blog/archive-media/04dc0f2183fa33c58c17.png" alt="Monitorando Deadlock com SMO" /></p>
<p>Os arquivos gerados:</p>
<p><img title="Deadlock Files" src="/blog/archive-media/ea9806724c2f2dd3ea76.png" alt="Deadlock Files" /></p>
<p>E um arquivo de deadlock file gerado pelo SMO aberto no SQL Server Management Studio, possuindo informações sobre os processos, os objetos em lock e a query que foi executada.</p>
<p><img title="Deadlock File" src="/blog/archive-media/ec533b48646aa703bf29.png" alt="Deadlock File" /></p>
<p>Assim terminamos os artigos sobre SMO, espero que tenham gostado de conhecer um pouco mais sobre esta feature.</p>