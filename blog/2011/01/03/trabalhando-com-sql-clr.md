> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Então pessoas, uma das features que mais gosto do SQL Server é o suporte a CLR, que permite muitas possibilidades na criação de Stored Procedures, Funções, Types e Triggers com as linguagens C# e Visual Basic, e outras linguagens .NET, como o Delphi e F#.</p>
<p>No blog, busquei explorar de forma introdutória como trabalhar com esta feature e uma visão geral de cada objeto que é possível desenvolver. Em paralelo também tratei algumas extensibilidades, como trabalhar como F#, Web Services, referenciar projetos de terceiros nos projetos CLR e novidades no lançamento do Visual Studio 2010.</p>
<p><strong>Introdução:</strong></p>
<p>Este é um passo-a-passo de como iniciar com SQL CLR, desde questões mais á nível de SQL Server, até questões á nível de desenvolvimento (debug e publicação).</p>
<p>Integração SQL CLR no SQL Server – Uma Visão Geral <strong>[NOVO]</strong></p>
<p><strong><a title="Integração SQL CLR no SQL Server – Uma Visão Geral" href="https://sqlfromhell.wordpress.com/2012/04/20/integracao-sql-clr-no-sql-server-visao-geral/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2012/04/20/integracao-sql-clr-no-sql-server-visao-geral/</a></strong></p>
<p>Habilitando CLR no SQL Server:</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr</a></p>
<p>Criando funções CLR para o SQL Server:</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/09/26/funcoes-clr</a></p>
<p>Debug de funções CLR no SQL Server:</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/10/03/debug-clr" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/10/03/debug-clr</a></p>
<p>Publicando Assemblies e Funções CLR no SQL Server:</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/10/10/publicando-clr" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/10/10/publicando-clr</a></p>
<p>Publicando Assemblies no SQL Server pelo Visual Studio:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/05/15/publicando-assemblies-clr-no-sql-server-pelo-visual-studio" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/05/15/publicando-assemblies-clr-no-sql-server-pelo-visual-studio</a></p>
<p><strong>Visão Geral:</strong></p>
<p>Para quem quer conhecer cada um dos objetos que permitem desenvolvimento na integração SQL CLR, elaborei uma visão geral orientada á muitos exemplos de cada um.</p>
<p>Stored Procedure:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/07/03/clr-stored-procedure" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/07/03/clr-stored-procedure</a></p>
<p><a href="https://sqlfromhell.wordpress.com/2010/07/13/clr-stored-procedure-2" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/07/13/clr-stored-procedure-2</a></p>
<p>User Defined Function Scalar:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/07/25/trabalhando-com-clr-user-defined-function-scalar" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/07/25/trabalhando-com-clr-user-defined-function-scalar</a></p>
<p>Table-value User Defined Functions:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/12/02/sql-clr-table-value-user-defined-functions" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/12/02/sql-clr-table-value-user-defined-functions</a></p>
<p>User Defined Aggregate Functions:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/12/14/user-defined-aggregate-functions" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/12/14/user-defined-aggregate-functions</a></p>
<p>User Defined Type:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/12/22/sql-clr-user-defined-type" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/12/22/sql-clr-user-defined-type</a></p>
<p>Triggers:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/12/31/sql-clr-trigger" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/12/31/sql-clr-trigger</a></p>
<p><strong>Estendendo:</strong></p>
<p>Atendendo alguns pedidos e uma “aventura” pessoal (F#).</p>
<p>Web Services:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/03/07/webservice-e-funes-clr-no-sql-server" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/03/07/webservice-e-funes-clr-no-sql-server</a></p>
<p>F# no SQL Server:</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/10/17/fsharp" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/10/17/fsharp</a></p>
<p>Referenciando uma Class Library em Projetos SQL-CLR (Draft):</p>
<p><a href="https://sqlfromhell.wordpress.com/2009/09/30/crl-classlibrary" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/09/30/crl-classlibrary</a></p>
<p>Trabalhando com SQL CLR e Spatial Data <strong>[NOVO]</strong></p>
<p><a title="Trabalhando com SQL CLR e Spatial Data" href="https://sqlfromhell.wordpress.com/2011/07/27/trabalhando-com-sql-clr-e-spatial-data/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2011/07/27/trabalhando-com-sql-clr-e-spatial-data/</a></p>
<p><strong>Novidades:</strong></p>
<p>Como com cada lançamento do Visual Studio temos o suporte SQL CLR permitindo a utilização das novas .NET Framework, mostrei que no caso do Visual Studio 2010 tivemos até algumas novidades mais interessantes.</p>
<p>Novidades do Visual Studio 2010:</p>
<p><a href="https://sqlfromhell.wordpress.com/2010/05/16/o-que-mudou-nos-projetos-sql-clr-do-visual-studio-2010" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/05/16/o-que-mudou-nos-projetos-sql-clr-do-visual-studio-2010</a></p>