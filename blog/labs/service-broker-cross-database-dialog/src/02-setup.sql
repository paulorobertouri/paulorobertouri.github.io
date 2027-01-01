SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE master;
GO

ALTER DATABASE SfhInitiator SET ENABLE_BROKER WITH ROLLBACK IMMEDIATE;
ALTER DATABASE SfhTarget SET ENABLE_BROKER WITH ROLLBACK IMMEDIATE;
ALTER DATABASE SfhInitiator SET TRUSTWORTHY ON;
ALTER DATABASE SfhTarget SET TRUSTWORTHY ON;
GO

USE SfhInitiator;
GO

IF OBJECT_ID(N'dbo.CrossDatabaseResponse', N'U') IS NOT NULL
    DROP TABLE dbo.CrossDatabaseResponse;
GO

CREATE TABLE dbo.CrossDatabaseResponse
(
    ResponseId int IDENTITY(1,1) PRIMARY KEY,
    CorrelationKey nvarchar(50) NOT NULL,
    ResponseValue nvarchar(100) NOT NULL,
    ReceivedAtUtc datetime2 NOT NULL DEFAULT SYSUTCDATETIME()
);

IF EXISTS (SELECT 1 FROM sys.services WHERE name = N'SfhInitiatorService')
    DROP SERVICE SfhInitiatorService;
IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SfhInitiatorQueue')
    DROP QUEUE dbo.SfhInitiatorQueue;
IF EXISTS (SELECT 1 FROM sys.service_contracts WHERE name = N'SfhDialogContract')
    DROP CONTRACT SfhDialogContract;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SfhRequest')
    DROP MESSAGE TYPE SfhRequest;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SfhResponse')
    DROP MESSAGE TYPE SfhResponse;
GO

CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
CREATE CONTRACT SfhDialogContract
(
    SfhRequest SENT BY INITIATOR,
    SfhResponse SENT BY TARGET
);
CREATE QUEUE dbo.SfhInitiatorQueue;
CREATE SERVICE SfhInitiatorService
ON QUEUE dbo.SfhInitiatorQueue (SfhDialogContract);
GO

USE SfhTarget;
GO

IF EXISTS (SELECT 1 FROM sys.services WHERE name = N'SfhTargetService')
    DROP SERVICE SfhTargetService;
IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SfhTargetQueue')
    DROP QUEUE dbo.SfhTargetQueue;
IF EXISTS (SELECT 1 FROM sys.service_contracts WHERE name = N'SfhDialogContract')
    DROP CONTRACT SfhDialogContract;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SfhRequest')
    DROP MESSAGE TYPE SfhRequest;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SfhResponse')
    DROP MESSAGE TYPE SfhResponse;
GO

CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
CREATE CONTRACT SfhDialogContract
(
    SfhRequest SENT BY INITIATOR,
    SfhResponse SENT BY TARGET
);
CREATE QUEUE dbo.SfhTargetQueue;
CREATE SERVICE SfhTargetService
ON QUEUE dbo.SfhTargetQueue (SfhDialogContract);
GO

USE msdb;
GO

IF EXISTS (SELECT 1 FROM sys.routes WHERE name = N'SfhInitiatorRoute')
    DROP ROUTE SfhInitiatorRoute;
IF EXISTS (SELECT 1 FROM sys.routes WHERE name = N'SfhTargetRoute')
    DROP ROUTE SfhTargetRoute;
GO

CREATE ROUTE SfhInitiatorRoute
WITH SERVICE_NAME = N'SfhInitiatorService', ADDRESS = N'LOCAL';
CREATE ROUTE SfhTargetRoute
WITH SERVICE_NAME = N'SfhTargetService', ADDRESS = N'LOCAL';
GO

PRINT 'Setup complete: initiator and target contracts, queues, services, and local routes are ready.';
GO
