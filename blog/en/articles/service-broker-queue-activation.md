# Service Broker Queue Activation for Asynchronous Processing

> Process Service Broker messages asynchronously with activation procedures, bounded receive loops, poison message protection, and observable results.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, Queue Activation, Asynchronous, SQL Server

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation

## Problem

A database can send work into a queue without waiting for downstream processing. The queue still needs a controlled reader that receives messages outside the caller transaction, updates application state, and closes each conversation correctly.

An activation procedure is that reader. It starts automatically when SQL Server detects queued messages and should receive a bounded number of messages, exit when the queue is empty, and stop safely after repeated failures.

## Activation Lifecycle

The queue activates a procedure by starting readers when messages arrive. Each reader processes one or more messages in short receive loops, commits only successful work, and returns when no messages remain.

```mermaid
flowchart LR
  Sender[Sender transaction] --> Queue[Service Broker queue]
  Queue --> Reader[Activation reader]
  Reader --> Receive[WAITFOR RECEIVE]
  Receive --> Commit[Process and commit]
  Receive --> EndDialog[EndDialog or Error]
  Commit --> Queue
```

## Smallest Working Example

This receive loop processes one XML message and exits when no message remains:

```sql
DECLARE @MessageBody XML;
DECLARE @DialogHandle UNIQUEIDENTIFIER;
DECLARE @MessageType SYSNAME;

WAITFOR (
  RECEIVE TOP (1)
    @MessageBody = CAST(message_body AS XML),
    @DialogHandle = conversation_handle,
    @MessageType = message_type_name
  FROM dbo.SqlFromHellQueue
), TIMEOUT 1000;

SELECT @MessageType AS MessageType,
       @MessageBody.value('(Request/OrderId)[1]', 'INT') AS OrderId;
```

Expected result: `SqlFromHellRequest` and the requested `OrderId`.

## Receive Loop

Use `WAITFOR (RECEIVE ...)` with a short timeout to avoid holding activation readers indefinitely. Branch on `message_type_name` instead of assuming every queue row is an application message, because `EndDialog` and `Error` are system message types.

Keep the receive loop bounded. Closing one conversation after processing its request is different from draining every message indiscriminately. For a queue that may receive thousands of messages, set a reader limit and observe CPU, I/O, lock waits, and queue depth.

## Poison Messages and Idempotency

A transaction rollback may return the same message to the queue. The activation procedure should therefore make side effects idempotent and reject malformed payloads before writing application data.

SQL Server disables a queue after repeated poison-message rollbacks. Monitor queue status and `sys.transmission_queue`, log failures, move bad messages through an explicit dead-letter pattern, and restart activation only after the underlying problem is corrected.

## Tradeoffs and Failure Modes

Activation is appropriate for database-local work that benefits from ordered delivery and transactional enqueueing. It is not a substitute for a resilient external worker fleet, and it should not call slow network APIs directly inside the receive transaction.

Use activation for bounded database work, keep external calls outside the SQL transaction, and store correlation IDs so retries and duplicate delivery remain observable. Azure SQL Database does not support Service Broker queues; use Azure Queue Storage or Azure Service Bus for that platform.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-dialog.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-queue-activation/src/03-demo-dialog.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

TRUNCATE TABLE dbo.ServiceBrokerActivationResult;

DECLARE @FirstDialog uniqueidentifier;
DECLARE @SecondDialog uniqueidentifier;

BEGIN DIALOG CONVERSATION @FirstDialog
FROM SERVICE SqlFromHellService
TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @FirstDialog
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>1001</OrderId></Request>');

BEGIN DIALOG CONVERSATION @SecondDialog
FROM SERVICE SqlFromHellService
TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @SecondDialog
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>2002</OrderId></Request>');

WAITFOR DELAY '00:00:03';

PRINT '-- Processed messages recorded by internal activation --';
SELECT
    ResultId,
    OrderId,
    MessageTypeName
FROM dbo.ServiceBrokerActivationResult
ORDER BY ResultId;

PRINT '-- Remaining messages in queue (expected 0) --';
SELECT COUNT(*) AS PendingQueueMessages
FROM dbo.SqlFromHellQueue;
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-queue-activation/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @ProcessedCount int = (SELECT COUNT(*) FROM dbo.ServiceBrokerActivationResult);
DECLARE @PendingQueueCount int = (SELECT COUNT(*) FROM dbo.SqlFromHellQueue);

IF @ProcessedCount <> 2
    THROW 50401, 'FAIL: Expected 2 messages processed by activation procedure.', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.ServiceBrokerActivationResult WHERE OrderId = 1001)
   OR NOT EXISTS (SELECT 1 FROM dbo.ServiceBrokerActivationResult WHERE OrderId = 2002)
    THROW 50402, 'FAIL: Expected OrderId 1001 and 2002 in activation results.', 1;

IF @PendingQueueCount <> 0
    THROW 50403, 'FAIL: Queue is not drained after activation.', 1;

PRINT 'PASS: Service Broker dialog delivered 2 XML messages asynchronously.';
PRINT 'PASS: Internal activation processed OrderId 1001 and 2002 and drained the queue.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-queue-activation/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'master'.
Changed database context to 'SqlFromHellLab'.
Setup complete: Service Broker enabled with queue, contract, service, and activation procedure.

=== src/03-demo-dialog.sql ===
Changed database context to 'SqlFromHellLab'.
-- Processed messages recorded by internal activation --
ResultId OrderId MessageTypeName
-------- ------- ---------------
1 1001 SqlFromHellRequest
2 2002 SqlFromHellRequest
-- Remaining messages in queue (expected 0) --
PendingQueueMessages
--------------------
0
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-queue-activation/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: Service Broker dialog delivered 2 XML messages asynchronously.
PASS: Internal activation processed OrderId 1001 and 2002 and drained the queue.
```
## Conclusion and References

Use activation for controlled asynchronous processing inside SQL Server, not as an unbounded background worker. The lab verifies queue draining, result recording, and conversation closure.

- [Microsoft Learn: Internal Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Activation Stored Procedures](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
