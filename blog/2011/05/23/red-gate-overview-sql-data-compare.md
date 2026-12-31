> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nos artigos anteriores vimos o <a title="Red Gate – Overview – SQL Prompt 5" href="https://sqlfromhell.wordpress.com/2011/05/12/red-gate-overview-sql-prompt-5/" target="_blank" rel="noopener noreferrer">SQL Prompt</a> que permite aquelas funcionalidades de autocompletar, snippets e formatação de script. Também vimos o <a title="Red Gate – Overview – SQL Compare" href="https://sqlfromhell.wordpress.com/2011/05/17/red-gate-sql-compare-overview/" target="_blank" rel="noopener noreferrer">SQL Compare</a>, que permite comparar a estrutura de dois bancos de dados. Agora veremos o SQL Data Compare, que permite a comparação dos dados de dois bancos de dados.</p>
<p>Esta ferramenta é bem semelhante ao SQL Compare, as vezes até me confundia qual ferramenta eu estava utilizando:</p>
<p><img src="/blog/archive-media/ecb045c9ac78b68afb3c.png" alt="" /></p>
<p>Na aba tables &amp; views, é possível definir as tabelas ou views a serem comparadas, as chaves primárias ou unicas utilizadas para as comparações (ou até mesmo definir critérios customizados para comparação sem chaves), filtrar quais registros serão comparados por uma clasula WHERE, o até mesmo dizer quais as colunas a serem comparadas:</p>
<p><img src="/blog/archive-media/e4a5e43ad9aeff59b8d9.png" alt="" /></p>
<p>Nas abas Object Mapping e Owner Mapping, você pode definir quais tabelas/schemas serão comparados com quais outras tabelas/schemas:</p>
<p><img src="/blog/archive-media/3de3caccb5f6c88b7168.png" alt="" /></p>
<p>E por último, definir alguns critérios mais específicos para comparação, como considerar collation e acentos:</p>
<p><img src="/blog/archive-media/985dc7d50a5f05487591.png" alt="" /></p>
<p>Em seguida, prosseguir com o “Compare Now”:</p>
<p><img src="/blog/archive-media/f31cabcd0581062fcd92.png" alt="" /></p>
<p><em>Dependendo da quantidade de registros, é interessante salvar o projeto para que se der algum problema seja possível executar novamente a comparação sem configurar o SQL Data Compare. Também é altamente recomendável definir filtros para a comparação das tabelas (Clausula WHERE da aba Table &amp; Views) e ter memória RAM disponível.<br />
</em></p>
<p>Como resultado da comparação, é possível verificar quais registros somente existem em um dos bancos de dados, quais são idênticos e quais são diferentes. Também informar quais os registros que serão sincronizados:</p>
<p><img src="/blog/archive-media/d9eeb91b31777ce3200e.png" alt="" /></p>
<p><em>Lembrando que, no script para sincronização, os registros que estão diferentes serão atualizados segundo o Source, assim os registros que só existe no Target serão excluídos (se não desmarcados) e os registros que só existem Source serão inseridos no Target.<br />
</em></p>
<p>Utilizando o Synchronization Wizard (ferramenta semelhante à que temos no SQL Compare), poderemos gerar o script para sincronização do banco de dados Target com os dados do Source, de forma bem simples:</p>
<p><img src="/blog/archive-media/efb3288f25ac37d7bd3b.png" alt="" /></p>
<p>Com esta ferramenta, terminamos o Overview sobre as ferramentas que considero essenciais do Red Gate para o dia-a-dia dos desenvolvedores e DBAs que trabalham com SQL Server.</p>
<p><strong>Atenção, desenvolvedores:<br />
</strong>Uma solução mais simples para quem já possui o Visual Studio 2008 Team System ou o Visual Studio 2010 Premium ou Ultimate, é optar pela ferramenta Data Compare do Visual Studio:<br />
<a href="https://sqlfromhell.wordpress.com/2011/01/27/visual-studio-2010-data-compare/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2011/01/27/visual-studio-2010-data-compare/</a></p>
<p><strong>Mais informações:</strong><br />
<a href="http://www.red-gate.com/products/sql-development/sql-data-compare" target="_blank" rel="noopener noreferrer">http://www.red-gate.com/products/sql-development/sql-data-compare</a></p>