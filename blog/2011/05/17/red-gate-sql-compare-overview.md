> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma ferramenta muito útil para comparar dois bancos de dados em ambientes diferentes (ex.: ambiente de desenvolvimento e produção) e sincronizar a estrutura destes é o SQL Compare.</p>
<p>O primeiro passo para a utilização desta ferramenta é definir os bancos de dados a serem comparados:</p>
<p><img src="/blog/archive-media/88ee73d6684f3cd38f0d.png" alt="" /></p>
<p><em>Lembrando que no caso de uma sincronização, o banco de dados da área direita receberá as alteração de acordo com a estrutura do banco de dados da área esquerda.<br />
</em></p>
<p>Um dos vários diferenciais desta ferramenta, que considero extremamente interessante, é a possibilidade de comparar estruturalmente até mesmo arquivos de backup:</p>
<p><img src="/blog/archive-media/992f044f205b215ec740.png" alt="" /></p>
<p>Na tab Owner Mapping é possível definir quais os schemas do banco de dados serão comparados (muito útil em algumas arquiteturas).</p>
<p><img src="/blog/archive-media/9b23225c9f4be74c15ef.png" alt="" /></p>
<p>E a tab Options, onde são definidos os critérios de comparação:</p>
<p><img src="/blog/archive-media/56222857aa51fa43e102.png" alt="" /></p>
<p>Depois de configurar como se dará a comparação, clique sobre “Compare Now” (também é interessante ‘Salvar’ o projeto para reutilizá-lo e não ter que refazer toda a configuração novamente).</p>
<p><em>Por experiência própria, se no seu cenário há mais do que 1000 tabelas, recomendo executar esta ferramenta em equipamento que possua mais do que 2GB de memória RAM.<br />
</em></p>
<p>Comparação concluída:</p>
<p><img src="/blog/archive-media/9bebe92d1f8db98bf328.png" alt="" /></p>
<p>Agora temos o seguinte dashboard, onde temos (1) os objetos comparados, (2) detalhamento dos objetos comparados, (3) os filtros dos objetos comparados.</p>
<p><img src="/blog/archive-media/1532473671ea296fe8d5.png" alt="" /></p>
<p>No caso do banco de dados sofrer alguma alteração e ser necessário refazer a comparação, clique sobre o botão “Refresh”.</p>
<p>Para gerar o script para sincronização, é necessário primeiro marcar quais os objetos que serão sincronizados:</p>
<p><img src="/blog/archive-media/b276a2bda126379e13c2.png" alt="" /></p>
<p><em>Cuidado no caso dos objetos <span>que só existem no banco de dados da área direita</span>, pois se marcados para sincronização, estes poderão ser excluídos.<br />
</em></p>
<p>Em seguida, clicar sobre o botão “Synchronization Wizard”:</p>
<p><img src="/blog/archive-media/77241b42198c70b45923.png" alt="" /></p>
<p>Agora, será possível optar por sincronizar com o SQL Compare ou gerar o script de sincronização:</p>
<p><img src="/blog/archive-media/4bdfd88aee9e1c59bbae.png" alt="" /></p>
<p>No próximo passo, temos os objetos que possuem alguma dependência com os objetos a serem sincronizados:</p>
<p><img src="/blog/archive-media/b53cd879d5a0ee5a1505.png" alt="" /></p>
<p>Por fim, o script que, conforme selecionado no primeiro passo, será executado ou será aberto no SQL Server Management Studio:</p>
<p><img src="/blog/archive-media/121a727a7629e59cf9e6.png" alt="" /></p>
<p><strong>Atenção, desenvolvedores:<br />
</strong>Uma solução mais simples para quem já possui o Visual Studio 2008 Team System ou o Visual Studio 2010 Premium ou Ultimate, é optar pela ferramenta Schema Compare do Visual Studio:<br />
<a href="https://sqlfromhell.wordpress.com/2011/01/27/visual-studio-2010-schema-compare" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2011/01/27/visual-studio-2010-schema-compare</a></p>
<p>Esta ferramenta esta presente tanto no pacote SQL Developer Bundle, quanto no pacote SQL Toolbelt, ou mesmo vendida separadamente.</p>
<p><strong>Mais informações:</strong><br />
<a href="http://www.red-gate.com/products/sql-development/sql-compare" target="_blank" rel="noopener noreferrer">http://www.red-gate.com/products/sql-development/sql-compare</a></p>