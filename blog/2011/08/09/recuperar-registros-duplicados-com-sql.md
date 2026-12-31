> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas, como a memória falha algumas vezes, ontem me deparei com uma consulta simples, mas demorei um pouco para lembrar como “identificar somente os registros com determinado valor duplicados com SQL”, assim preparei um artigo rápido para exemplificar um cenário e as soluções.</p>
<p>Para termos um problema para tratar, criarei um cenário com uma tabela e vários registros com Ids duplicados:</p>
<p><img src="/blog/archive-media/dc6fe3745b837ffe95f5.png" alt="" /></p>
<p>Para recuperar uma relação somente dos Ids sem contar os duplicados, podemos utilizar um DISTINCT ou um GROUP BY:</p>
<p><img src="/blog/archive-media/513a1b4dc379d36bf9a0.png" alt="" /></p>
<p>Com a ajuda da função COUNT, podemos identificar o número de ocorrências de cada Id:</p>
<p><img src="/blog/archive-media/28b7cdfb160109f0d36a.png" alt="" /></p>
<p>E com a clausula HAVING, podemos filtrar os Ids por número de ocorrências:</p>
<p><img src="/blog/archive-media/e96208494f480c224a22.png" alt="" /></p>
<p>Por fim, com um condicional IN, identificamos os registros com Ids duplicados ou que somente ocorrem uma vez:</p>
<p><img src="/blog/archive-media/faf1340fc528ccf7f3f8.png" alt="" /></p>
<p>De mesma forma que utilizamos a função COUNT neste cenário, podemos utilizar outras funções de agregação para estabelecer filtros na clausula HAVING.</p>