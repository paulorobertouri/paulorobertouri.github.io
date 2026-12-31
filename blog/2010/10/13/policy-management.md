> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um recurso do SQL Server 2008 que deveria estar presente em todos os cenários é o Policy Management, mas por que afirmo isso? Pelo simples fato de ser a ferramenta de “colocar a casa em ordem”, pois do que adianta em reuniões definirmos padrões de nomenclaturas, modelagem, configurações e segurança, se no dia-a-dia não é possível validar estes padrões de forma prática?</p>
<p>Para demonstrar o potencial desta ferramenta, elaborei um simples exemplo que ajuda identificar dentre as tabelas de um banco de dados, quais estão fora de um padrão de nomenclatura.</p>
<p>Primeiro passo deste exemplo é a criação de um banco de dados, com a seguinte estrutura e tabelas como nosso cenário:</p>
<p><img loading="lazy" src="/blog/archive-media/3f42e63fce42873680d0.jpg" alt="" width="276" height="346" /></p>
<p>Como podem perceber, a maioria das tabelas possuem a nomenclatura <em>“T[Número][Número][Número]_[Nome]”</em>, então imaginemos que durante uma reunião com todos os DBAs da organização, foi definido que esta nomenclatura deverá ser o padrão de agora em diante! <strong>Seria uma boa hora de pedir demissão ou</strong> utilizar os recursos que você possui no SQL Server 2008 e<strong> garantir sua promoção</strong>!</p>
<p>Segundo passo, lembra daquela pasta Management que poucos têm a curiosidade de saber o que ela faz? Bem, lá esta o Policy Management! Agora é só habilitá-lo:</p>
<p><img loading="lazy" src="/blog/archive-media/3e3ce32e7d2a6781999d.jpg" alt="" width="314" height="346" /></p>
<p>Agora que você habilitou este recurso, vamos criar nossas condições (ou Conditions) para nossas políticas/regras (ou Policies):</p>
<p><img loading="lazy" src="/blog/archive-media/b5f93ca1b9a248866ec2.jpg" alt="" width="274" height="346" /></p>
<p>Na primeira condição, vamos definir qual o banco de dados que vamos trabalhar, no caso o banco de dados com nome “Teste”.</p>
<p>Abaixo defini um nome qualquer para esta condição, determinei qual o tipo de objeto (Facet) que vamos trabalhar nesta condição, no caso o tipo “Database”, e uma expressão simples de condição, verificando onde o nome do banco de dados (@Name) é igual a “Teste”.</p>
<p><img loading="lazy" title="@Name = 'Teste'" src="/blog/archive-media/8e27d3212a0f32099db6.jpg" alt="@Name = 'Teste'" width="483" height="346" /></p>
<p>Feito isso, vamos para nossa próxima condição.</p>
<p>Nossa próxima condição será o padrão de nomenclatura das nossas tabelas. Aqui trabalharemos com o tipo de objeto (Facet) Table, onde o nome do objeto (@Name) é igual a expressão ‘T[0-9] [0-9] [0-9]_%’.</p>
<p><img loading="lazy" title="@Name LIKE 'T[0-9] [0-9] [0-9]_%'" src="/blog/archive-media/d7733d85bf2f3953f153.jpg" alt="@Name LIKE 'T[0-9] [0-9] [0-9]_%'" width="483" height="346" /></p>
<p>Concluídas as condições, vamos definir nossa política/regra (Policy):</p>
<p><img loading="lazy" src="/blog/archive-media/d1878ffca436c1ec13fc.jpg" alt="" width="274" height="346" /></p>
<p>Visto que uma regra é formada por uma ou mais condições que a definem, vamos escolhe nossa condição que testa o padrão de nomenclatura das nossas tabelas, a qual denominei “Table$Name”.</p>
<p><img loading="lazy" title="clip_image014" src="/blog/archive-media/ad0a4ef8e05f697b1ca1.jpg" alt="clip_image014" width="404" height="346" /></p>
<p>Em seguida, restringimos o banco de dados segundo a condição “Database$Teste”, validando a nomenclatura somente das tabelas do banco de dados “Teste”:</p>
<p><img loading="lazy" src="/blog/archive-media/44d5e174df00ba1a4306.jpg" alt="" width="404" height="346" /></p>
<p>Definimos no campo Evaluation Mode, que nossa política será executada por meio de um agendamento (On schedule):</p>
<p><img loading="lazy" src="/blog/archive-media/b2ce1b3575dd89aeef9d.jpg" alt="" width="404" height="346" /></p>
<p>No botão Pick, escolhemos um agendamento ou criamos um novo:</p>
<p><img loading="lazy" src="/blog/archive-media/7b1f59355e49270854f3.jpg" alt="" width="398" height="346" /></p>
<p>Habilitamos nossa política (checkbox “Enabled”) e finalizamos a criação dela:</p>
<p><img loading="lazy" src="/blog/archive-media/fc2feb63a488bbe1d6d7.jpg" alt="" width="404" height="346" /></p>
<p>Pronto, agora temos nossa primeira política:</p>
<p><img loading="lazy" src="/blog/archive-media/90e4c11b1977de252afb.jpg" alt="" width="274" height="346" /></p>
<p>Vamos executá-la clicando com o botão direito, em seguida clicando em Evaluate.</p>
<p>Nesta nova tela, poderemos gerar um relatório com os erros encontrados (Export Results).</p>
<p><img loading="lazy" src="/blog/archive-media/c851f241a82affa6be14.jpg" alt="" width="376" height="346" /></p>
<p>Mas eu não disse que era bem prático o processo?</p>
<p>Até agora vimos parte desta praticidade, então na janela Object Explorer, habilite o botão “Show Policy Health State for all nodes” que fica próximo ao botão de “Refresh”:</p>
<p><img loading="lazy" src="/blog/archive-media/cb0658bebacba7bf2ab2.jpg" alt="" width="336" height="346" /></p>
<p>Agora você pode navegar pelos erros encontrados pelo Policy Management:</p>
<p><img loading="lazy" src="/blog/archive-media/95e9e2975f9c33f3d5df.jpg" alt="" width="194" height="346" /></p>
<p>Já que o Policy Management abriu seus olhos para novas possibilidades, nos próximos artigos vou trabalhar outras questões mais específicas desta ferramenta, então aproveite!</p>