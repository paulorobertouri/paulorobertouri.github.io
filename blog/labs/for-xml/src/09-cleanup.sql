SET NOCOUNT ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.ForXmlProduct', N'U') IS NOT NULL
    DROP TABLE dbo.ForXmlProduct;
IF OBJECT_ID(N'dbo.ForXmlCategory', N'U') IS NOT NULL
    DROP TABLE dbo.ForXmlCategory;
GO

PRINT 'Cleanup complete: dbo.ForXmlProduct and dbo.ForXmlCategory removed.';
GO
