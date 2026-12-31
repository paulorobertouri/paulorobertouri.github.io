> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>No artigo anterior (<a href="https://sqlfromhell.wordpress.com/2011/04/12/change-tracking-overview/">Change Tracking – Overview</a>), tivemos uma visão geral do Change Tracking, feature presente no SQL Server 2008 e superiores.</p>
<p>Neste, teremos a demonstração desta feature, desde a configuração e operações básicas á sincronização de um ambiente replicado (sem a utilização do Sync Framework).</p>
<p>Como primeiro passo, vamos criar primeiramente um banco de dados. Em seguida, habilitar “Change Tracking” e “Snapshot Isolation” (este último, recomendável para o processo de sincronização dos dados).</p>
<p><img src="/blog/archive-media/69d71637c1473ef63372.png" alt="" /></p>
<p>Criamos uma tabela com alguns dados, e habilitamos o Change Trancking para monitorá-la:</p>
<p><img src="/blog/archive-media/d2be015f896b5392587b.png" alt="" /></p>
<p>Obtendo a versão inicial do banco de dados e a versão após INSERT/UPDATE/DELETE de alguns registos:</p>
<p><img src="/blog/archive-media/c0f17472f544a88ec7c4.png" alt="" /></p>
<p>Obtendo informações sobre o que foi alterado na tabela “Salarios” a partir da versão “0”:</p>
<p><img src="/blog/archive-media/ea15e129b08bda08b69f.png" alt="" /></p>
<p>Relacionando os registros alterados por meio de um LEFT JOIN:</p>
<p><img src="/blog/archive-media/f117f3b9d8993f654333.png" alt="" /></p>
<p><strong>Obtendo mais informações:<br />
</strong></p>
<p>Identificando qual a coluna atualizada numa operação de UPDATE (no caso, a coluna “Salario” foi atualizada):</p>
<p><img src="/blog/archive-media/6b8c79f08808a9949946.png" alt="" /></p>
<p>Utilizando Change Context, para adicionar informações sobre a alteração realizada (no caso, PDV0029).</p>
<p><img src="/blog/archive-media/3c2694a85b6eaf491619.png" alt="" /></p>
<p><strong>Replicando e sincronizando ambientes<br />
</strong></p>
<p>Agora veremos um exemplo simples de ambiente replicado que após algumas alterações será sincronizado.</p>
<p>O primeiro passo, criar um repositório para identificar a versão inicial do ambiente no momento da importação dos dados, e outro repositório, onde ficarão estes dados.</p>
<p><img src="/blog/archive-media/ac70e4ac277db687e9df.png" alt="" /></p>
<p>Importação dos dados (lembrando de utilizar uma transação neste processo):</p>
<p><img src="/blog/archive-media/5cb3c5c6a3b3ecbbac75.png" alt="" /></p>
<p>Realizando algumas operações na tabela original:</p>
<p><img src="/blog/archive-media/e95333b10fe0f66e4dba.png" alt="" /></p>
<p>Versão do banco de dados e versão dos dados replicados:</p>
<p><img src="/blog/archive-media/c0b4c8e9864fe29c1314.png" alt="" /></p>
<p>Identificando as operações realizadas entre o banco de dados e o ambiente replicado:</p>
<p><img src="/blog/archive-media/67e84928b58b8552ca14.png" alt="" /></p>
<p>Exemplo simples de sincronização dos dois ambientes:</p>
<p><img src="/blog/archive-media/c904936008b252577363.png" alt="" /></p>
<p>Verificando a ressincronização:</p>
<p><img src="/blog/archive-media/6d6e93facc64b79b853d.png" alt="" /></p>
<p><strong>Finishing<br />
</strong></p>
<p>Finalizando a demonstração, desabilitando o Change Tracking e excluindo o banco de dados:</p>
<p><img src="/blog/archive-media/6050f9de8463acb1a411.png" alt="" /></p>
<p><strong>Script Completo<br />
</strong></p>
<pre class="brush: sql; notranslate">
-- CT
USE [master]
GO

CREATE DATABASE CT_Demo
GO

USE CT_Demo
GO

ALTER DATABASE CT_Demo
SET CHANGE_TRACKING = ON (CHANGE_RETENTION = 2 DAYS, AUTO_CLEANUP = ON)
GO

ALTER DATABASE CT_Demo
SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

CREATE TABLE Salarios (
	Codigo INT IDENTITY PRIMARY KEY,
	Empregado VARCHAR(50) NOT NULL,
	Salario MONEY,
	SalarioAnterior MONEY NULL
)
GO

INSERT INTO Salarios VALUES
('José', 1800, NULL),
('Maria', 1500, NULL),
('João', 1100, NULL)
GO

