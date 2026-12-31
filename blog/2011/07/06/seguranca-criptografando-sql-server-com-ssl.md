> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Para aqueles que ficaram meio que ‘sem chão’ quando viram que com um Sniffer é possível obter informações dos dados que transitam entre as aplicações clientes e SQL Server na rede (<a title="Um sniffer na comunicação do SQL Server" href="https://sqlfromhell.wordpress.com/2011/07/01/seguranca-um-sniffer-na-comunicacao-do-sql-server/" target="_blank" rel="noopener noreferrer">ver artigo sobre sniffer no SQL Server</a>), vou apresentar a solução.</p>
<p>A solução que trabalharemos é semelhante à utilização do SSL para comunicação HTTP (HTTPS), mas sobre o protocolo TDS.</p>
<p>Com o SDK da .NET Framework, criaremos um certificado por meio do makecert via prompt de comando:</p>
<pre class="brush: powershell; notranslate">#Caso estiver com um Windows x64:
cd C:\Program Files (x86)\Microsoft SDKs\Windows\v7.0A\Bin

#Caso estiver com um Windows x86:
cd C:\Program Files\Microsoft SDKs\Windows\v7.0A\Bin

#Criando o certificado:
makecert -r -pe -n "CN=NomeDoComputador" -b 01/01/2000 -e 01/01/2036 -eku 1.3.6.1.5.5.7.3.1 -ss my -sr localMachine -sky exchange -sp "Microsoft RSA SChannel Cryptographic Provider" -sy 12</pre>
<p><img src="/blog/archive-media/c3dd82a41bf3e7a5902b.png" alt="" /></p>
<p>Abrimos o Microsoft Management Console (mmc):</p>
<p><img src="/blog/archive-media/9d46360738d07ca199ec.png" alt="" /></p>
<p>Em “File\Add or Remove Snap-ins…”, adicionamos o Snap-in de certificados:</p>
<p><img src="/blog/archive-media/ebaa1da9d59326b19c68.png" alt="" /></p>
<p>Informamos que gerenciaremos os certificados da conta do computador:</p>
<p><img src="/blog/archive-media/b3690a832ae66fb759cc.png" alt="" /></p>
<p>E no caminho “Personal\Certificates”, encontramos o certificado que acabamos de criar:</p>
<p><img src="/blog/archive-media/9de3ea9f309ae3877e8b.png" alt="" /></p>
<p>Por fim, copiamos o certificado para o caminho “Trusted Root Certification Authorities\Certificates”:</p>
<p><img src="/blog/archive-media/8a4f48ef414f19b7cdf7.png" alt="" /></p>
<p>Em seguida, pelo SQL Server Configuration Manager (SSCM), acessamos as propriedades da configuração de rede da nossa instância do SQL Server:</p>
<p><img src="/blog/archive-media/0adf807a3694c4e49eac.png" alt="" /></p>
<p>Exigimos que a comunicação entre os clientes e o SQL Server seja criptografada:</p>
<p><img src="/blog/archive-media/92db95f3096cfc3d4eb5.png" alt="" /></p>
<p>E selecionamos o nosso certificado:</p>
<p><img src="/blog/archive-media/d124c902b1cdb771d6dd.png" alt="" /></p>
<p>Depois de reiniciarmos o SQL Server, com o Microsoft Network Monitor 3.4, onde anteriormente tínhamos a comunicação pelo protocolo TDS, agora teremos somente comunicação criptografada TLS:</p>
<p><img loading="lazy" src="/blog/archive-media/035a2cfacfa967ad42bf.png" alt="" width="618" height="326" /></p>
<p><strong>Referências:</strong></p>
<p>Configuring Certificate for Use by SSL<br />
<a href="http://msdn.microsoft.com/en-us/library/ms186362.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms186362.aspx</a></p>