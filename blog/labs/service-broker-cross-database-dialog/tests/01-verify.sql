SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SfhInitiator;
GO

IF NOT EXISTS (
    SELECT 1
    FROM dbo.CrossDatabaseResponse
    WHERE CorrelationKey = N'REQ-1001'
      AND ResponseValue = N'processed'
)
    THROW 50411, 'FAIL: Cross-database response was not correlated and recorded.', 1;

IF EXISTS (SELECT 1 FROM SfhTarget.sys.service_queues WHERE name = N'SfhTargetQueue')
    PRINT 'PASS: Target database queue exists.';

PRINT 'PASS: Cross-database request and response conversation completed.';
PRINT 'PASS: Response correlation key REQ-1001 was recorded in SfhInitiator.';
GO
