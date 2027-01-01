# Service Broker: monólogo, diálogo, activación y mensajes XML

> Ejecuta un laboratorio asíncrono de Service Broker en SQL Server 2022 con contratos XML, colas, activación interna, cierre EndDialog y evidencias reales.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker

## Problema

Ejecutar trabajo lento de forma síncrona dentro de una transacción de base de datos retiene bloqueos y degrada la latencia. Por otro lado, publicar directamente en un broker externo introduce riesgos de doble escritura si no se implementa el patrón outbox.

Service Broker ofrece mensajería asíncrona transaccional dentro del propio SQL Server, siempre que el contrato, la cola, la activación interna y el cierre de conversaciones (`EndDialog`) se implementen correctamente.

## Solución y Arquitectura

```mermaid
sequenceDiagram
  participant Caller as Cliente T-SQL
  participant Queue as dbo.SqlFromHellQueue
  participant Proc as Proc Activación
  participant Result as Tabla ActivationResult
  Caller->>Queue: BEGIN DIALOG + SEND Request XML
  Queue->>Proc: Activación interna despierta lector
  Proc->>Result: INSERT OrderId extraído
  Proc->>Queue: END CONVERSATION (emite EndDialog)
  Queue-->>Proc: RECEIVE EndDialog + cierra endpoint
```

## Ejemplo Mínimo

Esta es la conversación mínima: iniciar un diálogo, enviar un XML y finalizar después de leerlo:

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>1001</OrderId></Request>');
```

Resultado esperado: un mensaje XML con `OrderId` igual a `1001`.

## Casos de Uso, Compensaciones y Limitaciones

- **Cierre de diálogos (`EndDialog`)**: Procesa siempre los mensajes de sistema `EndDialog` y `Error` para evitar fugas en `sys.conversation_endpoints`.
- **Mensajes envenenados**: Cinco reversiones consecutivas deshabilitan automáticamente la cola (`STATUS = OFF`).
- **Diferencia en Azure SQL**: Service Broker está disponible en SQL Server y **Azure SQL Managed Instance**, pero **no** en **Azure SQL Database**.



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
## Conclusión y Referencias

Service Broker es ideal para procesamiento asíncrono transaccional dentro de SQL Server o Azure SQL Managed Instance, siempre que controles el cierre `EndDialog` y el manejo de errores en la activación.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
