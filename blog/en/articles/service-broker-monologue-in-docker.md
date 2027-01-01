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



## Define the Message Type

A message type describes what is allowed inside a message.

```sql
CREATE MESSAGE TYPE SqlFromHellRequest
VALIDATION = WELL_FORMED_XML;
```

This type accepts XML, but rejects malformed XML:

```text
WELL_FORMED_XML: valid XML accepted
malformed XML: rejected
```

## Define the Contract

The contract tells Service Broker who may send each message type.

```sql
CREATE CONTRACT SqlFromHellContract
(
  SqlFromHellRequest SENT BY INITIATOR
);
```

In this monologue, only the initiator sends `SqlFromHellRequest`.

## Create the Queue and Service

The queue stores messages. The service binds that queue to the contract.

```sql
CREATE QUEUE dbo.SqlFromHellQueue;

CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Open a Dialog and Send

A dialog handle correlates the send and receive operations.

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService
TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest
(N'<Request><OrderId>1001</OrderId></Request>');
```

## Receive and Close

Receive the XML body, extract the order number, and close both the conversation and dialog.

```sql
DECLARE @Message XML;
DECLARE @DialogHandle UNIQUEIDENTIFIER;

RECEIVE TOP (1)
  @Message = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SqlFromHellQueue;

SELECT @Message.value('(Request/OrderId)[1]', 'INT') AS OrderId;
END CONVERSATION @DialogHandle;
```

```text
1001
PASS: monologue delivered and drained.
```

The complete setup, activation procedure, assertions, and output are in the [monologue lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker).

## Related Articles

- [Service Broker Cross-Database Dialog](/en/articles/service-broker-cross-database-dialog/)
- [Service Broker Queue Activation](/en/articles/service-broker-queue-activation/)

## Conclusion and References

Service Broker excels when you need strictly transactional, ordered, asynchronous processing inside SQL Server or Azure SQL Managed Instance without adding an external broker. Treat conversation closure (`EndDialog`), poison-message handling, and `sys.transmission_queue` monitoring as non-optional parts of the design.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
