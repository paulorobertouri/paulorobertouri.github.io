> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<div>Você sabia que 100 é maior que 10, mas 100 é menor que 11, e mesmo que 1000 seja maior que 100, 1000 ainda será menor que 99? Não entendeu? Acha que estou ficando louco, então veja bem isso:</div>
<div>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td><strong>Comparação de texto</strong></td>
<td><strong>Comparação de valores numéricos</strong></td>
</tr>
<tr>
<td><img loading="lazy" src="/blog/archive-media/bd6be8c72af7759dbee3.jpg" alt="" width="271" height="418" /></td>
<td><img loading="lazy" src="/blog/archive-media/d81eda93ef9efbabd8f5.jpg" alt="" width="271" height="418" /></td>
</tr>
</tbody>
</table>
</div>
<p><strong>Não se trata de um bug</strong>, pois o algoritmo de comparação de textos compara caracteres por caracteres iniciando pela esquerda, isso quer dizer que “ANA BEATRIZ” é menor que “ANA PAULA” visto que “B” é menor que “P” (a mesma comparação utilizada pelo ORDER BY).</p>
<p>O fato do texto “10” ser menor que “9” pode soar meio estranho, mas o primeiro caractere dos dois textos diz que “1” é menor que “9”, logo o texto “10” é menor que “9”, mesmo que o valor numérico 10 seja menor que o valor numérico 9.</p>
<p>Para demonstrar melhor este fato, segue um esboço de como funciona o algoritmo de comparação de texto:</p>
<p><img loading="lazy" src="/blog/archive-media/4820ee75c04f0229f179.jpg" alt="" width="420" height="475" /></p>
<p>Muitos problemas podem surgir quando trabalhamos com campos do tipo texto que deveriam ser tratado como numéricos, como no caso da utilização da funções MIN/MAX ou até mesmo no ORDER BY, que pode ter resultados bem diferentes da comparação feita com valores numéricos:</p>
<p><img loading="lazy" src="/blog/archive-media/da3d1b5d52d19ab7e9a8.jpg" alt="" width="417" height="310" /></p>