ALTER TABLE Salarios
ENABLE CHANGE_TRACKING WITH(TRACK_COLUMNS_UPDATED = ON)
GO

SELECT CHANGE_TRACKING_CURRENT_VERSION();
GO

INSERT INTO Salarios VALUES
('Pedro', 1800, NULL)
GO

UPDATE Salarios
SET Salario = 2100,
SalarioAnterior = Salario
WHERE Empregado = 'José'
GO

DELETE Salarios
WHERE Empregado = 'João'
GO

SELECT CHANGE_TRACKING_CURRENT_VERSION();
GO

DECLARE @SINC BIGINT
SET @SINC = 0

SELECT *
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
GO

DECLARE @SINC BIGINT
SET @SINC = 0

SELECT S.*, CT.*
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
LEFT JOIN Salarios S
ON S.Codigo = CT.Codigo
GO

DECLARE @SINC BIGINT
SET @SINC = 0

DECLARE @SalarioColumnId INT
SET @SalarioColumnId = COLUMNPROPERTY(
		OBJECT_ID('Salarios'),
		'Salario',
		'ColumnId'
	)

DECLARE @EmpregadoColumnId INT
SET @EmpregadoColumnId = COLUMNPROPERTY(
		OBJECT_ID('Salarios'),
		'Empregado',
		'ColumnId'
	)

SELECT
SalarioAlterado =
	CHANGE_TRACKING_IS_COLUMN_IN_MASK(@SalarioColumnId, CT.SYS_CHANGE_COLUMNS),
EmpregadoAlterado =
	CHANGE_TRACKING_IS_COLUMN_IN_MASK(@EmpregadoColumnId, CT.SYS_CHANGE_COLUMNS),
CT.*
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
WHERE SYS_CHANGE_OPERATION = 'U'
GO

DECLARE @ID VARBINARY(128) = CAST('PDV0029' AS VARBINARY)

;WITH CHANGE_TRACKING_CONTEXT(@ID)

INSERT INTO Salarios VALUES
('Heitor', 850, 650)

DECLARE @SINC BIGINT
SET @SINC = 0

SELECT
CAST(CT.SYS_CHANGE_CONTEXT AS VARCHAR),
S.*,
CT.*
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
LEFT JOIN Salarios S
ON S.Codigo = CT.Codigo
GO

CREATE TABLE SalariosVersao (Versao BIGINT)
GO

CREATE TABLE SalariosCopy (
	Codigo INT PRIMARY KEY,
	Empregado VARCHAR(50) NOT NULL,
	Salario MONEY,
	SalarioAnterior MONEY NULL
)
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRAN

INSERT INTO SalariosVersao
VALUES (CHANGE_TRACKING_CURRENT_VERSION())

INSERT INTO SalariosCopy
SELECT * FROM Salarios

COMMIT TRAN

GO

INSERT INTO Salarios VALUES
('Carlos', 1000, 980)
GO

DELETE Salarios
WHERE Empregado = 'Heitor'
GO

UPDATE Salarios
SET Salario = 2200,
SalarioAnterior = Salario
WHERE Empregado = 'José'
GO

SELECT CHANGE_TRACKING_CURRENT_VERSION();

SELECT Versao FROM SalariosVersao
GO

DECLARE @SINC BIGINT
SELECT @SINC = Versao FROM SalariosVersao

SELECT
CAST(CT.SYS_CHANGE_CONTEXT AS VARCHAR),
S.*,
CT.*
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
LEFT JOIN Salarios S
ON S.Codigo = CT.Codigo
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRAN

DECLARE @SINC BIGINT
SELECT @SINC = Versao FROM SalariosVersao

DELETE S
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
LEFT JOIN SalariosCopy S
ON S.Codigo = CT.Codigo
WHERE SYS_CHANGE_OPERATION IN ('U', 'D')

INSERT INTO SalariosCopy
SELECT S.*
FROM CHANGETABLE(CHANGES Salarios, @SINC) AS CT
LEFT JOIN Salarios S
ON S.Codigo = CT.Codigo
WHERE CT.SYS_CHANGE_OPERATION IN ('I', 'U')

UPDATE SalariosVersao
SET Versao = CHANGE_TRACKING_CURRENT_VERSION()

COMMIT TRAN

SELECT *
FROM Salarios

SELECT *
FROM SalariosCopy

GO

ALTER TABLE Salarios
DISABLE CHANGE_TRACKING
GO

ALTER DATABASE CT_Demo
SET CHANGE_TRACKING = OFF
GO

USE [master]
GO

DROP DATABASE CT_Demo
GO
</pre>