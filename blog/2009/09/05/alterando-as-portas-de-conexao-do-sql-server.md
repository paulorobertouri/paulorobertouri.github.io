> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Como muitos já sabem, o SQL Server por padrão usa da porta 1433 (TCP) para se conectar por meio do protocolo TCP/IP. Mesmo que esta porta seja registrada para este fim em um órgão regulador, o Internet Assigned Numbers Authority, é possível alterar para utilizar outras portas se for necessário.</p>
<p>Antes de tudo, não recomendo esta alteração, principalmente por causar muito desconforto aos já acostumados com trabalhar da forma convencional e porque algumas ferramentas de terceiros não suportam o SQL Server com esta alteração. Na verdade, conheço alguns softwares muito bons que não suportam nem mesmo instâncias nomeadas como .\SQLEXPRESS e .\SQL2005.</p>
<p>Mas, voltando ao objetivo do post…</p>
<p>Primeiro, execute o “SQL Server Configuration Manager”, que se encontra normalmente no menu “Iniciar\Programas\Microsoft SQL Server 200X\Configuration Tools”.</p>
<p><img src="/blog/archive-media/5ee8cf6fd4f39573ae2c.png" alt="" /></p>
<p><em>Obs.: Para esta demonstração estou utilizando um Windows 2008 Server x64, então não se surpreendam com o número de opções que venham a aparecer, mas para esta demonstração não utilizarei nada que não seja possível em um Windows 2003, XP, Vista ou Seven, até mesmo porque estou optando por alterar uma instancia do SQL Server Express.</em></p>
<p>No menu laterial, expanda a opção “SQL Server Network Configuration” e clique sobre o item “Protocols for XXX” (XXX será o nome da instancia que você estará trabalhando, no meu caso SQLEXPRESS) e de um duplo clique em TCP/IP.</p>
<p><img src="/blog/archive-media/353534dff022b598d450.png" alt="" /></p>
<p>Se preocupe em verificar se as propriedades Enabled e Listen All desta primeira aba estão dispostas da seguinte forma:</p>
<p><img src="/blog/archive-media/7174472b8b1d837e07c2.png" alt="" /></p>
<p>Na segunda aba, inicialmente evite se preocupar com as várias propriedades existentes. Se atente ao grupo de propriedades IPAll e determine a porta TCP que você deseja configurar, no meu caso “666”:</p>
<p><img src="/blog/archive-media/b37ea104982ed0a1d84e.png" alt="" /></p>
<p>Após clicar no botão OK, você receberá o aviso que para as configurações tenham efeito será necessário reiniciar o serviço do SQL Server.</p>
<p><img src="/blog/archive-media/f79f4057d7702228359d.png" alt="" /></p>
<p>Então, voltando para o menu lateral “SQL Server Services”, selecione o serviço do SQL Server que você acabou de configura e clique no botão “Restart Service”.</p>
<p><img src="/blog/archive-media/f88d76ce7a21d2ed1d74.png" alt="" /></p>
<p>Pronto, agora é só testar…</p>
<p>Como assim, não sabe onde configurar a porta TCP no seu SQL Server Management Studio???</p>
<p>Fica tranqüilo! No campo “Server Name”, escreva conforme a sintaxe:<br />
<strong>“EndereçoDoServidor\NomeDaInstancia, PortaConfigurada”</strong></p>
<p><img src="/blog/archive-media/7cd7d5290f0bf3782e61.png" alt="" /></p>
<p>Pronto, agora você tem um SQL Server configurado na “porta errada”. Boa sorte e tomara que nenhum desenvolvedor irado queira te matar depois de você realizar esta alteração!</p>
<p>Até o próximo tópico!</p>