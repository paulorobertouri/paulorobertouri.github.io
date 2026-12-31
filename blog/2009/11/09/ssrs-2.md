> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Cumprido minha promessa do artigo sobre a <a href="https://sqlfromhell.wordpress.com/2009/10/24/ssrs/">instalação do SSRS 2005 no Windows Seven e Vista</a>, vou mostrar como se realiza a instalação do SSRS 2005 em um servidor, no caso o Windows Server 2003 e 2003 R2.</p>
<p>Esta instalação é parecida com a instalação do SSRS no Windows XP, assim como no Vista é semelhante ao do Windows Server 2008.</p>
<p>Primeiro, lembremos do maldito “Warning” (IIS Feature Requirement) que nos persegue na instalação do SQL Server 2005. Por causa deste “Warning”, o serviço do SQL Server Reporting Services (SSRS) não instala. Então vamos resolver este pequeno problema!</p>
<p><img src="/blog/archive-media/11ba8135c3afefe3ad71.png" alt="" /></p>
<p><em><strong>Para a felicidade de alguns que trabalham com versões mais atuais, isso não ocorre no SQL Server 2008 e 2008 R2, que têm o SSRS como um serviço independente do IIS.</strong></em></p>
<p>Cancele a instalação do SQL Server 2005 e vamos para o “Painel de Controle\Adicionar e Remover Programas”:</p>
<p><img src="/blog/archive-media/2fdee8e55662f2915b41.png" alt="" /></p>
<p>No terceiro item do menu da esquerda, temos a opção de Adicionar/Remover Componentes do Windows:</p>
<p><img src="/blog/archive-media/7cc1ec415ea49969d016.png" alt="" /></p>
<p>Nesta opção, teremos o item de “Servidor de Aplicações” ou “Application Server”, habilite este item e mantendo ele selecionado, clique no botão “Detalhes” ou “Details…”:</p>
<p><img src="/blog/archive-media/293f4f9d68cb4c348707.png" alt="" /></p>
<p>Agora temos alguns configurações relacionadas ao nosso servidor de aplicações, visto que o SSRS é uma Aplicação Web (ASP.NET), precisaremos dos seguintes itens selecionados:</p>
<p><img src="/blog/archive-media/45a35862708bd4709e27.png" alt="" /></p>
<p>No caso do IIS, a instalação padrão dele já supri nossas necessidades.</p>
<p>Depois recomeçamos a instalação do SQL Server e os “Warning”s que bloqueiam a instalação do SSRS não estão mais lá. (Só uma observação sobre minha instalação, é que outro “Warning” aparece, pois a VM tem a mínima configuração necessária para instalar o SQL Server.) Muitos dos outros “Warnings” são resolvidos pela atualização do Windows. (No exemplo, estou utilizando uma instalação do Windows 2003 R2 SP2, com todas as atualizações até Agosto de 2009)</p>
<p><img src="/blog/archive-media/3b217c4097a096552b51.png" alt="" /></p>
<p>Pronto, agora é só selecionar o “Reporting Services” e prosseguir com a instalação:</p>
<p><img src="/blog/archive-media/3fc3e2acf743ff644add.png" alt="" /></p>
<p>Lembrei de outra configuração na instalação do SQL Server que se refere ao SSRS, é sobre as opções de como ele será instalado, no caso a instalação “Default”, já suprirá as configurações de um servidor convencional. (Caso precise de uma configuração diferente, estou elaborando um artigo sobre a gerenciamento e configurações do SSRS 2005/2008. Mas na urgência, dê uma olhada na biblioteca de SQL Server 2005, <a href="http://msdn.microsoft.com/pt-br/library/bb545450(en-us).aspx" target="_blank" rel="noopener noreferrer">no site do MSDN</a>)</p>
<p><img src="/blog/archive-media/1d6a98b2c2afff2c9cf1.png" alt="" /></p>
<p>E por fim a tela que muitos sonham encontrar, quando começam a instalação do SQL Server 2005.</p>
<p><img src="/blog/archive-media/48673ae271b0622bc7d0.png" alt="" /></p>
<p>Então pessoal, creio que com estes dois artigos vocês já estarão bem informados sobre como instalar o SSRS 2005, mas qualquer dúvida fiquem a vontade em perguntar! Tenham uma ótima semana!</p>
<p><strong>Artigos relacionados:</strong></p>
<p><a href="https://sqlfromhell.wordpress.com/2009/10/24/ssrs/" target="_blank" rel="noopener noreferrer">Instalando o SQL Server Reporting Server (Windows Vista, Seven e 2008)</a></p>