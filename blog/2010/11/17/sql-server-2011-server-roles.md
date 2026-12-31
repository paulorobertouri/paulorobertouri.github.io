> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Outra funcionalidade permitida pelo SQL Server 2011 CTP 1 é a criação de “Server Roles”, que não era possível nas versões anteriores do SQL Server (pois eram restritas a algumas roles fixas que poderiam dar permissões a mais ou que se fazia necessário ajustá-las login por login).</p>
<p>Um exemplo do que pode ser feito com estas “Server Roles”, é criar uma role que somente gerencia logins:</p>
<p><img src="/blog/archive-media/a36fef505083bd234ad8.png" alt="" /></p>
<p>Criar algumas restrições (muito importante):</p>
<p><img src="/blog/archive-media/b8a98c72c19ec153bc8a.png" alt="" /></p>
<p>E por fim, adicionar membros a esta “Server Roles”:</p>
<p><img src="/blog/archive-media/77f981de9e912f030ae9.png" alt="" /></p>
<p>Com esta nova funcionalidade, se torna mais fácil criar logins com algumas funções avançadas e ao mesmo tempo restringi-las de forma prática, mas como qualquer outra funcionalidade, é necessário um bom planejamento do que será feito e utilizá-la com moderação.</p>