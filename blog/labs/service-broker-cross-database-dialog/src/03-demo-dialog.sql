SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SfhInitiator;
GO

TRUNCATE TABLE dbo.CrossDatabaseResponse;

DECLARE @DialogHandle uniqueidentifier;
DECLARE @Request xml = N'<Request><CorrelationKey>REQ-1001</CorrelationKey><Value>approved</Value></Request>';

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService
TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest (@Request);
GO

USE SfhTarget;
GO

DECLARE @Request xml;
DECLARE @DialogHandle uniqueidentifier;
DECLARE @MessageType sysname;

WAITFOR
(
    RECEIVE TOP (1)
        @Request = CASE WHEN message_type_name = N'SfhRequest' THEN CAST(message_body AS xml) ELSE NULL END,
        @DialogHandle = conversation_handle,
        @MessageType = message_type_name
    FROM dbo.SfhTargetQueue
), TIMEOUT 5000;

PRINT 'Target received message type: ' + COALESCE(@MessageType, N'(none)');

IF @MessageType = N'SfhRequest'
BEGIN
    DECLARE @CorrelationKey nvarchar(50) = @Request.value('(Request/CorrelationKey)[1]', 'nvarchar(50)');
    DECLARE @Response xml = (SELECT @CorrelationKey AS [CorrelationKey], N'processed' AS [Status] FOR XML PATH('Response'), TYPE);

    SEND ON CONVERSATION @DialogHandle
    MESSAGE TYPE SfhResponse (@Response);
END;
GO

USE SfhInitiator;
GO

DECLARE @Response xml;
DECLARE @DialogHandle uniqueidentifier;
DECLARE @MessageType sysname;

WAITFOR
(
    RECEIVE TOP (1)
        @Response = CASE WHEN message_type_name = N'SfhResponse' THEN CAST(message_body AS xml) ELSE NULL END,
        @DialogHandle = conversation_handle,
        @MessageType = message_type_name
    FROM dbo.SfhInitiatorQueue
), TIMEOUT 5000;

PRINT 'Initiator received message type: ' + COALESCE(@MessageType, N'(none)');

IF @MessageType = N'SfhResponse'
BEGIN
    INSERT dbo.CrossDatabaseResponse (CorrelationKey, ResponseValue)
    VALUES (
        @Response.value('(Response/CorrelationKey)[1]', 'nvarchar(50)'),
        @Response.value('(Response/Status)[1]', 'nvarchar(100)')
    );

    END CONVERSATION @DialogHandle;
END;
GO

PRINT '-- Cross-database response recorded --';
SELECT CorrelationKey, ResponseValue, ReceivedAtUtc
FROM dbo.CrossDatabaseResponse;
GO
