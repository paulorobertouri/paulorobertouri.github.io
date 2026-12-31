> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Uma funcionalidade muito útil do Visual Studio é a criação de relatórios em RDLC (Report Definition Language Client-side).</p>
<p>Estes relatórios em RDLC podem ser utilizando tanto em aplicações Web ou Windows Forms.</p>
<p>O primeiro passo para criação de um relatório em RDLC é adicionar um item Report ao projeto:</p>
<p><img src="/blog/archive-media/080a9479778d1eb05118.png" alt="" /></p>
<p>Neste relatório, vamos adicionar uma imagem estática, que nos servirá de “logo”:</p>
<p><img src="/blog/archive-media/929973c64976b3b83bbc.png" alt="" /></p>
<p>Neste caso, importaremos uma imagem do computador, com o botão “Import”:</p>
<p><img src="/blog/archive-media/d29f811bee00fff5f034.png" alt="" /></p>
<p>Agora temos nosso relatório com uma logo simples:</p>
<p><img src="/blog/archive-media/c7ecc07d4ade6d8969e7.png" alt="" /></p>
<p>Para recuperar informações do banco de dados, precisaremos definir a nossa fonte de dados criando um Dataset:</p>
<p><img src="/blog/archive-media/39c61fbd4c529a9ae8c3.png" alt="" /></p>
<p>Configuramos o banco de dados a ser utilizado por este Dataset:</p>
<p><img src="/blog/archive-media/bfcbcf095a4f331b2ab7.png" alt="" /></p>
<p>E as tabelas a serem utilizadas:</p>
<p><img src="/blog/archive-media/75f4e97c110074c05ed8.png" alt="" /></p>
<p>Por fim, temos nosso Dataset configurado:</p>
<p><img src="/blog/archive-media/1ee4d4d41ff633198a69.png" alt="" /></p>
<p>Adicionamos uma tabela ao nosso relatório:</p>
<p><img src="/blog/archive-media/8f46ed33eb9468476d4c.png" alt="" /></p>
<p>Tabela adicionada e ajustada no layout do relatório:</p>
<p><img src="/blog/archive-media/c94ed6dd052a2bfa505d.png" alt="" /></p>
<p>Definimos o Dataset utilizado pela tabela:</p>
<p><img src="/blog/archive-media/94ad440976bd8e07d105.png" alt="" /></p>
<p>E adicionamos uma imagem na área “Data” da tabela:</p>
<p><img src="/blog/archive-media/e0d2f83fe3ee5f7266bc.png" alt="" /></p>
<p>Para esta imagem que será “dinâmica”, definimos que ela virá da fonte “Database”, utilizando a campo “Bytes”, que no caso é a coluna onde estão armazenados os bytes das imagens em nossa tabela:</p>
<p><img src="/blog/archive-media/91ddbfd5cfedd99b3bea.png" alt="" /></p>
<p>Por fim, adicionamos o campo “Nome” da imagem à tabela do relatório:</p>
<p><img src="/blog/archive-media/2089e198b29ca894b951.png" alt="" /></p>
<p>E ajustamos mais um pouco o layout:</p>
<p><img src="/blog/archive-media/6274b4f91a641750f6e2.png" alt="" /></p>
<p>No caso de aplicações Web, adicionaremos uma página simples ao projeto:</p>
<p><img src="/blog/archive-media/f31ea4e3f3cdb376a26d.png" alt="" /></p>
<p>E nesta página adicionamos um ReportViewer:</p>
<p><img src="/blog/archive-media/e5ff3dfb61f4cd33619e.png" alt="" /></p>
<p>Selecionando o ReportViewer, clicamos sobre a flecha indicada:</p>
<p><img src="/blog/archive-media/d05e66ffa45e879245bb.png" alt="" /></p>
<p>Definimos qual o relatório a ser utilizado:</p>
<p><img src="/blog/archive-media/0073bd3e312a24fa1ec2.png" alt="" /></p>
<p><em>Neste passo, será automaticamente criado um ObjectDataSource e já ligado ao nosso Dataset.</em></p>
<p>Por fim, adicionamos um ScriptManager a esta página:</p>
<p><img src="/blog/archive-media/ccd3fcf5fe7502fc256f.png" alt="" /></p>
<p>Então teremos a página configurada com o ScriptManager, e o ReportViewer já ligado a um componente de fonte de dados (ObjectDataSource):</p>
<p><img src="/blog/archive-media/1d8683f44acebb1670ed.png" alt="" /></p>
<p>Agora, executar o projeto e ver o relatório com imagens do banco de dados:</p>
<p><img src="/blog/archive-media/dfb8706eaca08e1514f8.png" alt="" /></p>