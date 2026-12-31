> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Como normalmente o pessoal não utiliza seu e-mail comercial para “trabalhar em casa” com o Database Mail do SQL Server 2005/2008, então segue um tutorial de como configurar o Gmail no Database Mail!</p>
<p>Primeiramente, um pouco de história… Bem, aqueles que se aventuraram com o SQL Server 2000 rezaram pelo nascimento do Database Mail por anos, pois para criar rotinas que enviavam e-mails, só tinha a alternativa de usar o SQL Mail (gambiarra clássica com o Outlook para configurar o envio de e-mails…) ou utilizar COM+ no SQL (este último, só fiquei feliz por ter sido ‘absorvido’ pelo suporte a CLR nos SQL Server Pós 2000).</p>
<p>Agora, vamos configurar o dito cujo:</p>
<p><img loading="lazy" src="/blog/archive-media/badd172871454bc9951a.jpg" alt="" width="302" height="361" /></p>
<p>Com o botão direito do mouse no “Database Mail”, selecione a opção “Configure Database Mail”:</p>
<p><img loading="lazy" src="/blog/archive-media/87d7fda24188aaefa84f.jpg" alt="" width="249" height="146" /></p>
<p>Na seguinte tela, prosseguimos a criar um novo perfil e contas:</p>
<p><img loading="lazy" src="/blog/archive-media/a1534db58badf5f496a6.jpg" alt="" width="500" height="435" /></p>
<p>Caso o Database Mail não esteja habilitado no SQL Server, você terá que confirmar o seguinte aviso:</p>
<p><img loading="lazy" src="/blog/archive-media/273d28dda1ac50a0658b.jpg" alt="" width="500" height="110" /></p>
<p>Dê um nome para seu perfil, e antes de adicionar a conta SMTP, vamos configurar o Gmail:</p>
<p><img loading="lazy" src="/blog/archive-media/766e0adceac4383e5f70.jpg" alt="" width="500" height="435" /></p>
<p>No Gmail, entre nas configurações/settings:</p>
<p><img loading="lazy" src="/blog/archive-media/7d7fff9a8597c96fb544.jpg" alt="" width="500" height="188" /></p>
<p>Escolha a aba “Forwarding and POP/IMAP” (ou qualquer coisa do gênero):</p>
<p><img loading="lazy" src="/blog/archive-media/7399763dc4ac2b4708b5.jpg" alt="" width="500" height="188" /></p>
<p>Habilite o “POP” de sua conta:</p>
<p><img loading="lazy" src="/blog/archive-media/07e1165df6f256ca93d9.jpg" alt="" width="500" height="188" /></p>
<p>E salve as alterações:</p>
<p><img loading="lazy" src="/blog/archive-media/3d4f1d1bc5e94f9b8b1f.jpg" alt="" width="500" height="188" /></p>
<p>No seguinte link (<a href="http://mail.google.com/support/bin/answer.py?answer=13287" target="_blank" rel="noopener noreferrer">http://mail.google.com/support/bin/answer.py?answer=13287</a>), você encontrará algumas configurações que serão utilizadas para configurações de e-mails no Database Mail ou qualquer outro software de e-mail:</p>
<blockquote><p>Incoming Mail (POP3) Server: pop.gmail.com<br />
Use SSL: Yes<br />
Port: 995<br />
(requires SSL)</p>
<p>Outgoing Mail (SMTP) Server: <span>smtp.gmail.com</span><br />
Use Authentication: Yes<br />
Port for TLS/STARTTLS: <span>587</span><br />
Port for SSL: 465<br />
(requires TLS or SSL)<br />
(use authentication)</p>
<p>Account Name: your full email address.<br />
Email Address: your email address.<br />
Password: your Gmail password.</p></blockquote>
<p>Após configurar o Gmail, adicionamos uma conta de SMTP, com as configurações fornecidas pelo Gmail, normalmente não será necessário variar muito das opções abaixo:</p>
<p><img loading="lazy" src="/blog/archive-media/f879333cb02fa5f978af.jpg" alt="" width="500" height="429" /></p>
<p>Adicionada a conta, prosseguimos:</p>
<p><img loading="lazy" src="/blog/archive-media/a4f913ef6b371f595214.jpg" alt="" width="500" height="435" /></p>
<p>Configure seu perfil como público e padrão:</p>
<p><img loading="lazy" src="/blog/archive-media/d18365e68b85dc20e222.jpg" alt="" width="500" height="435" /></p>
<p>Se desejar, você pode alterar algumas das configurações gerais do Database Mail:</p>
<p><img loading="lazy" src="/blog/archive-media/a3af54979ec704cde936.jpg" alt="" width="500" height="435" /></p>
<p>Agora é só concluir:</p>
<p><img loading="lazy" src="/blog/archive-media/bdb908fb27f765b12ecd.jpg" alt="" width="500" height="435" /></p>
<p>Depois, testar o envio de e-mail:</p>
<p><img loading="lazy" src="/blog/archive-media/34b80273ed7375f2c559.jpg" alt="" width="220" height="129" /></p>
<p>Selecione o perfil e e-mail que você deseja receber a mensagem teste:</p>
<p><img loading="lazy" src="/blog/archive-media/8f9293db2b3181423369.jpg" alt="" width="400" height="242" /></p>
<p>Se tudo der certo, você terá enviado um e-mail teste com sucesso:</p>
<p><img loading="lazy" src="/blog/archive-media/de49ad21fee8306b368e.jpg" alt="" width="500" height="250" /></p>
<p>Para utilizar o envio de e-mail nas rotinas do SQL Server, procure mais informações sobre:</p>
<p><strong>Store Procedure: sp_send_mail<br />
</strong><a href="http://msdn.microsoft.com/en-us/library/ms190307.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms190307.aspx</a></p>
<p><strong>Exemplo:<br />
</strong><code>EXEC msdb.dbo.sp_send_dbmail<br />
@profile_name = 'SqlFromHell',<br />
@recipients = 'email@destino.com',<br />
@body = 'Mensagem',<br />
@subject = 'Assunto';</code></p>
<p><strong>Artigos relacionados:</strong></p>
<p>Zavaschi – Database Mail:<br />
<a href="http://zavaschi.com/index.php/category/database-mail/" target="_blank" rel="noopener noreferrer">http://zavaschi.com/index.php/category/database-mail/</a></p>