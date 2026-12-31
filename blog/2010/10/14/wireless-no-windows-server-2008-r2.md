> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Após montar um servidor com Windows Server 2008 R2, me deparei com um pequeno problema… Onde estava a bendita placa de rede? A solução mais rápida naquele momento foi espetar um wireless USB e continuar com o trabalho… Mas outro problema surgiu com o fato do Windows Server 2008 R2 não ter como padrão suporte à rede wireless… E assim nasceu este post!</p>
<p>Como habilitar este suporte a rede wireless no Windows Server 2008 R2?</p>
<p>1. No “Server Manager”, clique na opção “Features”, em seguida “Add Features”:</p>
<p><img src="/blog/archive-media/982e477f2526b72d069a.png" alt="" /></p>
<p>2. No “Add Features Wizard”, habilite a feature “Wireless LAN Service”:</p>
<p><img src="/blog/archive-media/152db6dfdb0774c7e28b.png" alt="" /></p>
<p>3. Continue a instalação desta feature:</p>
<p><img src="/blog/archive-media/cbdc8a9dec2fe64ebfeb.png" alt="" /><img src="/blog/archive-media/dbd27bd3879c77cc55a7.png" alt="" /></p>
<p>4. E após concluir a instalação da feature e do drive da placa de rede ou USB wireless, o processo estará concluído. Agora só escolher a rede que você deseja se conectar:</p>
<p><img src="/blog/archive-media/2ebfd57a89538a9419b8.png" alt="" /></p>
<p>Mas não recomendo permanecer com Wireless em servidores, principalmente pela lentidão da rede wireless e da facilidade de perder sinal (e pela facilidade também de roubar informações deste canal de transmissão não muito seguro).</p>