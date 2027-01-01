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
sequenceDiagram
  participant Sender as Sender transaction
  participant Queue as Service Broker queue
  participant Reader as Activation reader

  Sender->>Queue: SEND XML message
  Queue->>Reader: Wake activation reader
  Reader->>Queue: WAITFOR RECEIVE

  alt Application message
    Reader->>Reader: Insert result and commit
    Reader->>Queue: END CONVERSATION
  else EndDialog or Error
    Reader->>Queue: Close conversation handle
  else Queue is empty
    Reader->>Reader: Timeout, exit loop
  end

  Note over Queue,Reader: Repeat only for remaining messages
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



## Create the Queue

The queue stores application messages and starts no worker until activation is enabled.

```sql
CREATE QUEUE dbo.SqlFromHellQueue;

CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Create the Receive Procedure

The procedure receives one message, reads its type, and records the order number.

```sql
CREATE PROCEDURE dbo.ServiceBrokerActivationProc
AS
BEGIN
  DECLARE @Message XML;
  DECLARE @Handle UNIQUEIDENTIFIER;
  DECLARE @Type SYSNAME;

  WAITFOR (
    RECEIVE TOP (1)
      @Message = CAST(message_body AS XML),
      @Handle = conversation_handle,
      @Type = message_type_name
    FROM dbo.SqlFromHellQueue
  ), TIMEOUT 1000;

  IF @Type = N'SqlFromHellRequest'
  BEGIN
    INSERT dbo.ServiceBrokerActivationResult(OrderId, MessageTypeName)
    VALUES (@Message.value('(Request/OrderId)[1]', 'INT'), @Type);
  END;
END;
```

## Enable Activation

`MAX_QUEUE_READERS` limits how many copies of the procedure can run.

```sql
ALTER QUEUE dbo.SqlFromHellQueue WITH ACTIVATION
(
  STATUS = ON,
  PROCEDURE_NAME = dbo.ServiceBrokerActivationProc,
  MAX_QUEUE_READERS = 1,
  EXECUTE AS OWNER
);
```

## Send a Message

The sender does not call the procedure directly. It only sends the XML and lets activation run.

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

## Verify the Asynchronous Result

After activation has run, read the result table and queue depth:

```sql
SELECT OrderId, MessageTypeName
FROM dbo.ServiceBrokerActivationResult;

SELECT COUNT(*) AS PendingQueueMessages
FROM dbo.SqlFromHellQueue;
```

```text
1001 | SqlFromHellRequest
0
PASS: activation processed 1001 and drained the queue.
```

The complete procedure, queue activation, system-message handling, cleanup, and evidence are in the [queue activation lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation).

## Related Articles

- [Service Broker Monologue](/en/articles/service-broker-monologue-in-docker/)
- [Service Broker Cross-Database Dialog](/en/articles/service-broker-cross-database-dialog/)

## Conclusion and References

Use activation for controlled asynchronous processing inside SQL Server, not as an unbounded background worker. The lab verifies queue draining, result recording, and conversation closure.

- [Microsoft Learn: Internal Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Activation Stored Procedures](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
