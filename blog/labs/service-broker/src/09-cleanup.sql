SET NOCOUNT ON;
USE SqlFromHellLab;
GO

IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SqlFromHellQueue')
    ALTER QUEUE dbo.SqlFromHellQueue WITH STATUS = OFF, ACTIVATION (STATUS = OFF);
GO

IF EXISTS (SELECT 1 FROM sys.services WHERE name = N'SqlFromHellService')
    DROP SERVICE SqlFromHellService;
IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SqlFromHellQueue')
    DROP QUEUE dbo.SqlFromHellQueue;
IF EXISTS (SELECT 1 FROM sys.service_contracts WHERE name = N'SqlFromHellContract')
    DROP CONTRACT SqlFromHellContract;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SqlFromHellRequest')
    DROP MESSAGE TYPE SqlFromHellRequest;
IF OBJECT_ID(N'dbo.ServiceBrokerActivationProc', N'P') IS NOT NULL
    DROP PROCEDURE dbo.ServiceBrokerActivationProc;
IF OBJECT_ID(N'dbo.ServiceBrokerActivationResult', N'U') IS NOT NULL
    DROP TABLE dbo.ServiceBrokerActivationResult;
GO

PRINT 'Cleanup complete: Service Broker objects removed.';
GO
