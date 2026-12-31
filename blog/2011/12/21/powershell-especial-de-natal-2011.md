> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas,</p>
<p>Seguindo tradição do blog, pelo terceiro Natal consecutivo, estava planejando algo bem diferente dos anos anteriores, e em conversas com o <a href="https://twitter.com/WilliamPietro">@WilliamPietro</a>, tivemos a ideia de criar um script de PowerShell especial para esta data.</p>
<p>Abaixo o script:</p>
<pre class="brush: powershell; notranslate">$a = (Get-Host).UI.RawUI
$a.WindowTitle = "PowerShell - Especial de Natal"
$b = $a.WindowSize
$b.Width = 18
$b.Height = 12
$a.WindowSize = $b

$c = "        .`n       .#.`n      .###.`n     .#%##%.`n    .%##%###.`n   .##%###%##.`n  .#%###%##%##.`n        #`n        #`n"

1..300 | % {
	$a.BackgroundColor = "darkgreen"
	$a.ForegroundColor = "white"
	cls
	Write-Host $c
	Write-Host "    HO HO HO"
	Wait-Event -timeout 1
	$a.BackgroundColor = "red"
	$a.ForegroundColor = "white"
	cls
	Write-Host $c
	Write-Host "   Feliz Natal"
	Wait-Event -timeout 1
}
</pre>
<p>Resultado, durante aproximadamente 10 minutos a tela do PowerShell exibirá de forma alternada as seguintes mensagens:</p>
<p><img src="/blog/archive-media/5aabd112c3f324f98ba6.png" alt="" /><img src="/blog/archive-media/75fc066235e0bde449a9.png" alt="" /></p>
<p>Boas festas, e que tenhamos um ótimo 2012!</p>
<p><strong>Artigos relacionados: </strong></p>
<p><a title="Spatial Data: STGeomFromText" href="https://sqlfromhell.wordpress.com/2009/12/13/spatial-data-stgeomfromtext/" target="_blank" rel="noopener noreferrer">Artigo de Natal de 2009</a></p>
<p><a title="Um pouco de Google Maps neste Natal" href="https://sqlfromhell.wordpress.com/2010/12/21/um-pouco-de-google-maps-neste-natal/" target="_blank" rel="noopener noreferrer">Artigo de Natal de 2010</a></p>