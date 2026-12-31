> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nas situações que a função CONTAINS retorna muitos registros, como filtrar estes registros por importância? Para responder esta pergunta, temos a função tabular CONTAINSTABLE, que permite recuperar informações sobre importância do critério de seleção sob os registros recuperados.</p>
<p>A função CONTAINSTABLE utiliza da seguinte sintaxe:</p>
<p><em>CONTAINSTABLE(Tabela, Colunas, ‘TextoPesquisado’)</em></p>
<p>E o seu resultado não diferencia da função CONTAINS:</p>
<p><img src="/blog/archive-media/58fa459244e821258ba2.png" alt="" /></p>
<p>Mas como estamos com uma função tabular em mãos, mais informações podem ser obtidas, no caso as colunas KEY e RANK.</p>
<p><img src="/blog/archive-media/11a4532aba0ce4c5969d.png" alt="" /></p>
<p>A coluna KEY é o valor do índice único que mapeamos na criação do catálogo, no caso a chave primária da tabela:</p>
<p><img src="/blog/archive-media/e910b51bd2533d14fe7c.png" alt="" /></p>
<p>E temos a coluna RANK, que informa a importância do termo da pesquisa no resultado, onde, quanto maior a importância, maior o valor retornado.</p>
<p><img src="/blog/archive-media/9df44c48205db57cbb4d.png" alt="" /></p>
<p>Para melhorar a percepção da coluna RANK, o prefixo ISABOUT/WEIGHT permitirá estabelecer “pesos” de 0 a 1 para cada palavra encontrada, conforme o exemplo, onde “Texto” é mais importante que a palavra “Modelo” no critério de seleção:</p>
<p><img src="/blog/archive-media/0bd80caa6b046556692e.png" alt="" /></p>
<p>Mas, se quero só recuperar alguns registros deste critério de seleção vou ter que utilizar um TOP/ORDER BY?</p>
<p><img src="/blog/archive-media/e0a2f8022718ca587701.png" alt="" /></p>
<p>Ao invés do TOP/ORDER utilize a própria função CONTAINSTABLE:</p>
<p><img src="/blog/archive-media/c098a2577376a86dd7d5.png" alt="" /></p>
<p>Concluído mais um artigo sobre Full-Text Search, espero que tenham gostado!</p>