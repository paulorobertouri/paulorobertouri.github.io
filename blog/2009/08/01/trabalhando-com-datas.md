> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Durante todos os dias me deparo com muitas queries trabalhando com datas, principalmente em T-SQL, algumas bem complexas e outras simples, que muita gente ainda insiste em complicar. O MVP <a href="http://gustavomaiaaguiar.spaces.live.com/blog/" target="_blank" rel="noopener noreferrer">Gustavo Maia Aguiar</a> trabalhou alguns tópicos neste sentido no seu blog, mas o meu objetivo é trabalhar do mais simples (formato da data) até passear um pouco em cálculos complexos com datas nos próximos tópicos.</p>
<p>Neste primeiro post demonstrarei como formatar campos e variáveis do tipo DATETIME para dia/mês/ano, utilizando a função Convert. O motivo de trabalhar isso é pelo fato de encontrar muitas vezes, algo assim:</p>
<div>
<div>Cabeçalho para demonstrações:</div>
<p><code>DECLARE @data DATETIME<br />
SET @data = GETDATE()</code></p>
</div>
<div>
<div>Não faça isso:</div>
<p><code>SELECT CAST(DAY(@data), VARCHAR) + '/' + CAST(MONTH(@data), VARCHAR) + '/' + CAST(YEAR(@data), VARCHAR)</code></p>
</div>
<p>E até mesmo algumas coisas assim:</p>
<div>
<div>Também não faça isso:</div>
<p><code>SELECT<br />
  (CASE WHEN DAY(@data) &gt; 9<br />
    THEN ''<br />
    ELSE '0'<br />
   END) +<br />
CAST(DATE(@data) AS VARCHAR) +<br />
  (CASE WHEN MONTH(@data) &gt; 9<br />
    THEN '/'<br />
    ELSE '/0'<br />
   END) +<br />
CAST(MONTH(@data) AS VARCHAR) +<br />
  '/' +<br />
CAST(YEAR(@data) AS VARCHAR)</code></p>
</div>
<p>Se o objetivo era demonstrar o conhecimento em lógica, realmente os dois exemplos acima já me impressionam, pois não é qualquer um que chega a este raciocínio. Mas vamos para a versão que chamo de forma elegante:</p>
<div><code>SELECT CONVERT(VARCHAR, @data, 103)</code></div>
<p>Gostou da simplicidade, dê uma olhada no tópico de CAST e CONVERT da biblioteca do MSDN, que possui uma relação gigante de formatos possíveis.<br />
<a href="http://msdn.microsoft.com/en-us/library/ms187928.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms187928.aspx</a></p>