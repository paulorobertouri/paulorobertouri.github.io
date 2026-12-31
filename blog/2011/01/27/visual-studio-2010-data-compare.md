> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Dando sequência ao artigo anterior, vamos á comparação de dados entre dois bancos de dados com o Visual Studio 2010 Premium ou Ultimate e também entender como ajustar o script gerado pelas ferramentas Data e Schema Compare.</p>
<p>Também no menu Data do Visual Studio, temos a opção “New Data Comparison”:</p>
<p><img src="/blog/archive-media/513aa2f4f1c5d087b5fa.png" alt="" /></p>
<p>Informamos os bancos de dados a serem comparados:</p>
<p><img src="/blog/archive-media/7e66b450ec0bc37eaba1.png" alt="" /></p>
<p>Na próxima tela informamos as tabelas e visões a serem comparadas:</p>
<p>Obs.: Lembre-se que se não houver uma chave única ou primária entre as tabelas, não será possível compará-las.</p>
<p><img src="/blog/archive-media/d0c1d0e6965301a3beb2.png" alt="" /></p>
<p>Obs.: Comparações em bancos de dados de produção podem levar muito tempo ou prejudicar o desempenho, então defina bem o escopo dos dados e em que momento esta operação será realizada.</p>
<p>Processo de comparação concluído, temos as diferenças entre os dados dos dois bancos de dados, onde na primeira aba teremos os dados com mesma chave e valores diferentes:</p>
<p><img src="/blog/archive-media/ef6be84c3f46b1b154a1.png" alt="" /></p>
<p>Na segunda aba, o que só estão no banco Source e serão adicionados no Target (se não desmarcados):</p>
<p><img src="/blog/archive-media/1f5017b7c3502a5d465f.png" alt="" /></p>
<p>Na Terceira, os que somente estão no Target e serão excluídos:</p>
<p><img src="/blog/archive-media/dfd4e1f8a7a698fb95cc.png" alt="" /></p>
<p>Por fim, registros iguais ou semelhantes:</p>
<p><img src="/blog/archive-media/8aba90a58d1dff5c4e62.png" alt="" /></p>
<p>Após informar o que irá ou não ser replicado para o banco de dados Target, aplique as alterações:</p>
<p><img src="/blog/archive-media/9f4cb0dd9068cee2c177.png" alt="" /></p>
<p>Ou abra o script para edição:</p>
<p><img src="/blog/archive-media/4b290df371e771bcb2c6.png" alt="" /></p>
<p>Permitindo ajustar o script de forma a evitar qualquer conflito não resolvido pelas ferramentas Data e Schema Compare:</p>
<p><img src="/blog/archive-media/918484af08c6ce016fe9.png" alt="" /></p>
<p>Com estas funcionalidades de comparações estruturais e de dados, o Visual Studio começa ganhar importância não somente para os desenvolvedores e testers, mas também para os DBAs.</p>
<p>Espero que estas duas features estejam presentes nos próximos SQL Server Management Studio!</p>