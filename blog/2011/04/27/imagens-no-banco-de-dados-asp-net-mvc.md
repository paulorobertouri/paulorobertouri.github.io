> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quem aderiu ao ASP.NET MVC também pode salvar imagens ou arquivos no banco de dados? Mas é claro e para provar isso, vamos ao exemplo.</p>
<p>Após criar a tabela no banco de dados (<a title="Imagens no banco de dados 1 – ASP.NET Web Forms" href="https://sqlfromhell.wordpress.com/2011/04/27/imagens-no-banco-de-dados-asp-net-web-forms/" target="_blank" rel="noopener noreferrer">conforme o artigo anterior</a>), o primeiro passo será definir a tecnologia de acesso aos dados. No caso utilizaremos LINQ to SQL:</p>
<p><img src="/blog/archive-media/c8da979fc0dc7b0de8f7.png" alt="" /></p>
<p>Para a interface, a nossa <strong>Index.cshml</strong> necessitará somente do seguinte código:</p>
<pre class="brush: xml; notranslate">
@using (Html.BeginForm(null, null, FormMethod.Post, new { enctype = "multipart/form-data" }))
{
    &lt;div&gt;
        &lt;input id="file" name="file" type="file" /&gt;
    &lt;/div&gt;
    &lt;div&gt;
        &lt;button type="submit"&gt;
            Enviar&lt;/button&gt;
    &lt;/div&gt;
}
</pre>
<p><em>No caso, estou utilizando Razor, mas é fácil adequar para ASPX.</em></p>
<p>E na Controller, teremos os métodos <strong>Index</strong> para salvar o arquivo no banco de dados e o método <strong>Viewer</strong> para recuperar o arquivo do banco de dados:</p>
<pre class="brush: csharp; notranslate">
using System.IO;
using System.Linq;
using System.Web.Mvc;

namespace DemoApp.AspMvc.Controllers
{
    public class HomeController : Controller
    {
        //
        // GET: /Home/

        public ActionResult Index()
        {
            return View();
        }

        //
        // POST: /Home/

        [HttpPost]
        public ActionResult Index(FormCollection form)
        {
            if (Request.Files.Count != 1) return View();

            var post = Request.Files[0];

            if (post == null) return View();

            var obj = new Models.Arquivo();

            var file = new FileInfo(post.FileName);
            obj.Nome = file.Name;
            obj.Extensao = file.Extension;
            obj.Tipo = post.ContentType;

            using (var reader = new BinaryReader(post.InputStream))
                obj.Bytes = reader.ReadBytes(post.ContentLength);

            using (var context = new Models.DemoAppDataContext())
            {
                context.Arquivos.InsertOnSubmit(obj);
                context.SubmitChanges();
            }

            return RedirectToAction("Viewer", new { id = obj.ArquivoId });
        }

        //
        // GET: /Home/Viewer/id

        public ActionResult Viewer(int id)
        {
            ActionResult result;

            using (var context = new Models.DemoAppDataContext())
            {
                var obj = context.Arquivos.FirstOrDefault(a =&gt; a.ArquivoId == id);

                result = obj == null
                    ? (ActionResult)View("Error")
                    : new FileContentResult(obj.Bytes.ToArray(), obj.Tipo);
            }

            return result;
        }
    }
}
</pre>
<p>Por fim, a página de upload:</p>
<p><img src="/blog/archive-media/95d222dd8d7fa871d698.png" alt="" /></p>
<p>E a página de visualização do arquivo:</p>
<p><img src="/blog/archive-media/a0fa4014182434be0101.png" alt="" /></p>
<p>E ai Paulo, já acabou esta série de artigos? Não, ainda teremos outros exemplos, aguardem!</p>