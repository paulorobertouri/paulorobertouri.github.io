> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Será que o SQL Server não pode fazer backups por você? Há alguns artigos atrás, expliquei como criar backups nos bancos de dados, mas será que este processo não poderia ser automatizado?</p>
<p>Para responder estas perguntas, vou demonstrar como criar de forma simples um plano de manutenção do SQL Server pelo Management Studio de forma a permitir backups diários, ou seja, automatizar o processo de backups.</p>
<p>O primeiro passo é verificar se o SQL Server Agent esta executando, pois ele é o responsável pela automatização do seu plano de manutenção que você (e outras funcionalidades que não veremos por enquanto):</p>
<p><img src="/blog/archive-media/39526f8c53d4e738522e.png" alt="" /></p>
<p>Em seguida, se aventure pela pasta “Management” para encontrar a pasta “Maintenance Plan”:</p>
<p><img src="/blog/archive-media/99481a6f020bb9711f21.png" alt="" /></p>
<p>Agora adicione um novo plano de manutenção pelo Wizard (por favor, não fale mal de Wizards, pois são boas ferramentas para definir os cenários comuns de forma simples e rápida):</p>
<p><img src="/blog/archive-media/388aa289fc61854bed26.png" alt="" /></p>
<p>Na primeira tela, nomeie o seu plano de manutenção:</p>
<p><img src="/blog/archive-media/1a7368a8aafb471eea77.png" alt="" /></p>
<p>E no botão “Change”, defina quando este plano de manutenção será executado, exemplo:</p>
<p>Diariamente à meia-noite… ficará:</p>
<p><em>Frequência: diária<br />
Frequência Diária: Ocorrente sempre à meia-noite<br />
</em></p>
<p><img src="/blog/archive-media/2ba14306c4fea64e2a01.png" alt="" /></p>
<p>Concluídas as alterações, vamos ao próximo passo, no qual você escolherá o que será realizado por este plano de manutenção (no caso, backup full):</p>
<p><img src="/blog/archive-media/478b0dca26a57c3a7532.png" alt="" /></p>
<p>Ignore o passo seguinte, visto que somente estamos tratando uma única task e não precisamos definir a ordem de execução de tasks neste cenário:</p>
<p><img src="/blog/archive-media/257da0147433a39bd741.png" alt="" /></p>
<p>No próximo passo, configure quais os bancos que serão afetados pelo backup e onde estes backups serão armazenados:</p>
<p><img src="/blog/archive-media/201d68c98f568b728422.png" alt="" /></p>
<p>Ao escolher os bancos que serão afetados pelo backup, você pode optar por realizar backup somente dos bancos específicos, somente dos bancos de sistema, ou como no caso apresentado, somente bancos de dados que não são de sistema:</p>
<p><img src="/blog/archive-media/068bd8a9f4b206b9b574.png" alt="" /></p>
<p>Você pode ignorar as opções do próximo passo, relacionadas a alertas e log:</p>
<p><img src="/blog/archive-media/1ae5b6d70aab03d430e1.png" alt="" /></p>
<p>E finalizar a criação do plano de manutenção:</p>
<p><img src="/blog/archive-media/d4fd324586781e0261a8.png" alt="" /></p>
<p>Pronto, agora você possui seu plano de backups:</p>
<p><img src="/blog/archive-media/149849592682e64e33fb.png" alt="" /></p>
<p>Caso seja necessário executar este plano de manutenção fora do horário previsto, você pode executá-lo manualmente pela opção “Execute”:</p>
<p><img src="/blog/archive-media/8213009956c4d780af05.png" alt="" /></p>
<p>Após a execução manual ou agendada, você poderá encontrar seus backups:</p>
<p><img src="/blog/archive-media/21b9ac0bd9724bee03f4.png" alt="" /></p>
<p>Então, este foi um breve passo-a-passo de como criar planos de manutenção. Após criar seu primeiro plano, estude como funcionam os outros tipos de backup para criar planos mais complexos e que permitam uma estratégia recuperação dos dados adequada à sua necessidade.</p>
<p>Até o próximo post!</p>