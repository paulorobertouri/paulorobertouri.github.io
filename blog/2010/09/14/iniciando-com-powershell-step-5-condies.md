> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quando trabalhamos com um simples Where no PowerShell temos que conhecer como funciona as comparações de valores nesta ferramenta, para isso vale a pena conferir a Microsoft TechNet Library (<a href="http://technet.microsoft.com/en-us/library/ee177028.aspx" target="_blank" rel="noopener noreferrer">http://technet.microsoft.com/en-us/library/ee177028.aspx</a>)</p>
<p><img loading="lazy" title="PowerShell | Portugue | SQL | English" src="/blog/archive-media/85ac4360e0d83c62c3a7.png" alt="PowerShell | Português | SQL | English" width="484" height="245" /></p>
<p>Para o que seria em T-SQL:</p>
<pre class="brush: sql; notranslate">SELECT TOP 5 * FROM Get-Service WHERE Name LIKE 'SQL%' </pre>
<p>Seria em PowerShell:</p>
<pre class="brush: powershell; notranslate">Get-Service | Where {$_.Name -like 'SQL*'} | Select –First 5 </pre>
<p><img loading="lazy" title="Get-Service | Where {$_.Name -like 'SQL*'} | Select –First 5" src="/blog/archive-media/ad5310e5352faaaefaaa.jpg" alt="Get-Service | Where {$_.Name -like 'SQL*'} | Select –First 5" width="500" height="123" /></p>
<p>E por fim, utilizando AND e OR:</p>
<pre class="brush: powershell; notranslate">Get-Service |
Where {$_.Name -like "SQL*" -and $_.Status -eq "Running"} |
Select -First 5 </pre>
<p><img loading="lazy" title="AND" src="/blog/archive-media/de5fad54f0e77d95493a.jpg" alt="AND" width="500" height="123" /></p>
<pre class="brush: powershell; notranslate">Get-Service |
Where {$_.Name -like "SQLBrowser" -or $_.Name -eq "SQLWriter"} |
Select -First 5 </pre>
<p><img loading="lazy" title="OR" src="/blog/archive-media/4d156ecf4606cef8e20f.jpg" alt="OR" width="500" height="123" /></p>
<p>Também existem outros operadores que não relacionei neste post (ex.: “-match”, “-contains”…).</p>
<p>Nos próximos posts sobre PowerShell, vou tratar questões mais voltadas à elaboração de scripts (como variáveis, estruturas de controle e bibliotecas), para depois começarmos uma nova série voltada a PowerShell + SQL Server.</p>