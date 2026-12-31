> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas! Hoje, vou tratar novamente de backups!</p>
<p>Mas o que ainda tem de importante em backups, para eu retornar a este assunto? Simples! Já pensou em recuperar “dados pedidos em um ‘DELETE sem WHERE’ qualquer” realizados as 20h05min do dia 27/10/2010? Sim! Isso é possível! Mas vamos primeiramente preparar o ambiente para nos proporcionar isso!</p>
<p>O primeiro passo é ajustar o “Recovery model” do banco de dados para “Full”:</p>
<p><img src="/blog/archive-media/69d62ba6efcea17fc514.png" alt="" /></p>
<p>O segundo passo é realizar um backup “Full”:</p>
<p><img src="/blog/archive-media/bd0803f9c05f01086c80.png" alt="" /></p>
<p>E pronto! A partir de agora você pode destruir tranquilamente seus dados (mas, não se esqueça de lembrar a que horas você começou a destruir seus dados):</p>
<p><img src="/blog/archive-media/02efa3fe223aba456867.png" alt="" /></p>
<p>Dados foram mandados para o LIMBO? E agora… Bem agora, passe no RH… Mas você pode tentar fazer um Backup “Transaction Log”:</p>
<p><img src="/blog/archive-media/b8ffbf3a7503835b5bb5.png" alt="" /></p>
<p>Se prepare para restaurar seu backup “Full” e os “Transaction Log” em um novo banco de dados, mas antes de executar a restauração clique no botão de seleção na frente do “To a point in time: Most recent possible”:</p>
<p><img src="/blog/archive-media/ab2fc5f975df92eaa0fe.png" alt="" /></p>
<p>Informe um horário anterior à destruição dos dados e inicie a restauração:</p>
<p><img src="/blog/archive-media/6f1f1a1cf6157542ac84.png" alt="" /></p>
<p>Veja que seus dados foram restaurados corretamente no ponto de restauração que você informou:</p>
<p><img src="/blog/archive-media/b77eed7345f8dfd73071.png" alt="" /></p>
<p>Agora é só iniciar um processo de restauração dos seus dados manualmente ou utilizar alguma ferramenta de Data Compare, como as da RedGate ou do Visual Studio, ou até mesmo o Import\Export do SQL Server Management Studio, para ajustar seus dados.</p>
<p><strong>Obs.: SQL Server não restaura dados anteriores ao horário do backup Full que você possui (No-Miracles, please).</strong></p>