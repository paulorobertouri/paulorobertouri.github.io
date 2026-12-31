> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Fiquei um tanto curioso sobre como a HP e a DELL criam configuram seus próprios papeis de parede para o logon do Windows 7, e procurando na internet encontrei um artigo que descreve como fazer isso (<a href="http://www.thomy.com.br/blog/off/mudando-tela-de-login-no-windows-7" target="_blank" rel="noopener noreferrer">http://www.thomy.com.br/blog/off/mudando-tela-de-login-no-windows-7</a>), mas não teria graça de fazer uma alteração no registro do Windows sem utilizar PowerShell, assim realizei o seguinte procedimento:</p>
<p>Executei o PowerShell como Administrador e utilizei a seguinte linha de comando para me direcionar para o caminho descrito no artigo:</p>
<p><em>Set-Location HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\Background</em></p>
<p><img loading="lazy" title="Set-Location HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\Background" src="/blog/archive-media/f57d991538404a2510dd.jpg" alt="Set-Location HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\Background" width="500" height="115" /></p>
<p>Verifiquei as propriedades a chave de registro corrente por meio do seguinte commando:</p>
<p><em>Get-ItemProperty -path .</em></p>
<p><img loading="lazy" title="Get-ItemProperty -path ." src="/blog/archive-media/04e293eb7dd27aca8304.jpg" alt="Get-ItemProperty -path ." width="500" height="115" /></p>
<p>E alterei o valor da propriedade OEMBackground com outro comando:</p>
<p><em>Set-ItemProperty -path . -name OEMBackground -value 1</em></p>
<p><img loading="lazy" title="Set-ItemProperty -path . -name OEMBackground -value 1" src="/blog/archive-media/9ece722dc3c3cbc14f83.jpg" alt="Set-ItemProperty -path . -name OEMBackground -value 1" width="500" height="115" /></p>
<p>Por fim, validei se foi alterado corretamente:</p>
<p><em>Get-ItemProperty -path .</em></p>
<p><img loading="lazy" title="Get-ItemProperty -path ." src="/blog/archive-media/e6a266e203c3116f324f.jpg" alt="Get-ItemProperty -path ." width="500" height="115" /></p>
<p>E criei a pasta onde ficará o papel de parede do logon do Windows e imagem do meu papel de parede (manualmente, é claro):</p>
<p>Pasta: “C:\Windows\System32\oobe\info\backgrounds”<br />
Imagem: “backgroundDefault.jpg”</p>
<p><img loading="lazy" title="C:\Windows\System32\oobe\info\backgrounds" src="/blog/archive-media/41d86f706e9832aa1d43.jpg" alt="C:\Windows\System32\oobe\info\backgrounds" width="500" height="312" /></p>
<p>Infelizmente, não consegui dar print screen da tela de logon, mas mesmo assim o resultado foi um sucesso.</p>