> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><em>Antes de publicar os artigos sobre eventos com SMO (Trace e Events) que serão os temas a serem trabalhados nas próximas semanas, identifiquei a necessidade de mostrar o funcionamento do SQL Server Profiler, antes que alguém tente criar um SQL Server Profiler com o SMO.</em></p>
<p>O SQL Server Profiler é uma ferramenta normalmente utilizada por DBAs para identificar consultas lentas, diagnosticar problemas com deadlock e desempenho, e gerar cargas de consultas com o Database Engine Tuning Advisor.</p>
<p>Caso você nunca tenha falado de SQL Server Profiler, fique tranquilo, só pense que ele permite capturar eventos do SQL Server, como no caso, execução de consultas e procedures.</p>
<p>Para um exemplo bem simples, vamos executar o “Performance Tools\SQL Server Profiler”:</p>
<p><img src="/blog/archive-media/a8e0be87af83949eab6d.png" alt="" /></p>
<p>Ir em “File/New Trace…”:</p>
<p><img src="/blog/archive-media/3614a5781d832d5f987e.png" alt="" /></p>
<p>Conectar a um servidor SQL Server:</p>
<p><img src="/blog/archive-media/6a74f2f1f8b504d9391d.png" alt="" /></p>
<p>E vamos nos deparar com a seguinte tela:</p>
<p><img src="/blog/archive-media/ddceadd1f2c836be5bf8.png" alt="" /></p>
<p>Especifique nesta tela um nome para seu Trace e o template a ser utilizado, no meu caso, o <a name="OLE_LINK1"></a>“TSQL_Duration”:</p>
<p><img src="/blog/archive-media/60ec986883f79b8cda90.png" alt="" /></p>
<p>E você também pode definir um arquivo ou tabela para salvar o trace, exemplo:</p>
<p><img src="/blog/archive-media/bfae1f5196be31249f12.png" alt="" /></p>
<p>Na aba “Events Selecion”, será possível definir filtros dos eventos a serem monitorados, assim como adicionar/remover eventos e especificar os dados a serem capturados de cada evento:</p>
<p><img src="/blog/archive-media/313fa0e94780d14dac34.png" alt="" /></p>
<p>Prosseguindo com o botão “Run”, será possível ver em tempo real o que esta sendo executado no SQL Server e o tempo de execução de cada evento:</p>
<p><img src="/blog/archive-media/cf5542a63d925c49284e.png" alt="" /></p>
<p>Ferramenta interessante, não? Então após se divertir com ela e conhecer um pouco mais de cada template, procure aprender como utilizar filtros e ordenação, criar seus próprios templates, assim como identificar recursos desta ferramenta para diagnosticar gargalos de desempenho e consultas lentas, e como trabalhar com ele junto com o Perfmon e o Database Engine Tuning Advisor.</p>
<p>Após utilizar o SQL Server Profiler, não se esqueça de parar o Trace, para não o deixar rodando sem necessidade no seu SQL Server.</p>