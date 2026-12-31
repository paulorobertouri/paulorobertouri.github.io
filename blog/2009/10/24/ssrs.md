> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um dos principais problemas que encontro na instalação do SQL Server 2005 é a dependência do IIS para instalação do SQL Server Reporting Services (SSRS), conhecido como serviço de relatórios do SQL Server.</p>
<p>Quando se trata de um servidor Windows Server 2003/2008 ou até mesmo um computador Windows Vista ou Seven, a simples instalação do IIS é somente um dos passos para permitir a instalação do SQL Server Reporting Services. Muitas vezes o pessoal de infra-estrutura opta por instalar o IIS completo para habilitar o SSRS ou por instalar o SQL Server 2005 sem o SSRS, assim nunca realizando de uma forma ideal.</p>
<p>Para instalação do SSRS 2005 estarei utilizando um Windows Seven, mas etapas são idênticas para o Windows Vista.</p>
<p><strong>Problema:</strong></p>
<p>Nos primeiros passos da instalação do SQL Server 2005, as seguintes mensagens estarão presentes, caso o IIS não esteja corretamente instalado e configurado para se integrar com o SSRS:</p>
<p><img src="/blog/archive-media/f25b7db7aba8f902f158.jpg" alt="" /></p>
<p>Estas mensagens são alertas sobre as dificuldades de encontrar o serviço IIS e o suporte ao ASP.Net 2.0, levando à impossibilidade de instalar o SSRS 2005, visto que o SSRS é uma aplicação web (ASP.Net) dependente do serviço de webserver (IIS) do Windows.</p>
<p>Em seguida, também se deparará com a opção do “Reporting Services” desabilitada:</p>
<p><img src="/blog/archive-media/fbc0e5318f06877ab401.jpg" alt="" /></p>
<p><strong>Solução:</strong></p>
<p>Para adequar o Windows ao SSRS, utilizaremos no Painel de Controle a opção “Programas”:</p>
<p><img src="/blog/archive-media/39f6807f6f3eab6c2fd6.jpg" alt="" /></p>
<p>Nesta opção há uma sub-opção de “habilitar ou desabilitar funcionalidades do Windows” (Turn Windows features on or off).</p>
<p><img src="/blog/archive-media/9768367f64926fc8f719.jpg" alt="" /></p>
<p>Nesta sub-opção haverá várias funcionalidades do sistema operacional para habilitar ou desabilitar, mas as que utilizaremos serão as funcionalidades relacionadas ao Internet Information Services (IIS).</p>
<p><img src="/blog/archive-media/66b7dfed35edd90958fd.jpg" alt="" /></p>
<p>Expandindo o IIS, IIS 6 Management Compatibility (Compatibilidade de gerenciamento do IIS 6), habilitemos as opções “compatibilidade WMI do IIS 6” e “IIS Metabase e compatibilidade com configuração do IIS 6”.</p>
<p><img src="/blog/archive-media/7ad82c41f78aa6905e92.jpg" alt="" /></p>
<p>Uma das funcionalidades opcionais, que podem ser úteis para realizar a manutenção do IIS, é o “console de gerenciamento do IIS”, que também poderá ser habilitada:</p>
<p><img src="/blog/archive-media/61d87911dbaa7d1c8a1f.jpg" alt="" /></p>
<p>Esta ferramenta de gerenciamento IIS poderá ser acessada pelo caminho:</p>
<p><strong>%windir%\system32\inetsrv\InetMgr.exe </strong></p>
<p>Após habilitadas as configurações do IIS, será necessário habilitar as funcionalidades “.Net Extensibility”, “ASP.NET”, “ISAPI Extensions” e “ISAPI Filters”, conforme abaixo:</p>
<p><img src="/blog/archive-media/6f43fe8f3c06574e6123.jpg" alt="" /></p>
<p>E algumas (quase todas) configurações relacionadas às HTTP Features:</p>
<p><img src="/blog/archive-media/c2d4c7a2f122c5bdfae4.jpg" alt="" /></p>
<p>Por fim, habilitemos a funcionalidade de Seguraça de Windows Authentication:</p>
<p><img src="/blog/archive-media/75b1ddfb21cd8d1ead69.jpg" alt="" /></p>
<p>E só resta aplicar as alterações. Recomendo realizar o restart do Windows após serem aplicadas destas alterações.</p>
<p><img src="/blog/archive-media/ce129d36367baa983f45.jpg" alt="" /></p>
<p>Agora na instalação do SQL Server 2005 não haverá mais alertas sobre o ASP.Net e o IIS.</p>
<p><img src="/blog/archive-media/43bafdede50c575df54f.jpg" alt="" /></p>
<p>Assim como será permitida a instalação do Reporting Services:</p>
<p><img src="/blog/archive-media/7d3f397e3437d5dab63b.jpg" alt="" /></p>
<p>Mais uma consideração sobre a instalação é a possibilidade de instalar o SRSS 2005 sem a dependência do SQL Server Database Services, permitindo configurar o SSRS integrado a outro servidor (após a instalação do serviço ‘não configurado’), uma ótima solução para ambientes onde o servidor de aplicações web ou relatórios utiliza de um hardware exclusivo para tal funcionalidade.</p>
<p><img src="/blog/archive-media/b541740a06860e7b20bc.jpg" alt="" /> </p>
<p>Espero que este artigo auxilie na instalação do SSRS! Mas se tiverem alguma dúvida ou comentários relacionados, fiquem a vontade em comentar!</p>
<p>Como a minha VM do Windows Server 2008 não quis ajudar, vou demorar ainda um pouco para escrever sobre a instalação do SSRS 2005 em um servidor.</p>
<p><strong>Artigos relacionados:</strong></p>
<p><a href="https://sqlfromhell.wordpress.com/2009/11/09/ssrs/" target="_blank" rel="noopener noreferrer">Instalando o SQL Server Reporting Server (Windows XP, 2003 e 2003 R2)</a></p>