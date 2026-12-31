> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nesta segunda aula veremos como trabalhar com tipos de dados para armazenar <a title="Introdução ao SQL Server – Aula 2.1" href="https://sqlfromhell.wordpress.com/2013/02/14/introducao-ao-sql-server-aula-2-1/">Texto</a> e Data.</p>
<h2>Data/Hora</h2>
<p>Armazenar data no banco de dados requer saber o intervalo de data/hora que se pretende armazenar e também a precisão desejada.</p>
<p>Os tipos <strong>DataTime</strong>, <strong>DataTime2</strong> e <strong>SmallDataTime</strong> permitem armazenar datas e horas com intervalos específicos.</p>
<p><em>Datetime (8 bytes) de 1753-01-01 a 9999-12-31<br />
</em><em>Datetime2 (6-8 bytes) de 0001-01-01 a 9999-12-31<br />
</em><em>SmallDateTime (4 bytes) de 1900-01-01 a 2079-06-06</em></p>
<p>Já o tipo <strong>DateTimeOffset</strong>, permite armazenar datas e horas e também o UTC (fuso horário) da localidade em questão, permitindo cálculos precisos para sistemas que trabalham com mais de um fuso horário.</p>
<p><em>DateTimeOffset (8-10 bytes) 0001-01-01 a 9999-12-31</em></p>
<p>Para situações que se deseja somente armazenar data ou somente hora, existem os tipos <strong>Date</strong> e <strong>Time</strong>, reduzindo em alguns bytes o tamanho dos dados a serem armazenados.</p>
<p><em>Date (1-3 bytes) de 0001-01-01 a 9999-12-31</em><br />
<em>Time (3-5 bytes) de 00:00:00.0000000 a 23:59:59.9999999</em></p>