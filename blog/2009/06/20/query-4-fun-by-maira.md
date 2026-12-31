> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite!</p>
<p>Acho que muitos já devem ter visto estas queries em algum lugar ou aprenderam fazê-las em alguma aula de SQL (possívelmente a primeira). Mas como a Maira, desenvolvedora que trabalha comigo, me lembrou, tive que postar. Segue abaixo algumas queries para fins “didáticos”:</p>
<p><strong>–Às 23:00 – chegando na balada?</strong></p>
<p>SELECT mulher</p>
<p>WHERE  (geral = ‘LINDA’ OR geral = ‘GOSTOSA’)</p>
<p>       AND bunda &gt;= 95</p>
<p>       AND peitos &gt;= 80</p>
<p>       AND idade BETWEEN ’18’ AND ’30’</p>
<p>       AND carater = ‘SAFADA’</p>
<p>       AND estado = ‘ESTUDANTE’;</p>
<p><strong>–Às 24:00 – ainda não conseguiu ninguém?</strong></p>
<p>SELECT mulher</p>
<p>FROM   balada</p>
<p>WHERE  geral = ‘GOSTOSA’</p>
<p>       AND bunda &gt;= 80</p>
<p>       AND peitos &gt;= 70</p>
<p>       AND idade BETWEEN ’16’ AND ’35’</p>
<p>       AND carater = ‘MAIS OU MENOS SAFADA’</p>
<p>       AND estado = ‘SEM OCUPAÇÃO’;</p>
<p><strong>–Às 01:30 – começando a ficar desesperado?</strong></p>
<p>SELECT mulher</p>
<p>FROM   balada</p>
<p>WHERE  geral = ‘AJEITADA’</p>
<p>       AND bunda &gt;= 70</p>
<p>       AND peitos &gt;= 40</p>
<p>       AND idade BETWEEN ’16’ AND ’40’</p>
<p>       AND carater IS NULL</p>
<p>       AND estado = ‘LARGADA’;</p>
<p><strong>–Às 03:00 ? já está completamente desesperado?</strong></p>
<p>SELECT mulher</p>
<p>FROM   balada</p>
<p>WHERE  geral LIKE ‘%BAGULHO%’</p>
<p>       AND bunda &lt;&gt; 0</p>
<p>       AND peitos &lt;&gt; 0</p>
<p>       AND idade BETWEEN ’14’ AND ’50’</p>
<p>       AND estado = ‘EMPREGADA’;</p>
<p><strong>–Às 04:00 – na fila para pagar e ir embora?</strong></p>
<p>SELECT mulher</p>
<p>FROM   balada</p>