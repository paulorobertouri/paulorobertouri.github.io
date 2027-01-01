# Service Broker: Monologue, Dialogs, Activation, and XML Messages

> Run an asynchronous SQL Server 2022 Service Broker lab with XML-validated contracts, queues, internal activation, EndDialog cleanup, and real captured output.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker

## Problem

When a database transaction triggers slow downstream work (audit aggregation, ERP synchronization, or heavy XML transformation), running that work synchronously inside a trigger or stored procedure holds locks longer and slows down every caller. Moving work to an external message broker adds another distributed component and creates dual-write consistency bugs unless you implement an outbox pattern.

SQL Server Service Broker solves transactional asynchronous messaging inside the database engine itself. The hard part is wiring the contract, queue, service, internal activation procedure, and conversation lifecycle (`END CONVERSATION` and `EndDialog` handling) without leaking open endpoints or leaving queues disabled.

## Solution and Architecture

This lab enables Service Broker on `SqlFromHellLab`, validates incoming payloads with `WELL_FORMED_XML`, binds a contract and service to `dbo.SqlFromHellQueue`, and attaches an internal activation procedure (`dbo.ServiceBrokerActivationProc`) that reads messages asynchronously with `WAITFOR (RECEIVE ...)` and closes both sides of every dialog cleanly:

```mermaid
sequenceDiagram
  participant Caller as T-SQL Caller
  participant Queue as dbo.SqlFromHellQueue
  participant Proc as Activation Proc
  participant Result as ActivationResult Table
  Caller->>Queue: BEGIN DIALOG + SEND XML Request
  Queue->>Proc: Internal activation wakes reader
  Proc->>Result: INSERT parsed OrderId
  Proc->>Queue: END CONVERSATION (emits EndDialog)
  Queue-->>Proc: RECEIVE EndDialog + close endpoint
```

## Smallest Working Example

The smallest useful message starts one dialog, sends one XML message, receives it, and closes the conversation:

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService
TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>1001</OrderId></Request>');

RECEIVE TOP (1)
    @MessageBody = CAST(message_body AS XML)
FROM dbo.SqlFromHellQueue;

END CONVERSATION @DialogHandle;
```

Expected result: one XML row containing `1001`, followed by a drained queue.

## Use Cases, Tradeoffs, and Failure Modes

- **Why open one dialog per independent request (or handle `EndDialog`)**: If an activation procedure calls `END CONVERSATION` after processing the first message, sending a second message on that same handle races with conversation closure. Handle `http://schemas.microsoft.com/SQL/ServiceBroker/EndDialog` and `Error` system messages explicitly so `sys.conversation_endpoints` never leaks millions of half-open rows.
- **Poison message protection**: If an activation procedure rolls back five consecutive times on the same message, SQL Server automatically disables the queue (`STATUS = OFF`). Monitor queue status and log/dead-letter bad payloads inside `TRY...CATCH`.
- **Single-database vs. cross-instance**: `WITH ENCRYPTION = OFF` is valid for same-database dialogs in local labs; cross-instance Service Broker topologies require endpoints, certificates, routes, and database master keys.
- **Azure SQL compatibility warning**: Service Broker is supported in SQL Server (on-premises, VMs, Docker) and **Azure SQL Managed Instance**, but is **not** supported in single-database **Azure SQL Database**. For Azure SQL Database workloads, use a transactional outbox table paired with Azure Service Bus or Azure Queue Storage.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-dialog.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-monologue-in-docker/src/03-demo-dialog.sql)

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

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-monologue-in-docker/tests/01-verify.sql)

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

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-monologue-in-docker/output/demo.txt)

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

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-monologue-in-docker/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: Service Broker dialog delivered 2 XML messages asynchronously.
PASS: Internal activation processed OrderId 1001 and 2002 and drained the queue.
```
## Conclusion and References

Service Broker excels when you need strictly transactional, ordered, asynchronous processing inside SQL Server or Azure SQL Managed Instance without adding an external broker. Treat conversation closure (`EndDialog`), poison-message handling, and `sys.transmission_queue` monitoring as non-optional parts of the design.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
