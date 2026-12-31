> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>No SQL Server Denali CTP3 também foram lançadas algumas funções relacionadas à data e hora, sendo estas também bem úteis para o dia-a-dia dos DBAs e desenvolvedores.</p>
<p><strong>Gerando dados do tipo DATE, TIME, SMALLDATETIME e DATETIME</strong></p>
<p>O primeiro grupo de funções que apresentarei neste artigo são as funções DATEFORMPARTS, TIMEFROMPARTS, SMALLDATETIMEFROMPARTS e DATETIMEFROMPARTS, que permitem gerar dados do tipo DATE, TIME, SMALLDATETIME e DATETIME respectivamente com muita facilidade, exemplo:</p>
<p><img src="/blog/archive-media/a3ea434b949cd5f75064.png" alt="" /></p>
<p><strong>Gerando DATETIME2 e DATETIMEOFFSET</strong></p>
<p>No caso do uso de tipos de dados de data com muita precisão de milissegundos, teremos problemas com o DATETIME visto que ele não possui uma precisão tão boa, assim podemos utilizar DATETIME2 ou DATETIMEOFFSET, cujas precisões são configuráveis e precisas, por meio das funções DATETIME2FROMPARTS e DATETIMEOFFSETFROMPARTS respectivamente, exemplo:</p>
<p><img src="/blog/archive-media/dd63251e42a6e93ee696.png" alt="" /></p>
<p><strong>Função EOMONTH</strong></p>
<p>Também esta disponível a função EOMONTH ou “END OF MONTH” (fim do mês), que permite identificar o último dia do mês de uma data informada, exemplo:</p>
<p><img src="/blog/archive-media/a4170de76237b20541c0.png" alt="" /></p>
<p>Amanhã teremos mais um artigo sobre o SQL Server Denali CTP3!</p>