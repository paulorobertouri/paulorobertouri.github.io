SET NOCOUNT ON;
USE msdb;
GO

IF EXISTS (SELECT 1 FROM sys.routes WHERE name = N'SfhInitiatorRoute')
    DROP ROUTE SfhInitiatorRoute;
IF EXISTS (SELECT 1 FROM sys.routes WHERE name = N'SfhTargetRoute')
    DROP ROUTE SfhTargetRoute;
GO

USE master;
GO

ALTER DATABASE SfhInitiator SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
ALTER DATABASE SfhTarget SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE IF EXISTS SfhInitiator;
DROP DATABASE IF EXISTS SfhTarget;
GO

PRINT 'Cleanup complete: cross-database lab databases removed.';
GO
