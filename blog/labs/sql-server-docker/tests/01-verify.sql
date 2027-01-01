SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @ProbeCount int = (SELECT COUNT(*) FROM dbo.DockerProbe);

IF @ProbeCount <> 2
    THROW 50001, 'FAIL: Expected 2 rows in dbo.DockerProbe.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.DockerProbe
    WHERE ProbeName = N'Docker SQL Server container is healthy'
)
    THROW 50002, 'FAIL: Missing expected health probe row.', 1;

PRINT 'PASS: SQL Server 2022 container connectivity verified.';
PRINT 'PASS: Deterministic schema and 2 probe rows verified.';
GO
