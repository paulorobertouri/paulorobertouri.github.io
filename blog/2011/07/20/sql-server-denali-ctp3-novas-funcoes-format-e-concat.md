> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Continuando a relação das novas funções que estão disponíveis no SQL Server Denali, temos a função FORMAT, que permite maior flexibilidade na formatação de dados e a função CONCAT que facilita questões de concatenação de dados para o formato de texto.</p>
<p><strong>Função FORMAT<br />
</strong></p>
<p>A função FORMAT, como as novas funções PARSE e TRY_PARSE tratadas no artigo anterior, é mais uma das que herdaram as questões de cultura da .NET Framework (ex.: pt-BR, en-US, fr-FR) e também pode ser uma alternativa para substituir a função CONVERT e CAST quem questões que exijam mais flexibilidade para formatação.</p>
<p>Para o primeiro exemplo, temos a flexibilidade de formatar valores numéricos e decimais, contando também com aspectos de cultura (opcional):</p>
<p><img src="/blog/archive-media/56215c71d4459e40ee07.png" alt="" /></p>
<p>Outro recurso que poderá auxiliar muito quem trabalha com projetos internacionais, são as formatações monetárias:</p>
<p><img src="/blog/archive-media/22a87f9c35dca6b728bc.png" alt="" /></p>
<p>E as formatações de data/hora baseada em alguma cultura ou a partir de um formato explícito:</p>
<p><img src="/blog/archive-media/d18443e7ba1dc6778923.png" alt="" /></p>
<p>Mais informações para entender como utilizar as expressões de formatação:<br />
<a href="http://msdn.microsoft.com/en-us/library/26etazsy.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/26etazsy.aspx</a></p>
<p><strong>Função CONCAT<br />
</strong></p>
<p>Não vou ser hipócrita de dizer que a nova função CONCAT é uma daquelas funções que você não viveria sem, mas ainda sim é uma função que pode ser útil, além de evitar os tradicionais problemas com conversão de dados:</p>
<p><img src="/blog/archive-media/f7b6dac22c9f1d0c3a22.png" alt="" /></p>
<p>E ainda funciona bem sem ter problemas com a configuração CONCAT_NULL_YIELDS_NULL, que já tinha me dado alguns traumas com concatenação simples de texto (+), exemplo:</p>
<p><img src="/blog/archive-media/e5ac7eaa0ef79433be9e.png" alt="" /></p>