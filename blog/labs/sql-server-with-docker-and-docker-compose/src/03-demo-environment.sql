SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

SELECT
    CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(30)) AS ProductVersion,
    CAST(SERVERPROPERTY('Edition') AS nvarchar(50)) AS Edition,
    DB_NAME() AS CurrentDatabase;

SELECT
    ProbeId,
    ProbeName
FROM dbo.DockerProbe
ORDER BY ProbeId;
GO
