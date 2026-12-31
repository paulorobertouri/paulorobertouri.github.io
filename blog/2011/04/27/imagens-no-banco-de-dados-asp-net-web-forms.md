> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Atendendo ao pedido do Luiz H. S. Pereira, vamos ver um pouco como trabalhar com aplicações e imagens/arquivos salvos em banco de dados.</p>
<p>Neste primeiro artigo, veremos como fazer isso com ASP.NET Web Forms.</p>
<p>O primeiro passo é a tabela onde serão armazenados os arquivos:</p>
<pre class="brush: sql; notranslate">
USE DemoApp
GO
CREATE TABLE Arquivos (
	ArquivoId	INT IDENTITY	PRIMARY KEY,
	Nome		VARCHAR(250)	NOT NULL,
	Bytes		VARBINARY(MAX)	NOT NULL,
	Extensao	CHAR(5)			NOT NULL,
	Tipo		VARCHAR(250)	NOT NULL
)
</pre>
<p>O segundo passo é criar uma página com o componente FileUpload (fupArquivo) e um Button (btnEnvio) para o envio:</p>
<p><img src="/blog/archive-media/586374317cbdcc501735.png" alt="" /></p>
<p>Trataremos o evento do Button de envio, salvando os dados do arquivo no banco de dados:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;

namespace DemoApp.WebForms
{
    public partial class Default : Page
    {
        protected void btnEnviar_Click(object sender, EventArgs e)
        {
            string url;

            const string connString =
                @"Data Source=localhost\SQLEXPRESS;Initial Catalog=DemoApp;Integrated Security=True";

            using (var conn = new SqlConnection(connString))
            {
                conn.Open();

                using (var cmd = conn.CreateCommand())
                {
                    cmd.CommandText =
                        "INSERT INTO [Arquivos] VALUES (@Nome, @Bytes, @Extensao, @Tipo)"
                        + " SELECT SCOPE_IDENTITY()";

                    var file = new FileInfo(fupArquivo.FileName);
                    cmd.Parameters.AddWithValue("@Nome", file.Name);
                    cmd.Parameters.AddWithValue("@Bytes", fupArquivo.FileBytes);
                    cmd.Parameters.AddWithValue("@Extensao", file.Extension);
                    cmd.Parameters.AddWithValue("@Tipo", fupArquivo.PostedFile.ContentType);

                    var codigo = cmd.ExecuteScalar();

                    url = string.Format("ImageHandler.ashx?id={0}", codigo);
                }
            }

            Response.Redirect(url);
        }
    }
}
</pre>
<p>Para exibição do arquivo salvo no banco de dados, criaremos um Generic Handler:</p>
<p><img src="/blog/archive-media/234ab91ec77eea31f994.png" alt="" /></p>
<p>Com Handler criado:</p>
<p><img src="/blog/archive-media/cf6b80a561031980c8ce.png" alt="" /></p>
<p>Configuraremos o Handler para recuperar o arquivo do banco de dados:</p>
<pre class="brush: csharp; notranslate">
using System.Data.SqlClient;
using System.Web;

namespace DemoApp.WebForms
{
    /// &lt;summary&gt;
    /// Summary description for ImageHandler
    /// &lt;/summary&gt;
    public class ImageHandler : IHttpHandler
    {
        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext context)
        {
            var codigo = context.Request.QueryString["id"];

            if (codigo == null) return;

            const string connString =
                @"Data Source=localhost\SQLEXPRESS;Initial Catalog=DemoApp;Integrated Security=True";

            using (var conn = new SqlConnection(connString))
            {
                conn.Open();

                using (var cmd = conn.CreateCommand())
                {
                    cmd.CommandText =
                        "SELECT Tipo, Bytes FROM [Arquivos] WHERE ArquivoId = @ArquivoId";

                    cmd.Parameters.AddWithValue("@ArquivoId", codigo);

                    var dr = cmd.ExecuteReader();

                    if (dr.Read())
                    {
                        context.Response.ContentType = dr.GetString(0);

                        context.Response.BinaryWrite((byte[])dr[1]);
                    }
                }
            }
        }
    }
}
</pre>
<p>Por fim, importamos o arquivo:</p>
<p><img src="/blog/archive-media/27c5daad209a49ced011.png" alt="" /></p>
<p>Se tudo der certo, o arquivo será exibido:</p>
<p><img src="/blog/archive-media/9737bee6216d2bdf07b1.png" alt="" /></p>