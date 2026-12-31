> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma dica muito boa que me foi dada pelo <a href="http://amgava.wordpress.com" target="_blank" rel="noopener noreferrer">André Gava</a> há alguns anos, foi como habilitar a funcionalidade de compartilhar o clipboard (responsável pelo CTRL+C/CTRL+V) e também drives da máquina local com servidores em acesso remoto (Terminal Service, Remote Desktop Connection, mstsc), evitando a necessidade FTP em cenários simples.</p>
<p>Visto que é possível que algumas pessoas não saibam como fazer isso, elaborei abaixo um tutorial simples.</p>
<p>Para permitir o compartilhamento do clipboard, bastará marcar a seguinte caixa Clipboard nas configurações do Remote Desktop Connection/Local Resources:</p>
<p><img src="/blog/archive-media/5a1c6c698dde97dba0c7.png" alt="" /></p>
<p>Para a questão dos drives (drivers?), clicando no botão “More…” desta mesma aba,</p>
<p><img src="/blog/archive-media/7bb3628e4c893c45dc61.png" alt="" /></p>
<p>Será possível selecionar quais drives serão compartilhados:</p>
<p><img src="/blog/archive-media/e6f6d0530fedb1c55838.png" alt="" /></p>
<p>E quando você se logar no servidor, será possível transferir arquivos de uma forma mais amigável, exemplo:</p>
<p><img src="/blog/archive-media/f85e6d3ddb4ea50d4a43.png" alt="" /></p>
<p>Em relação ao fato do clipboard não funcionar algumas vezes, é possível encontrar informação junto ao blog do time de Remote Desktop Services (Terminal Services) Team Blog:</p>
<p><a href="http://blogs.msdn.com/b/rds/archive/2006/11/16/why-does-my-shared-clipboard-not-work-part-1.aspx">http://blogs.msdn.com/b/rds/archive/2006/11/16/why-does-my-shared-clipboard-not-work-part-1.aspx</a></p>