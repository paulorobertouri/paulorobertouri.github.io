# Service Broker Cross-Database Request and Response Dialogs

> Design a request and response conversation between two SQL Server databases, with explicit contracts, routes, permissions, and failure handling.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, SQL Server, Dialog, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog

## Problem

Distributed work often requires one database to request a result from another database while preserving the initiating transaction. Calling a remote procedure can leave retries, delivery guarantees, and response correlation outside the database engine.

Service Broker can carry that request and response as a transactional, ordered conversation. The topology becomes reliable only when message types and contracts match on both databases and the security model is intentional.

## Smallest Working Example

A single dialog can send a response request before any route or target service exists:

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService
TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest (N'<Request><CorrelationKey>REQ-1001</CorrelationKey></Request>');
```

Expected result: one delivered `SfhRequest` message carrying `REQ-1001`.

## Conversation Model

A request dialog has one initiator and one target. The initiator sends a request message, the target receives it, sends a reply on the same conversation handle, and each side closes only after processing its final system or application message.

```mermaid
sequenceDiagram
  participant A as Application Database
  participant I as Initiator Queue
  participant T as Target Queue
  participant B as Target Database
  A->>I: Begin dialog
  I->>T: Send XML request
  B->>T: Receive request
  B->>I: Send XML response
  A->>I: Receive response
  A->>I: End conversation
  B->>T: End conversation
```

## Security and Routing

The message types and contract names must have equivalent definitions in both databases. Same-instance dialogs can use database scoping and routes with controlled certificates, while cross-instance or remote deployments also require SQL Server endpoints and route security.

Avoid `TRUSTWORTHY ON` as a generic replacement for Service Broker authorization. It grants broader database access and should be used only when policy requires it. Prefer certificates or Windows authentication with the smallest principal permissions that can start, receive, send, and route the conversation.

## Reliability Boundaries

A conversation handle is the correlation key for one request and one response. Do not reuse a closed or rolled-back handle, and never assume a response will arrive before the initiating transaction commits.

Handle `Error` and `EndDialog` messages explicitly. Monitor `sys.transmission_queue` for undelivered messages and `sys.conversation_endpoints` for conversation state. Set ownership, retry, timeout, and dead-letter behavior for the application instead of assuming delivery is synchronous.

## Use Cases and Tradeoffs

Cross-database Service Broker dialogs fit controlled SQL Server topologies that need transactional, ordered, and asynchronous exchanges. They are a poor fit for internet-facing services, large payloads, or systems that require independently deployed APIs and durable external retries.

For Azure SQL Database, use Azure Service Bus or Queue Storage with an explicit outbox. Azure SQL Managed Instance can support Service Broker, but network and route policy still require validation.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-dialog.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/src/03-demo-dialog.sql)

```sql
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
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/tests/01-verify.sql)

```sql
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
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'master'.
Changed database context to 'SfhInitiator'.
Changed database context to 'SfhTarget'.
Changed database context to 'msdb'.
Setup complete: initiator and target contracts, queues, services, and local routes are ready.

=== src/03-demo-dialog.sql ===
Changed database context to 'SfhInitiator'.
Changed database context to 'SfhTarget'.
Target received message type: SfhRequest
Changed database context to 'SfhInitiator'.
Initiator received message type: SfhResponse
-- Cross-database response recorded --
CorrelationKey ResponseValue ReceivedAtUtc
-------------- ------------- -------------
REQ-1001 processed 2027-01-01 22:41:54.0411276
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SfhInitiator'.
PASS: Target database queue exists.
PASS: Cross-database request and response conversation completed.
PASS: Response correlation key REQ-1001 was recorded in SfhInitiator.
```
## Conclusion and References

Use explicit request and response contracts, one conversation per logical operation, and observable conversation lifecycle handling. The lab verifies the full exchange against real SQL Server 2022 output.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Service Broker Security](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Routes](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
