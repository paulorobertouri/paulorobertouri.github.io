SET NOCOUNT ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.XQueryDocumentProbe', N'U') IS NOT NULL
    DROP TABLE dbo.XQueryDocumentProbe;
GO

PRINT 'Cleanup complete: dbo.XQueryDocumentProbe removed.';
GO
