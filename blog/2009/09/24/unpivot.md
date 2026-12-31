> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Criando a tabela para a demonstração:</p>
<div><code>CREATE TABLE TAB (CentroDeCusto VARCHAR(100), Pedido VARCHAR(4))<br />
GO<br />
INSERT INTO TAB<br />
VALUES ('0012/0258/0255','0222')<br />
GO<br />
INSERT INTO TAB<br />
VALUES ('0032/6369/5255/8541','0223')<br />
GO<br />
</code></div>
<p>Para SQL Server 2005 e 2008, criando uma função de split:</p>
<div><code>CREATE FUNCTION SPLIT (@Texto VARCHAR(100), @Delimitador CHAR)<br />
RETURNS @Resultado TABLE<br />
(<br />
Final VARCHAR(100) NOT NULL<br />
)<br />
AS<br />
BEGIN<br />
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
, _SPLIT2 (Id, Valores) AS<br />
(<br />
SELECT<br />
ID,<br />
SUBSTRING(@Texto, _INDEX, _LENGTH - _INDEX)<br />
FROM _SPLIT<br />
)<br />
INSERT INTO @Resultado<br />
SELECT Valores FROM _SPLIT2<br />
RETURN<br />
END;<br />
GO<br />
</code></div>
<p>Para SQL Server 2005 e 2008, executando utilizando CROSS APPLY:</p>
<div><code>SELECT TAB2.Final AS CentroDeCusto, TAB.Pedido<br />
FROM TAB<br />
CROSS APPLY (SELECT Final FROM SPLIT(CentroDeCusto, '/')) AS TAB2<br />
</code></div>