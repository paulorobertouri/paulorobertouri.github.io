> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Como visto na semana passada, é possível <a title="Identificando consultas demoradas com o SQL Server Profiler" href="https://sqlfromhell.wordpress.com/2012/02/23/identificando-consultas-demoradas-com-o-sql-server-profiler/" target="_blank" rel="noopener noreferrer">utilizar o SQL Server Profiler para identificar as consultas</a> que são executadas em uma instancia do SQL Server, além de outros dados, como o tempo de execução, quem esta executando e etc…</p>
<p><strong>Mas seria possível automatizar este processo com SMO?</strong></p>
<p>A resposta a esta pergunta é “Sim”, mas para um primeiro exemplo, veremos como criar e exibir Traces com o SMO, e na próxima semana veremos como automatizar o processo de criação de um Trace para Tuning (ótimo para quem vai utilizar o Database Engine Tuning Advisor) gerando um arquivo de trace compatível com o SQL Server Profiler.</p>
<p>Então vamos ao exemplo!</p>
<p><strong>As DLLs responsáveis para a utilização das bibliotecas de trace são:</strong><br />
<em>Microsoft.SqlServer.ConnectionInfo.dll<br />
Microsoft.SqlServer.ConnectionInfoExtended.dll</em></p>
<p>Para este exemplo utilizei o Template Standard do SQL Server Profiler, mas é possível utilizar outros templates ou até mesmo criar novos templates pelo SQL Server Profiler.</p>
<p>E abaixo nosso código de utilização de trace:</p>
<pre class="brush: csharp; notranslate">using System;
using System.Threading;
using Microsoft.SqlServer.Management.Common;
using Microsoft.SqlServer.Management.Trace;

namespace DemoSmo
{
    static class DemoTrace1
    {
        private const string StandardFile =
            @"C:\Program Files (x86)\Microsoft SQL Server\100\Tools\Profiler\Templates\Microsoft SQL Server\100\Standard.tdf";

        public static void Run()
        {
            var conn = new SqlConnectionInfo { ServerName = @".\SQLEXPRESS" };

            // Criando o objeto TraceServer
            var traceReader = new TraceServer();

            // Iniciando a leitura do trace a partir do template Standard do SQL Server Profiler
            traceReader.InitializeAsReader(conn, StandardFile);

            // Criando uma Thread para a leitura do trace
            var ts =
                new Thread(
                    () =&gt;
                    {
                        while (traceReader.Read())
                        {
                            // Identificando o tipo de evento
                            var name = traceReader.GetValue(traceReader.GetOrdinal("EventClass"));

                            if (!name.Equals("SQL:BatchCompleted") &amp;&amp; !name.Equals("RPC:Completed")) continue;

                            // Identificando o SPID que esta executando o comando
                            var spid = traceReader.GetValue(traceReader.GetOrdinal("SPID"));

                            // Identificando informações do que é executado
                            var query = traceReader.GetValue(traceReader.GetOrdinal("TextData"));

                            // .. duração da execução
                            var duration = traceReader.GetValue(traceReader.GetOrdinal("Duration"));

                            Console.WriteLine("--SPID: {0} | Duration: {1}", spid, duration);

                            Console.WriteLine();

                            Console.WriteLine(query);

                            Console.WriteLine();
                        }
                    });

            // Iniciando a Thread
            ts.Start();

            // Esperando 30 segundos
            Thread.Sleep(30000);

            // Fechando o trace de leitura
            traceReader.Close();

            // Fechando a Thread
            ts.Join();
        }
    }
}
</pre>
<p>E por fim, o resultado da execução deste código:</p>
<p><img src="/blog/archive-media/8deb97331f310665a8aa.png" alt="" /></p>
<p><em>Desculpe para quem não “manja” de Thread no C#, mas não conheço maneira melhor de criar este exemplo sem Thread.</em></p>
<p><strong>Abaixo o artigo do Slavik Krassovsky, que utilizei para entender o funcionamento dos objetos de Trace do SMO:</strong><br />
<a href="http://technet.microsoft.com/en-US/library/ms345134.aspx" target="_blank" rel="noopener noreferrer">http://technet.microsoft.com/en-US/library/ms345134.aspx</a></p>