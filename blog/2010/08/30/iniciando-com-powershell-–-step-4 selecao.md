> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quando pensamos em estabelecer critérios para seleção de dados, precisamos definir por quais atributos/propriedades queremos trabalhar, no caso do PowerShell, assim como no SQL, podemos selecionar, condicionar e ordenar resultados, para tal, temos alguns comandos bem úteis.</p>
<p>Para selecionar, além dos já conhecidos Format-Table, Format-Wide e Format-List, também podemos utilizar “Select-Object” ou simplesmente “Select”:</p>
<p><img loading="lazy" title="Select-Object" src="/blog/archive-media/918c2937dac6d5f0da41.jpg" alt="Select-Object" width="500" height="101" /></p>
<p>E utilizar critérios semelhantes aos comandos TOP do T-SQL e LIMIT do MySQL.</p>
<p>Select -First:</p>
<p><img loading="lazy" title="Select-Object -First 5" src="/blog/archive-media/894de9cd6432372589f1.jpg" alt="Select-Object -First 5" width="500" height="123" /></p>
<p>Select -Skip, para situações como “recuperar os 5 primeiros que estão após os 5 primeiros”:</p>
<p><img loading="lazy" title="Select-Object -Skip 5 -First 5" src="/blog/archive-media/0eb1905c0e08eb6dfafe.jpg" alt="Select-Object -Skip 5 -First 5" width="500" height="123" /></p>
<p>Select –Last:</p>
<p><img loading="lazy" title="Select-Object -Last 5" src="/blog/archive-media/db2dd943e35ecd09ffe9.jpg" alt="Select-Object -Last 5" width="500" height="123" /></p>
<p>E para ordenação, Sort-Object ou “Sort”:</p>
<p><img loading="lazy" title="Sort-Object" src="/blog/archive-media/cc24e4105b2d33756fcf.jpg" alt="Sort-Object" width="500" height="123" /></p>
<p>E o “-desc” ou “-descending”, para inverter a ordem:</p>
<p><img loading="lazy" title="Sort-Object -desc" src="/blog/archive-media/e04f35d8cef4389445fb.jpg" alt="Sort-Object -desc" width="500" height="123" /></p>
<p>E para as condições, temos Where-Object ou simplesmente “Where”:</p>
<p><img loading="lazy" title="Where-Object" src="/blog/archive-media/80f1ccd227ccacecc579.jpg" alt="Where-Object" width="500" height="123" /></p>