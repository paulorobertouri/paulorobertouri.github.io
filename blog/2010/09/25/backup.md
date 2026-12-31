> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Normalmente eu evitava falar sobre a parte administrativa do SQL Server, visto eu na minha “inocência” considerava natural que bancos de dados em ambiente de produção tinham rotinas de manutenção e nestas rotinas, atividades regulares de backups. Mas o que julgo ser natural é diversas vezes desconsiderado e só lembrado quando a recuperação dos dados se torna irreversível (uma das situações conhecidas como “<strong><a href="http://www.sqlservercentral.com/blogs/sqlinthewild/archive/2010/06/15/dba-hell.aspx" target="_blank" rel="noopener noreferrer">DBA HELL</a></strong>”).</p>
<p>Para ninguém dizer que backup é difícil, vamos realizar “manualmente” um backup e seguida demonstrar como restaurar este backup.</p>
<p>No SQL Server Management Studio, escolhemos um banco de dados qualquer:</p>
<p><img loading="lazy" src="/blog/archive-media/70b7bf809d20e9061e11.jpg" alt="" width="331" height="246" /></p>
<p>Clicamos com o botão direito sobre o banco de dados, e em “Tasks” escolhemos o item “Back Up…”:</p>
<p><img loading="lazy" src="/blog/archive-media/2781b35e43d792ec5710.jpg" alt="" width="170" height="304" /><img loading="lazy" src="/blog/archive-media/e47c9f0400396027436d.jpg" alt="" width="250" height="346" /></p>
<p>Na nova janela que irá aparecer, adicionaremos os destinos para o nosso backup, clicando no botão “Add”:</p>
<p><img loading="lazy" src="/blog/archive-media/dac485ec1913f6d7baa0.jpg" alt="" width="386" height="346" /></p>
<p>E em seguida informaremos o caminho destino do backup (recomendo utilizar a extensão “.bak” para no nome do arquivo):</p>
<p><img loading="lazy" src="/blog/archive-media/b6e908fd99931904557c.jpg" alt="" width="444" height="268" /></p>
<p>Uma opção muito importante quando você quer somente uma cópia do banco de dados, mas não quer interferir em qualquer plano de manutenção com backups que a sua empresa possuir, selecione a propriedade “Copy Only Backup” (isso pode evitar momentos de stress quando for necessário que o DBA da sua empresa precise restaurar o banco de dados):</p>
<p><img loading="lazy" src="/blog/archive-media/a7497d2970bef3614f9b.jpg" alt="" width="386" height="346" /></p>
<p>Agora basta clicar em OK e concluímos nosso backup!</p>
<p><img loading="lazy" src="/blog/archive-media/0f2cd2fa39f458b5caa6.jpg" alt="" width="386" height="346" /></p>
<p>E por fim o arquivo de backup que você pode levar para qualquer lugar, mas lembre de não deixar seus backups dispostos de forma insegura, pois qualquer pessoa que souber restaurar seu backup poderá utilizar estes dados para outros fins.</p>
<p><img loading="lazy" src="/blog/archive-media/e85dc2f4892fb8e57bf3.jpg" alt="" width="500" height="171" /></p>
<p>Backup realizado, e quando houver necessidade de recuperar dados que foram salvos no seu backup como faremos?</p>
<p>Para restaurar um banco de dados a partir de um backup, basta escolher nas “Tasks” o menu “Restore”, a opção “Database…”</p>
<p><img loading="lazy" src="/blog/archive-media/4f4ae8c80f334703223e.jpg" alt="" width="170" height="304" /><img loading="lazy" src="/blog/archive-media/ea6f5e8e2b012cb7fc55.jpg" alt="" width="251" height="346" /><img loading="lazy" src="/blog/archive-media/d16d26bbaebee112b218.jpg" alt="" width="188" height="70" /></p>
<p>Escolher a opção “From device” e em seguida clique no botão “…” na frente desta opção:</p>
<p><img loading="lazy" src="/blog/archive-media/2fceaffb7c04856f532d.jpg" alt="" width="386" height="346" /></p>
<p>Adicione seu arquivo de backup pelo botão “Add”:</p>
<p><img loading="lazy" src="/blog/archive-media/ab58b0417735ee60c48e.jpg" alt="" width="478" height="346" /></p>
<p>Feito isso aperte “OK” e selecione o backup que você deseja restaurar:</p>
<p><img loading="lazy" src="/blog/archive-media/3679ffcd67560fd8412b.jpg" alt="" width="386" height="346" /></p>
<p>A partir deste passo, temos duas opções:</p>
<p>Caso você deseje criar um novo banco de dados a partir deste backup, nomeie seu banco de dados com um nome diferente em “To database” e em seguida clique em OK:</p>
<p><img loading="lazy" src="/blog/archive-media/28ab577c1f996494f2d7.jpg" alt="" width="386" height="346" /></p>
<p>Caso você deseje sobrescrever (ou substituir) um banco de dados já existente, selecione o nome do banco de dados já existente em “To database” e na página “Options” selecione a opção “Overwrite the existing database (WITH REPLACE)” e em seguida clique em OK:</p>
<p><img loading="lazy" src="/blog/archive-media/a5cf382ea09aa58c9422.jpg" alt="" width="386" height="346" /></p>
<p>Obs.: Verifique também, se realmente quer restaurar os arquivos do banco de dados nos caminhos informados na grid de “Restore As”.</p>
<p>A partir destes exemplos, você estará preparado para realizar backups e restaurar bancos de dados. Nos próximos artigos tratarei algumas formas de automatização deste processo e algumas ações comuns para restaurar partes dos bancos de dados.</p>