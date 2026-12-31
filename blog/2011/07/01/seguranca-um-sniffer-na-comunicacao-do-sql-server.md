> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Em qualquer cenário onde há comunicação remota do SQL Server com outros computadores, se torna fácil identificar os dados que são trafegados na rede utilizando um <a href="http://en.wikipedia.org/wiki/Sniffer" target="_blank" rel="noopener noreferrer">sniffer</a>, principalmente quando não há muita dificuldade em uma máquina entrar na rede onde esta o SQL Server.</p>
<p>Para mostrar que a comunicação entre máquinas clientes e o SQL Server não é muito segura se não há utilização de criptografia, utilizarei o <strong>Microsoft Network Monitor 3.4</strong> com um parse específico para obter informações do SQL Server, mostrando os dados trafegando pela rede.</p>
<p>Iniciando o Network Monitor, criaremos uma nova aba de capturada (New capture tab):</p>
<p><img src="/blog/archive-media/9eeedbfe649d2cbb0947.png" alt="" /></p>
<p>Definindo em ‘Tools\Options’ o parse do SQL Server:</p>
<p><img src="/blog/archive-media/1b9986a6b1f0cad53099.png" alt="" /></p>
<p>Iniciaremos a captura e executando algumas consultas em um SQL Server, já teremos informações para analisar:</p>
<p><img src="/blog/archive-media/ded5acf8d6081e7b0af4.png" alt="" /></p>
<p>Basicamente teremos informações sobre qual protocolo utilizando (TCP, TDS…), qual a ação realizada (SQLBatch, Response, Flags, Prelogin…) e o SPID da conexão (ex.: 52):</p>
<p><img src="/blog/archive-media/4b59e1fc756eebc3912a.png" alt="" /></p>
<p>Como exemplo de um TDS:SQLBatch, no qual executei o comando “SELECT name FROM sys.tables” no SQL Server Management Studio (SSMS), será fácil encontrar o comando nos detalhes da comunicação:</p>
<p><img src="/blog/archive-media/5cc1f488b713d9defae4.png" alt="" /></p>
<p>E um TDS:Response, no qual tive o seguinte retorno no SSMS:</p>
<p><img src="/blog/archive-media/11ca1008fa6e9135a4c8.png" alt="" /></p>
<p>E no Network Monitor, também é possível visualizar os dados trafegados:</p>
<p><img src="/blog/archive-media/9e0322cb326f32cf64ba.png" alt="" /></p>
<p>Fiquem tranquilos, próxima semana publico a solução para este cenário! (<a title="Criptografando a comunicação do SQL Server com SSL" href="https://sqlfromhell.wordpress.com/2011/07/06/seguranca-criptografando-sql-server-com-ssl/" target="_blank" rel="noopener noreferrer">ver artigo sobre SSL no SQL Server</a>)</p>
<p><strong>Programas utilizados:<br />
</strong></p>
<p>Microsoft Network Monitor 3.4<br />
<a href="http://www.microsoft.com/downloads/en/details.aspx?FamilyID=983b941d-06cb-4658-b7f6-3088333d062f&amp;displaylang=en" target="_blank" rel="noopener noreferrer">http://www.microsoft.com/downloads/en/details.aspx?FamilyID=983b941d-06cb-4658-b7f6-3088333d062f&amp;displaylang=en</a></p>
<p>Network Monitor Open Source Parsers (NetworkMonitor Parsers forSQLServer)<br />
<a href="http://nmparsers.codeplex.com/releases/view/64054" target="_blank" rel="noopener noreferrer">http://nmparsers.codeplex.com/releases/view/64054</a></p>