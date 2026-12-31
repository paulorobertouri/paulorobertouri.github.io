> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Olá pessoas!</p>
<p>Continuando a série de posts sobre a integração CLR, vamos a um exemplo prático de como criar suas próprias funções CLR para o SQL Server. Para esta demonstração, você necessitará do Visual Studio 2005 ou 2008, nas edições Professional ou superior.</p>
<p> </p>
<p><strong>Criando funções CLR para o SQL Server</strong></p>
<p>Após abrir o Visual Studio, crie seu projeto conforme a figura abaixo:</p>
<p><img src="/blog/archive-media/90ae2481dfdf37ad91c8.png" alt="" /></p>
<p>Nesta demonstração estarei utilizando um projeto Visual C#, mas poderia ser feito com VB, C++ (gerenciado) ou J# (sem opção de debug diretamente no servidor). O template utilizado será o “Visual C#\Database\SQL Server Project”.</p>
<p>Depois de escolher o template informe o nome que o projeto terá, que será o mesmo do Assembly no servidor.</p>
<p><img src="/blog/archive-media/fc3607eaf1176ad4f33f.png" alt="" /></p>
<p>Configure corretamente o banco de dados que você se conectar. Não se esqueça de habilitar a configuração de integração com CLR do servidor com o qual você estará trabalhando (ver. <a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/" target="_blank" rel="noopener noreferrer">Habilitando CLR no SQL Server</a>).</p>
<p><img src="/blog/archive-media/ec207dd9310a56980da3.png" alt="" /></p>
<p>Caso o banco de dados não existir, você pode criar um novo informando somente o nome do banco de dados. Se você tiver as permissões, ele será criado após confirmar a seguinte mensagem:</p>
<p><img src="/blog/archive-media/85a500ed2af8f3dd2890.png" alt="" /></p>
<p>Caso aparecer uma mensagem de erro por falta de privilégios/acessos no SQL Server, este problema pode ser resolvido se você execute o Visual Studio como Administrador do sistema (se for Windows Authentication) ou utilizando um usuário com mais privilégios (se for SQL Authentication).</p>
<p>Para permitir visualizar a execução do Assembly em tempo de execução, você pode habilitar a opção de debug, ao aparecer a seguinte mensagem.</p>
<p><img src="/blog/archive-media/4b3a15bc3e66e67a05f0.png" alt="" /></p>
<p>Mas evite realizar debug diretamente em um servidor utilizado por outras pessoas alem de você, principalmente se for um servidor de produção, visto a exclusividade que será dada pelo servidor ao seu Assembly quando estiver em debug.</p>
<p>No projeto (janela Soluntion Explorer), será possível identificar três referências padrões do projeto, primeiramente a System, responsável por todas as estruturas fundamentais da .Net Framework, a System.Data, responsável pelo ADO.Net, por fim a System.XML, responsável neste projeto por manipular os objetos na comunicação entre o Assembly CLR e o SQL Server.</p>
<p><img src="/blog/archive-media/ab7c0d997058c81921e0.png" alt="" /></p>
<p>Agora, na janela Solution Explorer, você terá toda a estrutura de sua solução, como as classes CLR, referências e scripts para testes. Para criar uma função (user-defined function), clique com o botão direito do mouse sobre o seu projeto e na opção Add, escolha o tipo de “item” que você deseja criar, no caso “User-Defined Function…” ou se preferir “New Item…” para ir à janela de seleção do “item”.</p>
<p><img src="/blog/archive-media/88a57e1a8b95600afec2.png" alt="" /></p>
<p>Na janela de criação de um novo item, caso não esteja selecionado, selecione o template que você utilizará (user-defined function) e informe o nome a ser utilizado para sua função.</p>
<p><img src="/blog/archive-media/eebb518fc29b56a7696b.png" alt="" /></p>
<p>Criado o nosso primeiro item, teremos a seguinte estrutura de código:</p>
<div><code>// As bibliotecas padrões<br />
using System;<br />
using System.Data;<br />
using System.Data.SqlClient;<br />
using System.Data.SqlTypes;<br />
using Microsoft.SqlServer.Server;</code></div>
<div><code>// A classe que será responsável por armazenar as funções desenvolvidas.<br />
public partial class UserDefinedFunctions<br />
{<br />
    // Função modelo.<br />
    [Microsoft.SqlServer.Server.SqlFunction]<br />
    public static SqlString Pitagoras()<br />
    {<br />
        return new SqlString("Hello");<br />
    }<br />
};</code></div>
<p>Para demonstrar o comportamento das funções CLR no SQL, a partir da função modelo, desenvolvi um método que recebe como argumento duas variáveis SqlDouble (equivalente ao float do SQL Server), dentro do escopo do método transformei estas variáveis em variáveis do tipo double e realizei o calculo de Pitágoras sobre elas, retornando por fim o resultado deste cálculo como uma variável do tipo SqlDouble.</p>
<div><code>    // Função alterada.<br />
    [Microsoft.SqlServer.Server.SqlFunction]<br />
    public static SqlDouble Pitagoras(SqlDouble ab, SqlDouble bc)<br />
    {<br />
        double AB = ab.Value;<br />
        double BC = bc.Value;<br />
        double AC = Math.Sqrt((AB * AB) + (BC * BC));<br />
        return new SqlDouble(AC);<br />
    }</code></div>
<p> </p>
<p><strong>Publicando o assembly no SQL Server</strong></p>
<p>Para realizar a publicação de seu assembly CLR no servidor, clique com o botão direito sobre o projeto, em seguida clique na opção “Properties”.</p>
<p><img src="/blog/archive-media/f44d2ceaa8ab706a7f5a.png" alt="" /></p>
<p>Na aba “Database”, você terá a connection string utilizada para conectar ao banco de dados, o nível de permissão utilizada e um espaço para definir o usuário do banco de dados responsável pelo assembly (como padrão “dbo”).</p>
<p><img src="/blog/archive-media/bb7ae4a1fc84008b976c.png" alt="" /></p>
<p>Realizado os ajustes clique novamente com o botão direito sobre o projeto e chame a opção “Deploy”.</p>
<p><img src="/blog/archive-media/3ae35123d8bae7caf779.png" alt="" /></p>
<p>Agora conecte-se no seu banco de dados e execute o seguinte comando SQL:</p>
<div><code>SELECT dbo.Pitagoras(3,2) AS Resultado;</code></div>
<p>Se tudo foi executado corretamente, você terá como resultado:</p>
<p><img src="/blog/archive-media/2ba64b1ae14a44f8f42f.png" alt="" /></p>
<p>Se o calculo estiver errado no meu exemplo, é porque devo ter faltado à aula de trigonometria na época do colégio.</p>
<p>Estes foram os passos necessários para desenvolver suas funções no SQL, utilizando CLR. Acredito que o post esteja bem detalhado e exemplificado. Mas qualquer dúvida ou comentário, estejam a vontade em me contatar.</p>
<p>No próximo post, estarei trabalhando como testar estas funções em tempo de execução (debug).</p>
<p> </p>
<p><strong>Post relacionado:</strong></p>
<p>Habilitando CLR no SQL Server:<br />
<a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/</a></p>