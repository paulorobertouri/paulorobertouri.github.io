> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Bom dia pessoas,</p>
<p>Como um autentico viciado em SQL Server, tenho problemas com o Excel para fazer coisas que normalmente são bem “simples” no T-SQL, sendo a principal delas o <a href="http://msdn.microsoft.com/en-us/library/ms177410(SQL.105).aspx">UNPIVOT</a>, para transformar colunas em linhas.</p>
<p>Como penso que eu não sou o único que sofre com isso, elaborei um tutorial simples (totalmente <em>workaround</em>), conforme abaixo.</p>
<p>Primeiramente, temos a massa de dados com vários itens com valores em colunas por ano:</p>
<p><img src="/blog/archive-media/c0e2b4ece2e223fefa70.png" alt="" /></p>
<p>Utilizando o atalho “ALT + D + P”, entramos no tradicional PivotTable Wizard, informando a opção “Multiple consolidation ranges”:</p>
<p><img src="/blog/archive-media/0b33757c6927d86bc6fd.png" alt="" /></p>
<p>Prossigo para a tela seguinte:</p>
<p><img src="/blog/archive-media/5656e2c58a8f54a54930.png" alt="" /></p>
<p>Selecionamos o “Range” da massa de dados, ou seja, a tabela inteira:</p>
<p><img src="/blog/archive-media/ccb7e3f142fb3150cd57.png" alt="" /></p>
<p>Criamos uma nova aba para a PivotTable:</p>
<p><img src="/blog/archive-media/d26891c93f0a7011a59a.png" alt="" /></p>
<p>Nesta nova aba, teremos a PivotTable:</p>
<p><img src="/blog/archive-media/e06b65ec446beb174f44.png" alt="" /></p>
<p>Com o botão direito sobre o último campo da PivotTable, clicamos em “Show Details”:</p>
<p><img src="/blog/archive-media/8d4bab8cf67e9e0d0b26.png" alt="" /></p>
<p>E teremos os dados no formato esperado:</p>
<p><img src="/blog/archive-media/2474c8989c1b0be91e70.png" alt="" /></p>
<p>Agora só formatar:</p>
<p><img src="/blog/archive-media/a6767f6c5bea9a77bac5.png" alt="" /></p>