> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Surgiram ainda outras novas funções no SQL Server Denali CTP3, como a FIRST_VALUE() que simplifica cenários que necessitam recuperar o primeiro ou último valor de uma da coluna.</p>
<p><em>Após ler este artigo, dê uma olhada nas recomendações, onde relacionei artigos sobre funções analíticas de duas feras em SQL Server, <strong>Christophe LAPORTE (MCM)</strong> e <strong>Fabiano Neves Amorim (SolidQ)</strong>.<br />
</em></p>
<p>Para os exemplos da função FIRST_VALUE(), vamos criar um cenário simples, com uma tabela com alguns registros com nomes e horários:</p>
<p><img src="/blog/archive-media/ff0d3983e78806e73951.png" alt="" /></p>
<p>Antes da função FIRST_VALUE, era necessário alguma forma de sub consulta para ter em uma coluna o valor do primeiro registro:</p>
<p><img src="/blog/archive-media/428c1bbcb68906c9ce34.png" alt="" /></p>
<p>Agora com o Denali, temos a função FIRST_VALUE para simplificar um pouco este cenário:</p>
<p><img src="/blog/archive-media/842bbb93a938bed58260.png" alt="" /></p>
<p>Assim como recuperar o último valor (penso que esta situação poderá ser substituída pela função LAST_VALUE nos próximos releases):</p>
<p><img src="/blog/archive-media/ae1d847e69cadc2d10b4.png" alt="" /></p>
<p>No caso de recuperar a primeira hora (HORA) de cada pessoa (NOME), antes do Denali tínhamos que usar uma clausula WHERE sobre a sub consulta:</p>
<p><img src="/blog/archive-media/b45cc9214f94f91b3fb4.png" alt="" /></p>
<p>Situação que pode ser facilmente simplificada com PARTITION BY:</p>
<p><img src="/blog/archive-media/bafbd2ffc46607d10854.png" alt="" /></p>
<p><strong>Seria um problema da função LAST_VALUE()?<br />
</strong></p>
<p>Em relação à função <strong>LAST_VALUE</strong>, ainda não descobri como ela funciona no SQL Server Denali, pois ao meu entendimento ela deveria trazer o último valor, no entanto, nos testes que realizei com ela não retornou nada além do valor corrente. Pelo que vi no artigo do Christophe LAPORTE, não sou o único que não se entendeu com esta função.</p>
<p><img src="/blog/archive-media/dd9b1657e040fe0347f1.png" alt="" /></p>
<p><strong>Recomendações:<br />
</strong></p>
<p>Quem gostou das funções analíticas e quer conhecer um pouco mais sobre estas e outras funções que estão presentes no SQL Server Denali CTP 3, recomendo dar uma olhada nos seguintes artigos<strong><br />
</strong></p>
<p><strong><em>Christophe LAPORTE: Denali CTP3 – Clause OVER étendue </em></strong>(artigo em francês)<br />
<a href="http://conseilit.wordpress.com/2011/07/15/denali-ctp3-clause-over-tendue" target="_blank" rel="noopener noreferrer">http://conseilit.wordpress.com/2011/07/15/denali-ctp3-clause-over-tendue</a></p>
<p><strong><em>Fabiano Neves Amorim: SQL Server – Windows Functions </em></strong>(artigos em português)<br />
<a href="http://blogs.solidq.com/fabianosqlserver/Post.aspx?ID=58" target="_blank" rel="noopener noreferrer">http://blogs.solidq.com/fabianosqlserver/Post.aspx?ID=58</a><br />
<a href="http://blogs.solidq.com/fabianosqlserver/Post.aspx?ID=64" target="_blank" rel="noopener noreferrer">http://blogs.solidq.com/fabianosqlserver/Post.aspx?ID=64</a></p>
<p><strong>Referências:<br />
</strong></p>
<p>Books Online for SQL Server “Denali”: Analytic Functions<br />
<a href="http://msdn.microsoft.com/en-us/library/hh213234(v=SQL.110).aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/hh213234(v=SQL.110).aspx</a></p>