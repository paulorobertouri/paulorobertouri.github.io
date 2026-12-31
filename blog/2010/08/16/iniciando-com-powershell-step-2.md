> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Visto que uma das idéias do PowerShell é a facilidade de criar scripts e executá-los posteriormente, para demonstrar este recurso utilizarei do <strong>Windows PowerShell ISE</strong>, que é uma ferramenta muito útil para editar e executar scripts.</p>
<p><img loading="lazy" src="/blog/archive-media/bc4355daf4cec7677bd2.jpg" alt="" width="257" height="64" /></p>
<p>Esta ferramenta possui uma interface bem descomplicada:</p>
<p><img loading="lazy" src="/blog/archive-media/8c598899f89bfa5e3496.jpg" alt="" width="292" height="250" /></p>
<p>Podemos executar comandos diretamente na área prompt ou executar scripts que estamos editando apertando o botão assinalado, e acompanhar a execução na área resultados.</p>
<p><img loading="lazy" src="/blog/archive-media/8e65a4fe6c252b0ea45a.jpg" alt="" width="298" height="326" /></p>
<p>Quando você já tiver desenvolvido seu script e desejar executá-lo novamente, você pode abrir o PowerShell e informar onde o script esta localizado no seu computador, mas isso pode apresentar problemas por políticas de execução, exemplo:</p>
<p><img loading="lazy" src="/blog/archive-media/9d6dd04ea652f6f40b78.jpg" alt="" width="500" height="130" /></p>
<p>Para isso execute o comando abaixo e ‘Y’ (Yes), pra eliminar a restrição a scripts:</p>
<pre class="brush: powershell; notranslate">Set-ExecutionPolicy RemoteSigned</pre>
<p>E por fim, execute novamente seu script:</p>
<p><img loading="lazy" src="/blog/archive-media/0de65d8947db6ab4ed81.jpg" alt="" width="500" height="145" /></p>