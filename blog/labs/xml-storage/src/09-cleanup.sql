SET NOCOUNT ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.XmlDocumentProbe', N'U') IS NOT NULL
    DROP TABLE dbo.XmlDocumentProbe;
GO

PRINT 'Cleanup complete: dbo.XmlDocumentProbe and its XML indexes removed.';
GO
