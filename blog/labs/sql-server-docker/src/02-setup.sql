SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.DockerProbe', N'U') IS NOT NULL
    DROP TABLE dbo.DockerProbe;
GO

CREATE TABLE dbo.DockerProbe
(
    ProbeId int IDENTITY(1, 1) NOT NULL CONSTRAINT PK_DockerProbe PRIMARY KEY,
    ProbeName nvarchar(80) NOT NULL,
    RecordedAtUtc datetime2 NOT NULL CONSTRAINT DF_DockerProbe_RecordedAtUtc DEFAULT SYSUTCDATETIME()
);
GO

INSERT INTO dbo.DockerProbe (ProbeName)
VALUES
    (N'Docker SQL Server container is healthy'),
    (N'Schema and seed data are reproducible');
GO

PRINT 'Setup complete: dbo.DockerProbe created with 2 deterministic rows.';
GO
