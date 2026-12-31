> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma pergunta comum para quem quer utilizar o tradicional prompt do PowerShell (PowerShell.exe) ou Windows PowerShell ISE (PowerShell_ISE.exe) para codificar seus scripts, é “como executar os mesmos comandos e navegar pelas instâncias igual ao PowerShell que acompanham o SQL Server (SQLPS.exe)”?</p>
<p>Se você possui o SQL Server Management Studio (SSMS) será simples, abra o prompt do PowerShell e execute o seguinte comando, para ter a relação de “Snap-in”s disponíveis:</p>
<pre class="brush: powershell; notranslate">
Get-PSSnapin -registered | Where {$_.Name -like 'SQL*'} | Select Name
</pre>
<p><img src="/blog/archive-media/20c40fe5fffb63be33e8.png" alt="" /></p>
<p>No meu cenário, adicionarei os “Snap-in”s do SQL Server 2008 (versão ‘100’ ou melhor 10.0), com os seguintes comandos:</p>
<pre class="brush: powershell; notranslate">
Add-PSSnapin SqlServerCmdletSnapin100
Add-PSSnapin SqlServerProviderSnapin100
</pre>
<p>Adicionados os “Snap-in”s , com o comando Get-PSDrive será possível encontrar um novo drive para se ‘navegar’ com o PowerShell:</p>
<p><img src="/blog/archive-media/be37d5773306856dc119.png" alt="" /></p>
<p>Agora vamos à nossa instância do SQL Server, com seguinte comando:</p>
<pre class="brush: powershell; notranslate">
cd SQLSERVER:\SQL\&lt;&lt;NomeDoServidor&gt;&gt;\&lt;&lt;NomeDaInstância&gt;&gt;
</pre>
<p><img src="/blog/archive-media/f2028e75be34aa4a4f64.png" alt="" /></p>
<p>Agora estamos no mesmo caminho do <a title="PowerShell no SQL Server – Step 1" href="https://sqlfromhell.wordpress.com/2011/01/13/powershell-sql-server/" target="_blank" rel="noopener noreferrer">primeiro artigo</a>.</p>
<p><strong>Referências:<br />
</strong><a href="http://blogs.msdn.com/b/mwories/archive/2008/06/14/sql2008_5f00_powershell.aspx" target="_blank" rel="noopener noreferrer">http://blogs.msdn.com/b/mwories/archive/2008/06/14/sql2008_5f00_powershell.aspx</a></p>