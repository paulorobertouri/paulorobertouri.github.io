> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas!</p>
<p>Já pensou em automatizar algum processo com PowerShell no SQL Server, mas não sabia como fazê-lo? Então vamos ao SQL Server Agent, um serviço do SQL Server que é utilizado basicamente para agendar rotinas, que além de rotinas T-SQL, também oferece suporte ao PowerShell.</p>
<p>Com o serviço do SQL Server Agent iniciado, configuraremos um novo Job:</p>
<p><img src="/blog/archive-media/5603c6cd2a1a14de16a9.png" alt="" /></p>
<p>Nesta tela, definimos nome e descrição do Job (nomes bem intuitivos, por favor):</p>
<p><img src="/blog/archive-media/437a62f3d79ddd05c57f.png" alt="" /></p>
<p>Prosseguimos para aba Steps, onde os passos a serem executados por seu Job serão configurados:</p>
<p><img src="/blog/archive-media/b53ba59db5fbe22354da.png" alt="" /></p>
<p>No caso, precisaremos de um novo Step do tipo PowerShell:</p>
<p><img src="/blog/archive-media/d03fde90aeb24d69b405.png" alt="" /></p>
<p>Na caixa de texto “Command”, coloque os comandos do PowerShell que serão executado, ou importe com o botão “Open…” um arquivo com estes comando.</p>
<p>Importante, os scripts executado pelo SQL Server Agent iniciam numa pasta do servidor (ex.: C:\), assim é altamente remendado informar com o comando “Set-Location” (“cd” ou “sl” também servem), o “path” onde serão executados seus comandos.</p>
<pre class="brush: powershell; notranslate">
cd SQLSERVER:\SQL\&lt;&lt;Nome do Servidor&gt;&gt;\&lt;&lt;Nome da Instância&gt;&gt;\Databases
dir |out-file 'c:\temp\dir.txt'
</pre>
<p><img src="/blog/archive-media/e254ccf00feb9d5f0ba5.png" alt="" /></p>
<p>Concluída a criação do Job, vamos executá-lo:</p>
<p><img src="/blog/archive-media/f9962c40d114671e2511.png" alt="" /></p>
<p>Acompanhando se tudo executou corretamente:</p>
<p><img src="/blog/archive-media/541ce13d2f3eddae0af1.png" alt="" /></p>
<p>E o resultado:</p>
<p><img src="/blog/archive-media/221eb422f871a9a58f6d.png" alt="" /></p>
<p>Caso deseje agendar seu Job, vá à aba Schedule e adicione um novo agendamento:</p>
<p><img src="/blog/archive-media/6ad8826d1a4c1255bf1a.png" alt="" /></p>
<p>Por exemplo, para executar este Job uma vez a cada hora:</p>
<p><img src="/blog/archive-media/b56d4b32644aecdc983f.png" alt="" /></p>
<p>Por fim, será possível acompanhar as execuções de seu Job com o “View History”:</p>
<p><img src="/blog/archive-media/205373f49095a1f4b26a.png" alt="" /></p>
<p>Onde haverá detalhamento de todos os passos executados:</p>
<p><img src="/blog/archive-media/2a2d0e198329e1fb5c1f.png" alt="" /></p>
<p>Terminado o terceiro passo de como utilizar o PowerShell no SQL Server!</p>
<p>Dúvidas e sugestões? Não se esqueçam de comentar!</p>