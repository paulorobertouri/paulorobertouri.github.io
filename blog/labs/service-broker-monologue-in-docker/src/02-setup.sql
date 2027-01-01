SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE master;
GO

ALTER DATABASE SqlFromHellLab SET ENABLE_BROKER WITH ROLLBACK IMMEDIATE;
GO

USE SqlFromHellLab;
GO

IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SqlFromHellQueue')
    ALTER QUEUE dbo.SqlFromHellQueue WITH STATUS = OFF, ACTIVATION (STATUS = OFF);
GO

IF OBJECT_ID(N'dbo.ServiceBrokerActivationResult', N'U') IS NOT NULL
    DROP TABLE dbo.ServiceBrokerActivationResult;
IF OBJECT_ID(N'dbo.ServiceBrokerActivationProc', N'P') IS NOT NULL
    DROP PROCEDURE dbo.ServiceBrokerActivationProc;
IF EXISTS (SELECT 1 FROM sys.services WHERE name = N'SqlFromHellService')
    DROP SERVICE SqlFromHellService;
IF EXISTS (SELECT 1 FROM sys.service_queues WHERE name = N'SqlFromHellQueue')
    DROP QUEUE dbo.SqlFromHellQueue;
IF EXISTS (SELECT 1 FROM sys.service_contracts WHERE name = N'SqlFromHellContract')
    DROP CONTRACT SqlFromHellContract;
IF EXISTS (SELECT 1 FROM sys.service_message_types WHERE name = N'SqlFromHellRequest')
    DROP MESSAGE TYPE SqlFromHellRequest;
GO

CREATE TABLE dbo.ServiceBrokerActivationResult
(
    ResultId int IDENTITY(1, 1) NOT NULL CONSTRAINT PK_ServiceBrokerActivationResult PRIMARY KEY,
    OrderId int NOT NULL,
    MessageTypeName sysname NOT NULL,
    ReceivedAtUtc datetime2 NOT NULL CONSTRAINT DF_ServiceBrokerActivationResult_ReceivedAtUtc DEFAULT SYSUTCDATETIME()
);

CREATE MESSAGE TYPE SqlFromHellRequest
VALIDATION = WELL_FORMED_XML;

CREATE CONTRACT SqlFromHellContract
(
    SqlFromHellRequest SENT BY INITIATOR
);

CREATE QUEUE dbo.SqlFromHellQueue;

CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
GO

CREATE OR ALTER PROCEDURE dbo.ServiceBrokerActivationProc
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MessageBody xml;
    DECLARE @ConversationHandle uniqueidentifier;
    DECLARE @MessageType sysname;

    WHILE (1 = 1)
    BEGIN
        WAITFOR
        (
            RECEIVE TOP (1)
                @MessageBody = CASE
                    WHEN message_type_name = N'SqlFromHellRequest' THEN CAST(message_body AS xml)
                    ELSE NULL
                END,
                @ConversationHandle = conversation_handle,
                @MessageType = message_type_name
            FROM dbo.SqlFromHellQueue
        ), TIMEOUT 1000;

        IF @@ROWCOUNT = 0
            BREAK;

        IF @MessageType = N'SqlFromHellRequest'
        BEGIN
            INSERT INTO dbo.ServiceBrokerActivationResult (OrderId, MessageTypeName)
            VALUES (@MessageBody.value('(Request/OrderId)[1]', 'int'), @MessageType);

            END CONVERSATION @ConversationHandle;
        END
        ELSE IF @MessageType IN
        (
            N'http://schemas.microsoft.com/SQL/ServiceBroker/EndDialog',
            N'http://schemas.microsoft.com/SQL/ServiceBroker/Error'
        )
        BEGIN
            END CONVERSATION @ConversationHandle;
        END;
    END;
END;
GO

ALTER QUEUE dbo.SqlFromHellQueue
WITH STATUS = ON,
ACTIVATION
(
    STATUS = ON,
    PROCEDURE_NAME = dbo.ServiceBrokerActivationProc,
    MAX_QUEUE_READERS = 1,
    EXECUTE AS OWNER
);
GO

PRINT 'Setup complete: Service Broker enabled with queue, contract, service, and activation procedure.';
GO
