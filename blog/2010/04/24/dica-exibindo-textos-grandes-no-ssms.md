> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Penso que todos que já trabalharam com textos em colunas ou variáveis do tipo varchar(max), nvarchar(max), text e ntext, já se depararam no SSMS (SQL Server Management Studio) com um texto incompleto após um PRINT ou até mesmo na exibição das consultas.</p>
<p>Para simular uma situação, vou criar um texto absurdo com uma query from hell:</p>
<div><code>DECLARE @TEXT VARCHAR(MAX) = ''<br />
;WITH CTE AS (<br />
  SELECT 1 AS ID<br />
  UNION ALL<br />
  SELECT ID + 1<br />
  FROM CTE<br />
)<br />
SELECT TOP 10000 @TEXT = @TEXT<br />
+ CAST(NEWID() AS CHAR(36))<br />
+ ' : ' + CAST(ID AS VARCHAR)<br />
+ ' : ' + CAST(LEN(@TEXT) AS VARCHAR)<br />
+ CHAR(13)<br />
FROM CTE<br />
OPTION (MAXRECURSION 0)</code></div>
<p>Agora no PRINT, o que temos:</p>
<p><img loading="lazy" src="/blog/archive-media/2940a2fab100017fa6a8.jpg" alt="" width="421" height="346" /></p>
<p>E ai, cadê o texto? Ok, então apelar para o SELECT!</p>
<p><img loading="lazy" src="/blog/archive-media/19aa078bbcfbaec7d61a.jpg" alt="" width="421" height="346" /></p>
<p>E vamos copiar o resultado para outro lugar:</p>
<p><img loading="lazy" src="/blog/archive-media/0f1bc462d870398270a6.jpg" alt="" width="421" height="346" /></p>
<p>O texto esta incompleto!? Mas até um texto de um pouco mais de 43.625 caracteres (65.535, segundo as configurações do SSMS) não temos problemas, fora as linhas que não ficam organizadas…</p>
<p><img loading="lazy" src="/blog/archive-media/81b1fb6655988b53cd8f.jpg" alt="" width="500" height="291" /></p>
<p>Mas o que é aquele “XML data” nas configurações? Isso quer dizer que podemos tentar o XML? Ok, então vamos tentar… <strong>qualquer coisa apelar mais um pouco, aumentando o limite do XML nas configurações…</strong></p>
<p><img loading="lazy" src="/blog/archive-media/5e9198d85fbb5dc8c8b2.jpg" alt="" width="421" height="346" /></p>
<p>Só um clique no resultado…</p>
<p><img loading="lazy" src="/blog/archive-media/733a14bcc8e99896d213.jpg" alt="" width="421" height="346" /></p>
<p>Ei, 10000 linhas, algo superior a 526662 caracteres? Isso quer dizer deu certo? Na verdade +/-, pois alguns caracteres especiais podem causar problemas, assim a alternativa será utilizar outra sintaxe, que fará o encode destes caracteres (<a href="http://www.w3schools.com/tags/ref_ascii.asp" target="_blank" rel="noopener noreferrer">http://www.w3schools.com/tags/ref_ascii.asp</a>), exemplo:</p>
<p><img loading="lazy" src="/blog/archive-media/d3daad0e0cc805718fd9.jpg" alt="" width="421" height="346" /></p>
<p>Então pessoas, fica a sintaxe final e até a próxima semana!</p>
<div><code>SELECT @TEXT FOR XML PATH('')</code></div>