> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Um dos princípios do caos quando se pensa em trabalhar com banco de dados é a possibilidade de utilizar URL + SQL para retornar resultados (basicamente… <a href="http://en.wikipedia.org/wiki/SQL_Injection" target="_blank" rel="noopener noreferrer">SQL Injection</a>). Bem, o Google teve a ousadia ignorar o que diz respeito a este principio, deixando de lado arquiteturas de gente grande, (como o <a href="http://www.odata.org/" target="_blank" rel="noopener noreferrer">Open Data Protocol</a>) criando a API do Fusion Tables baseada em GET/POST de queries.</p>
<p>Para inicio de conversa, vamos ao método de autenticação, existem três formas de autenticação, sendo a mais simples baseada em POST “email+senha+serviço” resultando em um token (infelizmente não é a mais segura).</p>
<p><strong>Exemplo (método de autenticação com o google em C#):</strong></p>
<div><code>static string GetToken(string email, string password)<br />
{<br />
  string token;<br />
  //<br />
  var user = HttpUtility.UrlEncode(email);<br />
  var pass = HttpUtility.UrlEncode(password);<br />
  //<br />
  var url = "https://www.google.com/accounts/ClientLogin";<br />
  //<br />
  var reqClient = (HttpWebRequest)WebRequest.Create(url);<br />
  reqClient.Method = "POST";<br />
  reqClient.ContentType = "application/x-www-form-urlencoded";<br />
  //<br />
  var sb = new StringBuilder();<br />
  sb.Append("accountType=GOOGLE");<br />
  sb.Append(string.Format("&amp;Email={0}", user));<br />
  sb.Append(string.Format("&amp;Passwd={0}", pass));<br />
  sb.Append("&amp;service=fusiontables");<br />
  sb.Append("&amp;source=fusiontables.ApiExample");<br />
  sb.Append("&amp;logintoken=");<br />
  sb.Append("&amp;logincaptcha=");<br />
  //<br />
  var data = Encoding.ASCII.GetBytes(sb.ToString());<br />
  reqClient.ContentLength = data.Length;<br />
  //<br />
  using (var post = reqClient.GetRequestStream())<br />
    post.Write(data, 0, data.Length);<br />
</code><code>  //<br />
  using (var res = (HttpWebResponse)reqClient.GetResponse())<br />
  using (var stIn = new StreamReader(res.GetResponseStream()))<br />
  {<br />
    var s = stIn.ReadToEnd();<br />
    //<br />
    var parts = s.Split('=');<br />
    token = parts[3];<br />
  }<br />
  //<br />
  return token;<br />
}</code></div>
<p>Para retornar consultas SQL, será necessário utilizar o token da autenticação no cabeçalho de uma chamada web semelhante a:</p>
<p><strong><a href="http://tables.googlelabs.com/api/query?sql=SELECT&amp;#8230" rel="nofollow">http://tables.googlelabs.com/api/query?sql=SELECT&amp;#8230</a>;</strong></p>
<p>Mas não se preocupe, o SQL Injection que vimos acima é possível realizar em POST.</p>
<p><strong>Exemplo (método para executar SQL no google fusion tables em C#):</strong></p>
<div><code>static string Execute(string email, string password, string query)<br />
{<br />
  string result;<br />
  //<br />
  var sql = string.Format("sql={0}", HttpUtility.UrlEncode(query));<br />
  //<br />
  var url_fusion_tables = @"http://tables.googlelabs.com/api/query";<br />
  //<br />
  var reqClient = (HttpWebRequest)WebRequest.Create(url_fusion_tables);<br />
  reqClient.Method = "POST";<br />
  reqClient.ContentType = "application/x-www-form-urlencoded";<br />
  //<br />
  var token = string.Format("Authorization: GoogleLogin auth={0}"<br />
  , GetToken(email, password));<br />
  //<br />
  reqClient.Headers.Add(token);<br />
  //<br />
  var data = Encoding.ASCII.GetBytes(sql);<br />
  reqClient.ContentLength = data.Length;<br />
  //<br />
  using (var post = reqClient.GetRequestStream())<br />
    post.Write(data, 0, data.Length);<br />
  //<br />
  using (var res = (HttpWebResponse)reqClient.GetResponse())<br />
  using (var stIn = new StreamReader(res.GetResponseStream()))<br />
    result = stIn.ReadToEnd();<br />
  //<br />
  return result;<br />
}</code></div>
<p>Métodos criados, vamos à execução.</p>
<p><strong>Exemplo:</strong></p>
<div><code>static void Main() {<br />
  var email = "mail@@gmail.com";<br />
  var password = "XXX";<br />
  //<br />
  var query = "SELECT ROWID, LastName, FirstName FROM 20108 LIMIT 10";<br />
  //<br />
  Console.Write(Execute(email, password, query));<br />
  Console.ReadKey();<br />
}</code></div>
<p>E por fim o resultado da query em formato CSV:</p>
<p><img loading="lazy" title="clip_image002" src="/blog/archive-media/7527163f1faeac68c9b3.jpg" alt="clip_image002" width="299" height="165" /></p>
<p>O nome da tabela pode ser conseguido a partir da url quando navegamos por uma tabela no Google Fusion Tables, como no exemplo abaixo 20108.</p>
<p><img loading="lazy" title="clip_image004" src="/blog/archive-media/93d51436019225f38626.jpg" alt="clip_image004" width="300" height="263" /></p>
<p>Espero que tenham gostado, mas antes de utilizar o Google Fusion Tables em qualquer projeto não esqueça conhecer um pouco mais sobre suas limitações.</p>
<p><strong>Maiores informações:<br />
</strong><a href="http://code.google.com/intl/pt-BR/apis/fusiontables/" target="_blank" rel="noopener noreferrer">http://code.google.com/intl/pt-BR/apis/fusiontables/</a></p>
<p><strong>Artigo Relacionado:</strong><br />
<a href="https://sqlfromhell.wordpress.com/2009/06/14/google-fusion-tables/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/06/14/google-fusion-tables/</a></p>