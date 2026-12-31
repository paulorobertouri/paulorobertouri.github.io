> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Não sou o cara do PowerShell como o <a href="http://laertejuniordba.spaces.live.com/blog/" target="_blank" rel="noopener noreferrer">MVP Laerte</a>, mas gostaria de compartilhar alguns passos para que você também possa utilizar este recurso no seu dia-a-dia. O objetivo deste primeiro passo é utilizar PowerShell para trabalhar com os serviços do Windows.</p>
<p>Para iniciarmos, vamos executar o “powershell.exe” como administrador:</p>
<p><img loading="lazy" src="/blog/archive-media/75c598f44113ba57b040.jpg" alt="" width="240" height="73" /><br />
<img loading="lazy" src="/blog/archive-media/c561aaf320ef15d6ee1d.jpg" alt="" width="240" height="130" /></p>
<p>E como resultado teremos a seguinte tela, normalmente num tom de azul ou preto:</p>
<p><img loading="lazy" src="/blog/archive-media/36d03f16541e2dd8f97d.jpg" alt="" width="500" height="213" /></p>
<p>Calma ai! Você não entrou no DOS por acidente, só o PowerShell funciona “parecido” com o DOS, mas como “muito^n” mais recursos, pois até comandos “dir”, “cd” e “cls” estão presentes nesta ferramenta.</p>
<p>O primeiro comando que iremos utilizar será o <strong>Get-Service</strong>, que retorna a relação dos serviços que temos no computador.</p>
<p><img loading="lazy" src="/blog/archive-media/3441475cc1435b019fd7.jpg" alt="" width="500" height="152" /></p>
<p><img loading="lazy" src="/blog/archive-media/26ea25f28fb78e3cb09b.jpg" alt="" width="500" height="172" /></p>
<p>Para filtrar esta relação, utilizaremos o seguinte comando:</p>
<pre class="brush: powershell; notranslate">Get-Service *SQL* </pre>
<p><img loading="lazy" src="/blog/archive-media/0edc3d83c41fa72954cf.jpg" alt="" width="500" height="278" /></p>
<p>Ou para os fãs de clausulas WHERE e LIKE:</p>
<pre class="brush: powershell; notranslate">Get-Service | Where {$_.Name -like '*SQL*'} </pre>
<p>Agora identifique o serviço que você deseja iniciar e execute o comando Start-Service seguido do nome do serviço, exemplo:</p>
<pre class="brush: powershell; notranslate">Start-Service MSSQLSERVER </pre>
<p>E o comando Stop-Service para parar o serviço.</p>
<pre class="brush: powershell; notranslate">Stop-Service MSSQLSERVER </pre>
<p>Como você recebeu o seguinte erro ao tentar parar o SQL Server?<br />
<img loading="lazy" src="/blog/archive-media/ef8d861753aaa84a7ad2.jpg" alt="" width="500" height="156" /></p>
<p>Ok, você terá que parar os serviços dependentes do SQL Server ou forçar o serviço parar.</p>
<p>Como assim forçar o serviço parar? Da seguinte forma:</p>
<pre class="brush: powershell; notranslate">Stop-Service MSSQLSERVER -Force </pre>
<p><img loading="lazy" src="/blog/archive-media/db5265ac162d564732e9.jpg" alt="" width="500" height="112" /></p>
<p>Mas você pode utilizar outros caminhos para iniciar e parar os serviços, exemplo:</p>
<pre class="brush: powershell; notranslate"># Parar o serviço MSSQLSERVER
Get-Service | Where {$_.Name -eq 'MSSQLSERVER'} | Foreach {$_.Stop()}

# Verificar o estado do serviço MSSQLSERVER
Get-Service | Where {$_.Name -eq 'MSSQLSERVER'}

# Ou
Get-Service MSSQLSERVER

# Iniciar o serviço MSSQLSERVER
Get-Service | Where {$_.Name -eq 'MSSQLSERVER'} | Foreach {$_.Start()} </pre>
<p>Agradecimentos ao <a href="http://laertejuniordba.spaces.live.com/blog/" target="_blank" rel="noopener noreferrer">MVP Laerte</a> pelos artigos que me incentivaram a conhecer o potencial deste recurso no ambiente de infra-estrutura e banco de dados.</p>