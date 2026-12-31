> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Em ambientes de desenvolvimento, testes e implantação de sistemas é comum o banco de dados sofrer grandes alterações, importações de dados massivas, exclusões de grande porcentagem de dados e transações com milhares de operações que aumentam o arquivo de log do banco de dados consideravelmente.</p>
<p>Uma saída no SQL Server para estes ambientes que não precisam de backups, é utilizar bancos de dados no modo de recuperação simples (recovery model, simple), onde o arquivo de log do banco de dados (*.ldf) somente será utilizado para gerenciar as transações correntes (e operações de replicação), diminuindo bastante a necessidade de espaço no HD.</p>
<p>Então, nas propriedades do “bando” de dados, aba “Options”, temos a propriedade “Recovery Model”, onde alteramos para Simple e damos OK!</p>
<p><img loading="lazy" src="/blog/archive-media/a12293a4aa3d5fc681c8.jpg" alt="" width="500" height="139" /></p>
<p>É só isso? Sim!</p>
<p>Mas se você possui um arquivo de log que já esta ocupando muito espaço em disco, não seria interessante diminuir um pouco ele? Então após aplicar o modo de recuperação simples, vá na aba “Files” altere o “Initial Size (MB)” para um valor que você considere adequado para seu banco de dados e dê OK!</p>
<p><img loading="lazy" src="/blog/archive-media/31308c4e780d6388a64b.jpg" alt="" width="500" height="176" /></p>
<p>Mas algumas vezes só alterar esta propriedade não ajuda muito…</p>
<p><img loading="lazy" src="/blog/archive-media/70ca70f4366156657f32.jpg" alt="" width="500" height="174" /></p>
<p>Então, nas “Tasks”, temos a opção “Shrink”, “Files”:</p>
<p><img loading="lazy" src="/blog/archive-media/f692c2db431daf637ea0.jpg" alt="" width="171" height="304" /><img loading="lazy" src="/blog/archive-media/a5c4d328900c3f3d468c.jpg" alt="" width="252" height="346" /><img loading="lazy" src="/blog/archive-media/958db08fad777d73e581.jpg" alt="" width="123" height="48" /></p>
<p>Neste nova janela, escolha a propriedade “File type” “Log” e dê OK:</p>
<p><img loading="lazy" src="/blog/archive-media/ad548aebec9005512609.jpg" alt="" width="500" height="449" /></p>
<p>Pronto, agora você tem um banco de dados com log reduzido.</p>
<p>Obs.: Até mesmo em ambientes de desenvolvimento não recomendo realizar shrink de qualquer outro tipo de arquivo que não seja o de log, então somente utilize shrink em arquivos de dados se realmente for necessário (ex.: exclusão de tabelas gigantes), pois shrink em arquivos de dados pode afetar consideravelmente o desempenho do banco de dados, por fragmentar de índices e arquivos de dados, e também no caso do arquivo de log, gerar processamento desnecessário para alocar mais espaço em disco em futuras operações.</p>