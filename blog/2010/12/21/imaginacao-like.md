> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>O que Joãozinho faz quando ele não quer usar o IN e tem uma imaginação bem fértil para usar LIKE?</p>
<p>Ele torna um simples IN:</p>
<pre class="brush: sql; notranslate">
SELECT * FROM Clientes
WHERE Codigo IN (12, 34, 19)
</pre>
<p>Em um LIKE “bem” elaborado:</p>
<pre class="brush: sql; notranslate">
SELECT * FROM Clientes
WHERE ' 12, 34, 19,' LIKE '% ' + CAST(Codigo AS VARCHAR) + ',%'
</pre>
<p>Agora que Joãozinho esta feliz, vamos ver o plano de execução?</p>
<p><img loading="lazy" src="/blog/archive-media/e166e167860d852ee204.png" alt="" width="655" height="260" /></p>
<p>Como Joãozinho conseguiu transformar um simples “clustered index seek” em um “clustered index scan” com custo aproximadamente 99x maior que a consulta com IN, digamos que esta na hora do Joãozinho parar de inventar moda… 🙂</p>