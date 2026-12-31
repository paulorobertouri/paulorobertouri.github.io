> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoal,</p>
<p>Finalmente tive tempo para respirar e escrever um artigo neste novo ano. Para este artigo, trago algo que normalmente me deparo quando se trabalha com muitas versões de bancos de dados, que é comparar a estrutura das tabelas entre versões de banco de dados ou até mesmo quando existem tabelas semelhantes dentro de um mesmo banco de dados. Desta forma, preparei algumas consultas que relacionam as colunas de tabelas semelhantes que estejam ou não no mesmo banco de dados, mas o conceito é facilmente aplicado para outros tipos de objetos como tabelas, chaves, índices e relacionamentos.</p>
<p>Para situações mais complexas recomendo a utilização de ferramentas como o <strong>Visual Studio Database Edition</strong> ou o<strong> RedGate</strong> SQL Compare e Data Compare. Mas como nem sempre é possível contar com estes recursos por não serem ferramentas gratuitas, sempre é bom ter algumas consultas para situações críticas ou verificações mais urgentes.</p>
<p>1. Colunas de uma tabela</p>
<p>Para identificar as colunas de uma tabela, é possível utilizar tanto<strong> INFORMATION_SCHEMA.COLUMNS</strong> ou<strong> sys.columns</strong> ou até mesmo <strong>sys.syscolumns</strong>, conforme abaixo:</p>
<div><code>SELECT *<br />
FROM INFORMATION_SCHEMA.COLUMNS<br />
WHERE [TABLE_NAME] = 'nome da tabela'<br />
</code></div>
<div><code>SELECT *<br />
FROM sys.columns<br />
WHERE [object_id] = OBJECT_ID('nome da tabela')<br />
</code></div>
<div><code>SELECT *<br />
FROM sys.syscolumns<br />
WHERE [id] = OBJECT_ID('nome da tabela')<br />
</code></div>
<p>2. Colunas diferentes entre duas tabelas</p>
<p>Nesta primeira consulta teremos como resultado as colunas diferentes entre duas tabelas, utilizando ‘FULL OUTER JOIN’ (<a href="https://sqlfromhell.wordpress.com/2009/09/15/trabalhando-com-join/" target="_blank" rel="noopener noreferrer">ver artigo</a>), tratando as diferenças no momento da seleção:</p>
<div><code>USE [AdventureWorks]<br />
GO<br />
SELECT<br />
 ISNULL(A.COLUMN_NAME, B.COLUMN_NAME)<br />
 AS [Tabela]<br />
,CASE WHEN A.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + B.TABLE_NAME<br />
 WHEN B.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + A.TABLE_NAME<br />
 ELSE 'OK' END<br />
 AS [Resultado]<br />
FROM<br />
(<br />
<span> SELECT COLUMN_NAME, TABLE_NAME<br />
 FROM INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME = 'Address'</span><br />
) A<br />
FULL OUTER JOIN<br />
(<br />
<span> SELECT COLUMN_NAME, TABLE_NAME<br />
 FROM INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME = 'AddressType'</span><br />
) B<br />
ON A.COLUMN_NAME = B.COLUMN_NAME<br />
GO<br />
</code></div>
<p>3. Colunas diferentes quando se utiliza schemas</p>
<p>Quando se utiliza a view sys.columns, informe dentro da função OBJECT_ID o nome do schema seguido do nome da tabela. No exemplo, é utilizado o schema ‘Person’:</p>
<div><code>USE [AdventureWorks]<br />
GO<br />
SELECT<br />
 ISNULL(A.[name], B.[name])<br />
 AS [Coluna]<br />
,CASE WHEN A.[name] IS NULL<br />
 THEN 'SOMENTE EM ' + B.[table]<br />
 WHEN B.[name] IS NULL<br />
  THEN 'SOMENTE EM ' + A.[table]<br />
 ELSE 'OK' END<br />
 AS [Resultado]<br />
FROM<br />
(<br />
 SELECT [name]<br />
 ,'[Person].[Address]' as [table]<br />
 FROM sys.columns<br />
 WHERE [object_id] = OBJECT_ID('<span>[Person].[Address]</span>')<br />
) A<br />
FULL JOIN<br />
(<br />
 SELECT [name]<br />
 ,'[Person].[AddressType]' as [table]<br />
 FROM sys.columns<br />
 WHERE [object_id] = OBJECT_ID('<span>[Person].[AddressType]</span>')<br />
) B<br />
ON A.[name] = B.[name]<br />
GO<br />
</code></div>
<p>Quando se utiliza INFORMATION_SCHEMA.COLUMNS, é necessário especificar ‘TABLE_SCHEMA’:</p>
<div><code>USE [AdventureWorks]<br />
GO<br />
SELECT<br />
 ISNULL(A.COLUMN_NAME, B.COLUMN_NAME)<br />
 AS [Tabela]<br />
