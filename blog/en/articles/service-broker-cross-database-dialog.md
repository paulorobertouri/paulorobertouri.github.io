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



## Define Matching Message Types

Both databases need matching request and response message types.

```sql
CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
```

## Define the Matching Contract

The target may send only `SfhResponse`; the initiator sends `SfhRequest`.

```sql
CREATE CONTRACT SfhDialogContract
(
  SfhRequest SENT BY INITIATOR,
  SfhResponse SENT BY TARGET
);
```

## Send the Request

The initiator opens the dialog and sends the correlation key.

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService
TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest
(N'<Request><CorrelationKey>REQ-1001</CorrelationKey></Request>');
```

## Receive the Request and Send a Response

The target reads the XML and replies on the same conversation handle.

```sql
DECLARE @Request XML;
DECLARE @DialogHandle UNIQUEIDENTIFIER;

RECEIVE TOP (1)
  @Request = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SfhTargetQueue;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhResponse
(N'<Response><CorrelationKey>REQ-1001</CorrelationKey><Status>processed</Status></Response>');
```

## Receive the Response and Close

The initiator records the matching response and closes the conversation.

```sql
DECLARE @Response XML;
DECLARE @DialogHandle UNIQUEIDENTIFIER;

RECEIVE TOP (1)
  @Response = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SfhInitiatorQueue;

SELECT @Response.value('(Response/Status)[1]', 'NVARCHAR(100)') AS Status;
END CONVERSATION @DialogHandle;
```

```text
processed
PASS: REQ-1001 response recorded.
```

The complete two-database setup, routes, assertions, and evidence are in the [cross-database lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog).

## Related Articles

- [Service Broker Monologue](/en/articles/service-broker-monologue-in-docker/)
- [Service Broker Queue Activation](/en/articles/service-broker-queue-activation/)

## Conclusion and References

Use explicit request and response contracts, one conversation per logical operation, and observable conversation lifecycle handling. The lab verifies the full exchange against real SQL Server 2022 output.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Service Broker Security](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Routes](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
