> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Depois de alguns artigos de introdução ao PowerShell, vamos ao cenário de interesse dos DBAs, “como utilizar PowerShell no SQL Server”.</p>
<p>Há algum tempo atrás, me questionava o que era aquele tal de “Start PowerShell” do SQL Server Management Studio (SSMS), e graças aos artigos no <strong>Simple-Talk</strong> do <a href="http://www.simple-talk.com/author/laerte-junior" target="_blank" rel="noopener noreferrer">Laerte</a> e ao livro <strong>SQL Server 2008 Administration with Windows PowerShell</strong> do <a href="http://www.amazon.com/Microsoft-Administration-Windows-PowerShell-Programmer/dp/0470477288" target="_blank" rel="noopener noreferrer">Ananthakumar Muthusamy e Yan Pan</a> pela editora Wrox, pude conhecer este recurso que pode salvar a vida de muitos DBAs (e também os caras de infraestrutura e desenvolvimento).</p>
<p>O primeiro passo é conhecer o básico de comandos PowerShell oriundos do DOS (como o “dir”, “cd”) e se arriscar no SSMS, clicando sobre “Start PowerShell” de alguma instância do SQL Server que você tiver em seu ambiente.</p>
<p><img src="/blog/archive-media/9aa43de98bed3e8ba599.png" alt="" /></p>
<p>E você se deparará com um prompt de comando semelhante ao debaixo:</p>
<p><img src="/blog/archive-media/94e1075e71e3d28a283e.png" alt="" /></p>
<p>Execute o seu primeiro comando “dir”, veja os objetos que você poderá manipular.</p>
<p><img src="/blog/archive-media/0a5f3a770623396a64da.png" alt="" /></p>
<p>Como bom DBA, execute “cd Databases”, em seguida “dir”, para relacionar todos os bancos de dados de sua instância.</p>
<p><img src="/blog/archive-media/5ff724434e3e391faab1.png" alt="" /></p>
<p>Também é possível retornar somente um banco de dados através o comando “Get-Item NomeDoBanco”, exemplo:</p>
<p><img src="/blog/archive-media/713fa66210cded35c6df.png" alt="" /></p>
<p>Para um comando mais complexo, execute:</p>
<pre class="brush: powershell; notranslate">Get-Item master | % {$_.Script()} |out-file "c:\temp\master.sql"</pre>
<p>Este comando relacionará o banco de dados master, executará para cada item relacionado o método Script, e colocará a saída deste comando no arquivo “c:\temp\master.sql”:</p>
<p><img src="/blog/archive-media/2ad31a2b23908ddd619a.png" alt="" /></p>
<p>Após executado, na pasta C:\temp você encontrará o script de criação do banco de dados “master”:</p>
<p><img src="/blog/archive-media/ca0ecf3a24215fa58a71.png" alt="" /></p>
<p>Quer algo mais simples?</p>
<p><img src="/blog/archive-media/53ced4b7f63dec970fc1.png" alt="" /></p>
<p>Se você achou complicado, não se preocupe vai piorar nos próximos artigos!</p>
<p>Para uma introdução ao PowerShell, recomendo a leitura dos artigos anteriores sobre o assunto:</p>
<p><a title="Permanent link to Iniciando com PowerShell – Step 1" href="https://sqlfromhell.wordpress.com/2010/08/08/powershell-step-1/" target="_blank" rel="noopener noreferrer">Iniciando com PowerShell – Step 1</a></p>
<p><a title="Permanent link to Iniciando com PowerShell – Step 2" href="https://sqlfromhell.wordpress.com/2010/08/16/iniciando-com-powershell-step-2/" target="_blank" rel="noopener noreferrer">Iniciando com PowerShell – Step 2</a></p>
<p><a title="Permanent link to Iniciando com PowerShell – Step 3: Output" href="https://sqlfromhell.wordpress.com/2010/08/23/iniciando-com-powershell-step-3-output/" target="_blank" rel="noopener noreferrer">Iniciando com PowerShell – Step 3: Output</a></p>
<p><a title="Permanent link to Iniciando com PowerShell – Step 4: Seleção" href="https://sqlfromhell.wordpress.com/2010/08/30/iniciando-com-powershell-%e2%80%93-step-4%c2%a0selecao/" target="_blank" rel="noopener noreferrer">Iniciando com PowerShell – Step 4: Seleção</a></p>
<p><a title="Permanent link to Iniciando com PowerShell – Step 5: Condições" href="https://sqlfromhell.wordpress.com/2010/09/14/iniciando-com-powershell-step-5-condies/" target="_blank" rel="noopener noreferrer">Iniciando com PowerShell – Step 5: Condições</a></p>
<p>E para algo mais avançado, veja os artigos do Laerte no Simple-Talk:</p>
<p><a href="http://www.simple-talk.com/author/laerte-junior" target="_blank" rel="noopener noreferrer">http://www.simple-talk.com/author/laerte-junior</a></p>