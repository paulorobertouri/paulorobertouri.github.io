> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Como “dropar” metade dos índices da AdventureWorks com SMO:</p>
<div><code>var lst = new List();<br />
var server = new Server(".");<br />
var database = server.Databases["AdventureWorks"];</code><br />
<code><br />
foreach (Table table in database.Tables)<br />
  foreach (Index index in table.Indexes)<br />
    if (!index.IsClustered &amp; !index.IsXmlIndex)<br />
      lst.Add(index);<br />
</code><code><br />
foreach (Index index in lst)<br />
  index.Drop();</code></div>