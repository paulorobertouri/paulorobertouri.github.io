SET NOCOUNT ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.DockerProbe', N'U') IS NOT NULL
    DROP TABLE dbo.DockerProbe;
GO

PRINT 'Cleanup complete: dbo.DockerProbe removed.';
GO
