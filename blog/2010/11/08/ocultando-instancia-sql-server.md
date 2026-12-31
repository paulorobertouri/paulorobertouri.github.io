> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nestes dias, me questionaram “como esconder as instâncias do SQL Server” numa rede, mas ainda possibilitando se conectar a elas (mais ou menos igual aos cenários de rede wireless, onde escondem o SSID, nome da rede, para “tentar” evitar invasões), pois o cenário que me foi apresentado, só mudar as portas de conexão do SQL Server não faria o que eles desejavam.</p>
<p>Vamos ao nosso cenário, precisamos esconder uma das instâncias do SQL Server que estão facilmente visíveis para toda rede.</p>
<p><img src="/blog/archive-media/90cb9e9988bd31c67836.png" alt="" /></p>
<p>Para isso, precisaremos do “SQL Server Configuration Manager”:</p>
<p><img src="/blog/archive-media/cec56a675e55aa1c1e54.png" alt="" /></p>
<p>Nas configurações de rede do SQL Server, vamos às propriedades dos protocolos da instância que desejamos “ocultar”:</p>
<p><img src="/blog/archive-media/396239e4b9f56917db42.png" alt="" /></p>
<p>Alteremos a propriedade “Hide Instance” para “Yes” e em seguida reiniciamos o SQL Server.</p>
<p><img src="/blog/archive-media/fbf6a02b2d2ba5c7d7ed.png" alt="" /></p>
<p>Para validar, vamos ao Browser for Servers do SQL Server Management Studio… e onde esta aquela instância?</p>
<p><img src="/blog/archive-media/23c24fd65d3cb2410b8f.png" alt="" /></p>
<p>Pronto! De forma rápida resolvemos este “mini” cenário, fique tranquilo pois ainda é possível se conectar à instância que foi ocultada.</p>
<p>Se alguém esta em um cenário onde existe criptografia em todas conexões com o SQL Server, portas padrões do SQL Server alteradas, instâncias escondidas, autenticação somente por Windows Authentication, bloqueios de MAC e IP, dentre outras estratégias de segurança físicas e/ou lógicas, pode ficar tranquilo, neste mundo há cenários que isso é somente o básico do básico.</p>