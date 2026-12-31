> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoal!</p>
<p>Continuando o tópico “trabalhando com datas”, continuarei a relacionar algumas dificuldades com extrair informações de tipos DATETIME.</p>
<p>Função responsável por obter a data e hora atual:</p>
<div><code>GETDATE()<br />
<span>Ou</span><br />
CURRENT_TIMESTAMP</code></div>
<p>Outras funções utilizadas para obter de pequenos fragmentos de datas como ano, hora, dia:</p>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td><strong>Função</strong></td>
<td><strong>Exemplo</strong></td>
</tr>
<tr>
<td><strong>DAY</strong></td>
<td>SELECT DAY(GETDATE())</td>
</tr>
<tr>
<td><strong>MONTH</strong></td>
<td>SELECT MONTH(GETDATE())</td>
</tr>
<tr>
<td><strong>YEAR</strong></td>
<td>SELECT YEAR(GETDATE())</td>
</tr>
</tbody>
</table>
<p><em>Obs.: As três funções acima não funcionam em SQL CE.</em></p>
<p>Para obter informações sobre dia de semana, hora, minuto, segundo e outras, não é possível pelas três funções acima, sendo necessário utilizar a função DATEPART, exemplo:</p>
<div><code>SELECT DATEPART(YEAR, GETDATE())<br />
SELECT DATEPART(MONTH, GETDATE())<br />
SELECT DATEPART(WEEKDAY, GETDATE())<br />
SELECT DATEPART(DAY, GETDATE())<br />
SELECT DATEPART(HOUR, GETDATE())<br />
SELECT DATEPART(MINUTE, GETDATE())<br />
SELECT DATEPART(SECOND, GETDATE())</code></div>
<p>Na biblioteca do MSDN, também existe uma relação de todas as dateparts possíveis:<br />
<a href="http://msdn.microsoft.com/en-us/library/ms174420.aspx">http://msdn.microsoft.com/en-us/library/ms174420.aspx</a></p>
<p>Também existe a função DATENAME, que retorna, quando possível, o nome do mês ou do dia da semana, exemplo:</p>
<div><code>SELECT DATENAME(MONTH, GETDATE())<br />
SELECT DATENAME(WEEKDAY, GETDATE())</code></div>
<p>Pequeno detalhe, se o servidor estiver no idioma inglês será necessário utilizar a seguinte instrução:</p>
<div><code>SET LANGUAGE 'Brazilian'<br />
<span>Ou</span><br />
SET LANGUAGE 'Portuguese'</code></div>
<p><em>Obs.: No SQL Server, o idioma Brasileiro existe e funciona melhor que o português, exemplo:</em></p>
<div><code>SET LANGUAGE 'Portuguese'<br />
SELECT DATENAME(MONTH, GETDATE()), DATENAME(WEEKDAY, GETDATE())<br />
<span>Ou</span><br />
SET LANGUAGE 'Brazilian'<br />
SELECT DATENAME(MONTH, GETDATE()), DATENAME(WEEKDAY, GETDATE())</code></div>
<p>A relação dos idiomas possíveis pode ser conseguida pela view:</p>
<div><code>SELECT * FROM syslanguages</code></div>
<p>Somente para completar o post anterior, abaixo as funções para pegar dia/mês/ano e hora:minuto:segundo:</p>
<div><code>SELECT CONVERT(VARCHAR(8),GETDATE(),103)<br />
SELECT CONVERT(VARCHAR(8),GETDATE(),108)</code></div>
<p>E o diferencial de trabalhar com SQL Server 2008, onde existem os tipos DATE e TIME, sendo possível obter estas informações até mesmo por um simples cast:<strong> </strong></p>
<div><code>SELECT CAST(GETDATE() AS DATE)<br />
SELECT CAST(GETDATE() AS TIME)</code></div>
<p>(at. <a href="http://blog.sqlauthority.com/2009/08/06/sql-server-get-time-in-hourminute-format-from-a-datetime-get-date-part-only-from-datetime/">http://blog.sqlauthority.com/2009/08/06/sql-server-get-time-in-hourminute-format-from-a-datetime-get-date-part-only-from-datetime/</a> )</p>
<p>Pessoal, então finalizando este post, agradeço as visitas nestes quatro primeiros meses de blog que têm me animado bastante a continuar escrevendo, principalmente os emails e comentários que tenho recebido.</p>
<p>Até o próximo post!</p>