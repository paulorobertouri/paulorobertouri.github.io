> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Como não é fácil encontrar pessoas com aquela versão específica do Visio 2003 que permitia gerar o código de criação do banco de dados, temos poucas alternativas para modelagem de banco de dados no SQL Server, dentre elas o SQL Server Management Studio (Diagrama de banco de dados), o Visual Studio (Diagrama de banco de dados e Diagrama do Entity Framework) e outras ferramentas de terceiros, como o ErWin.</p>
<p>Para a felicidade dos usuários do Visio 2010, encontrei no blog do <a href="http://sqlblog.com/blogs/alberto_ferrari" target="_blank" rel="noopener noreferrer">Alberto Ferrari</a>, um plug-in para validar e gerar script dos bancos modelados com os diagramas do Visio.</p>
<p>Primeiro será necessário baixar o projeto do plug-in:<br />
<a href="http://www.sqlbi.com/Portals/0/Downloads/SqlBi.Visio.ForwardEngineer.zip" target="_blank" rel="noopener noreferrer">http://www.sqlbi.com/Portals/0/Downloads/SqlBi.Visio.ForwardEngineer.zip</a></p>
<p>Ele é um projeto simples do Visual Studio 2010:<br />
<img src="/blog/archive-media/bf978cc1c79c223b31a8.png" alt="" /></p>
<p>Basta “debugar” o projeto, que será iniciado o Visio 2010 com o plug-in:<br />
<img src="/blog/archive-media/c073211972f59da8b617.png" alt="" /></p>
<p>Abra um diagrama de banco de dados:<br />
<img src="/blog/archive-media/00e749bbf13078071047.png" alt="" /></p>
<p>E na aba Forward Engineer, execute a validação (Validate Data Model):<br />
<img src="/blog/archive-media/747b6a0a4ecc439032a9.png" alt="" /></p>
<p>Nenhum erro encontratado, vamos gerar o banco de dados, botão “Forward Engineer”:<br />
<img src="/blog/archive-media/9a8bd11d7354121c64eb.png" alt="" /></p>
<p>Na caixa de dialogo, informe onde será salvo o script SQL e dê OK:<br />
<img src="/blog/archive-media/6bb6491a7cd48c096faf.png" alt="" /></p>
<p>Pronto, agora basta executar o script:<br />
<img src="/blog/archive-media/97c3168c29d3e98e8da5.png" alt="" /></p>
<p>Tive alguns problemas com o Visio com bancos de dados grandes (com mais de 200 tabelas), mas para modelagens simples, o Visio e este plug-in podem dar conta.</p>