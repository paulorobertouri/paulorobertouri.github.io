> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Pessoal, no <a href="https://sqlfromhell.wordpress.com/2009/08/08/trabalhando-com-datas-extraindo-informacoes/" target="_blank" rel="noopener noreferrer">último post</a> relacionei funções para trabalhar com campos do tipo data, acabei recebendo um bom feedback e algumas perguntas sobre como relacionar todos os meses ou dias da semana por meio de query. Para responder estas perguntas, relacionei formas de gerar listas com os meses e dias da semana por meio de CTE.</p>
<p>Nestas duas primeiras queries, faço uso de um CTE recursivo básico, com as funções DATENAME e DATEADD e a instrução SET LANGUAGE para definir o idioma ‘Brasileiro’. Estas queries são bem mais simples e tornam mais fácil trazer novos campos. </p>
<p><em>Tips:<br />
1: Os campos de data quando somados a tipos inteiros, adicionam o valor dos inteiros em dias.<br />
2: A função DATEADD simplifica a adição de outros quantitativos como meses, horas e anos.<br />
3: O inteiro ‘0’ (zero) quando convertido para data se torna ‘1900-01-01 00:00:00.000’, uma segunda-feira.<br />
4: O inteiro ‘-1’ quando convertido para data se torna ‘1899-12-31 00:00:00.000’, um domingo. </em></p>
<p>Gerando uma lista de meses:</p>
<div><code>SET LANGUAGE 'Brazilian'<br />
;WITH Meses AS<br />
(<br />
  SELECT 1 AS IdMes, DATENAME(MONTH, 0) AS NomeMes<br />
  UNION ALL<br />
  SELECT IdMes + 1, DATENAME(MONTH, DATEADD(MONTH, IdMes, 0))<br />
  FROM Meses<br />
  WHERE IdMes &lt; 12<br />
)<br />
SELECT * FROM Meses</code></div>
<p>Gerando uma lista de dias da semana começando pelo domingo:</p>
<div><code>SET LANGUAGE 'Brazilian'<br />
;WITH DiaSemana AS<br />
(<br />
  SELECT 1 AS idDSe, DATENAME(WEEKDAY, <span>-1</span>) AS nomeDSe<br />
  UNION ALL<br />
  SELECT idDSe + 1, DATENAME(WEEKDAY, <span>idDSe -1</span>)<br />
  FROM DiaSemana<br />
  WHERE idDSe &lt; 7<br />
)<br />
SELECT idDSe, nomeDSe FROM DiaSemana</code></div>
<p>Ou pela Segunda-Feira:</p>
<div><code>SET LANGUAGE 'Brazilian'<br />
;WITH DiaSemana AS<br />
(<br />
  SELECT 1 AS idDSe, DATENAME(WEEKDAY, <span>0</span>) AS nomeDSe<br />
  UNION ALL<br />
  SELECT idDSe + 1, DATENAME(WEEKDAY, <span>idDSe</span>)<br />
  FROM DiaSemana<br />
  WHERE idDSe &lt; 7<br />
)<br />
SELECT idDSe, nomeDSe FROM DiaSemana</code></div>
<p>Nas duas próximas queries, avanço um pouco a complexidade das CTEs, utilizando a view syslanguage e uma CTE de Split que modifiquei do site do <a href="http://thiagozavaschi.spaces.live.com/blog/cns!8DE5A8EFC1819ECA!277.entry" target="_blank" rel="noopener noreferrer">Zavaschi</a>. Elas realmente se diferenciam pelo campo utilizado da syslanguages facilitando alterações neste sentido.</p>
<p>Gerando uma lista dos meses:</p>
<div><code>DECLARE @Texto VARCHAR(8000),<br />
        @Delimitador CHAR<br />
SET @Texto = (<span>SELECT months FROM sys.syslanguages WHERE alias = 'Brazilian'</span>)<br />
SET @Delimitador = ','<br />
;WITH _SPLIT(ID, _INDEX, _LENGTH) AS<br />
(<br />
  SELECT<br />
    1,<br />
    1,<br />
    CHARINDEX(@Delimitador, @Texto + @Delimitador)<br />
UNION ALL<br />
  SELECT<br />
    ID + 1,<br />
    _LENGTH + 1,<br />
    CHARINDEX(@Delimitador, @Texto + @Delimitador, _LENGTH + 1)<br />
  FROM _SPLIT<br />
  WHERE CHARINDEX(@Delimitador, @Texto + @Delimitador, _LENGTH + 1) &lt;&gt; 0<br />
)<br />
, Meses (idMes, nomeMes) AS<br />
(<br />
  SELECT<br />
    ID,<br />
    SUBSTRING(@Texto, _INDEX, _LENGTH - _INDEX)<br />
  FROM _SPLIT<br />
)<br />
SELECT idMes, nomeMes FROM Meses</code></div>
<p>Gerando uma lista de dias da semana:</p>
<div><code>DECLARE @Texto VARCHAR(8000),<br />
        @Delimitador CHAR<br />
SET @Texto = (<span>SELECT days FROM sys.syslanguages WHERE alias = 'Brazilian'</span>)<br />
SET @Delimitador = ','<br />
;WITH _SPLIT(ID, _INDEX, _LENGTH) AS<br />
(<br />
  SELECT<br />
    1,<br />
    1,<br />
    CHARINDEX(@Delimitador, @Texto + @Delimitador)<br />
UNION ALL<br />
  SELECT<br />
    ID + 1,<br />
    _LENGTH + 1,<br />
    CHARINDEX(@Delimitador, @Texto + @Delimitador, _LENGTH + 1)<br />
  FROM _SPLIT<br />
  WHERE CHARINDEX(@Delimitador, @Texto + @Delimitador, _LENGTH + 1) &lt;&gt; 0<br />
)<br />
, DiaSemana (idDSe, nomeDSe) AS<br />
(<br />
  SELECT<br />
    ID,<br />
    SUBSTRING(@Texto, _INDEX, _LENGTH - _INDEX)<br />
  FROM _SPLIT<br />
)<br />
SELECT idDSe, nomeDSe FROM DiaSemana</code></div>
<p>Eu espero que elas respondam as necessidades que venham a aparecer!</p>
<p>Não se esqueçam de comentar!</p>