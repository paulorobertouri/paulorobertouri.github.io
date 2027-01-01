SET NOCOUNT ON;
IF DB_ID(N'SqlFromHellLab') IS NULL
BEGIN
    CREATE DATABASE SqlFromHellLab;
END;
GO

USE SqlFromHellLab;
GO

PRINT 'Bootstrap ready: database SqlFromHellLab is online.';
GO