,CASE WHEN A.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + B.TABLE_NAME<br />
 WHEN B.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + A.TABLE_NAME<br />
 ELSE 'OK' END<br />
 AS [Resultado]<br />
FROM<br />
(<br />
 SELECT COLUMN_NAME<br />
 ,TABLE_SCHEMA + '.' + TABLE_NAME AS TABLE_NAME<br />
 FROM INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME =<span> </span><span>'Address'<br />
</span> AND TABLE_SCHEMA =<span> 'Person'<br />
</span>) A<br />
FULL OUTER JOIN<br />
(<br />
 SELECT COLUMN_NAME<br />
 ,TABLE_SCHEMA + '.' + TABLE_NAME AS TABLE_NAME<br />
 FROM INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME =<span> </span><span>'AddressType'<br />
</span> AND TABLE_SCHEMA =<span> 'Person'<br />
</span>) B<br />
ON A.COLUMN_NAME = B.COLUMN_NAME<br />
GO<br />
</code></div>
<p>4. Colunas diferentes de tabelas de bancos de dados diferentes</p>
<p>A consulta para a situação mais comum no meu dia-a-dia, dois bancos de dados de versões diferentes. Observe que nos exemplos que é necessário especificar o banco de dados das views.</p>
<p>Utilizando <strong>sys.columns</strong>:</p>
<div><code>USE [master]<br />
GO<br />
SELECT<br />
 ISNULL(A.[name], B.[name])<br />
 AS [Coluna]<br />
,CASE WHEN A.[name] IS NULL<br />
 THEN 'SOMENTE EM ' + B.[table]<br />
 WHEN B.[name] IS NULL<br />
  THEN 'SOMENTE EM ' + A.[table]<br />
 ELSE 'OK' END<br />
 AS [Resultado]<br />
FROM<br />
(<br />
 SELECT [name]<br />
 ,'[AdventureWorks2008].[Person].[Address]' as [table]<br />
 FROM<span> [AdventureWorks2008]</span>.sys.columns<br />
 WHERE [object_id] = OBJECT_ID('<span>[AdventureWorks2008]</span>.[Person].[Address]')<br />
) A<br />
FULL JOIN<br />
(<br />
 SELECT [name]<br />
 ,'[AdventureWorks].[Person].[Address]' as [table]<br />
 FROM<span> [AdventureWorks]</span>.sys.columns<br />
 WHERE [object_id] = OBJECT_ID('<span>[AdventureWorks]</span>.[Person].[Address]')<br />
) B<br />
ON A.[name] = B.[name]<br />
GO</code></div>
<p>Utilizando <strong>INFORMATION_SCHEMA</strong>:</p>
<div><code>USE [master]<br />
GO<br />
SELECT<br />
 ISNULL(A.COLUMN_NAME, B.COLUMN_NAME)<br />
 AS [Tabela]<br />
,CASE WHEN A.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + B.TABLE_NAME<br />
 WHEN B.COLUMN_NAME IS NULL<br />
 THEN 'SOMENTE EM ' + A.TABLE_NAME<br />
 ELSE 'OK' END<br />
 AS [Resultado]<br />
FROM<br />
(<br />
 SELECT COLUMN_NAME<br />
 , TABLE_CATALOG + '.' + TABLE_SCHEMA + '.' + TABLE_NAME AS TABLE_NAME<br />
 FROM<span> [AdventureWorks2008]</span>.INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME = 'Address'<br />
 AND TABLE_SCHEMA = 'Person'<br />
) A<br />
FULL OUTER JOIN<br />
(<br />
 SELECT COLUMN_NAME<br />
 , TABLE_CATALOG + '.' + TABLE_SCHEMA + '.' + TABLE_NAME AS TABLE_NAME<br />
 FROM<span> [AdventureWorks]</span>.INFORMATION_SCHEMA.COLUMNS<br />
 WHERE TABLE_NAME = 'Address'<br />
 AND TABLE_SCHEMA = 'Person'<br />
) B<br />
ON A.COLUMN_NAME = B.COLUMN_NAME<br />
GO<br />
</code></div>
<p>Eu tinha preparado algumas consultas mais complexas para comparação e merge de bancos, mas creio que somente com o conceito utilizado das consultas acima, seja possível desenvolver consultas para outros tipos de comparação.</p>
<p>Espero que tenham gostado, até o próximo artigo!</p>