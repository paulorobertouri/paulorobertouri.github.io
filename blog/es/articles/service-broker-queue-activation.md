# Activación de colas del Service Broker para procesamiento asincrónico

> Procesa mensajes de forma asincrónica con procedimientos de activación, ciclos acotados, poison messages y resultados observables.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, Activación, Asincrónico, SQL Server

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation

## Problema

Una base puede enviar trabajo a una cola sin esperar el procesamiento downstream. La cola necesita un lector controlado que reciba mensajes fuera de la transacción del origen, actualice el estado y cierre cada conversación correctamente.

El procedimiento de activación es ese lector. Comienza automáticamente cuando SQL Server detecta mensajes pendientes y debe recibir una cantidad limitada, salir cuando la cola quede vacía y detenerse después de fallos repetidos.

## Ciclo de Vida de la Activación

La cola activa un procedimiento iniciando lectores al recibir mensajes. Cada lector procesa uno o varios mensajes en ciclos cortos, confirma solo el trabajo correcto y retorna cuando no quedan mensajes.

```mermaid
flowchart LR
  Sender[Transacción de origen] --> Queue[Cola de Service Broker]
  Queue --> Reader[Lector de activación]
  Reader --> Receive[WAITFOR RECEIVE]
  Receive --> Commit[Procesar y confirmar]
  Receive --> EndDialog[EndDialog o Error]
  Commit --> Queue
```

## Ejemplo Mínimo

Este ciclo procesa un mensaje XML y termina cuando no queda ningún elemento:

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

Resultado esperado: `SqlFromHellRequest` y el `OrderId` solicitado.

## Ciclo de Recepción

Usa `WAITFOR (RECEIVE ...)` con timeout corto para no mantener lectores indefinidamente. Ramifica por `message_type_name`, porque `EndDialog` y `Error` son tipos de mensaje de sistema.

Mantén el ciclo acotado. Cerrar una conversación después de procesar su solicitud no es lo mismo que vaciar todas las mensajes sin reglas. Configura el límite de lectores y observa CPU, I/O, bloqueos y profundidad de cola.

## Poison Messages e Idempotencia

Un rollback puede devolver el mismo mensaje a la cola. El procedimiento de activación debe hacer idempotentes los efectos laterales y rechazar payloads malformados antes de escribir datos de aplicación.

SQL Server desactiva una cola después de rollbacks repetidos de poison messages. Monitoriza el estado de la cola y `sys.transmission_queue`, registra fallos, mueve mensajes inválidos a una política explícita de dead-letter y reinicia solo después de corregir el problema.

## Compromisos y Fallos

La activación sirve para trabajo local en la base que se beneficia de entrega ordenada y enqueue transacional. No sustituye a un conjunto externo resiliente y no debe llamar APIs lentas dentro de la transacción de recepción.

Usa activación para trabajo limitado dentro de SQL, mantén llamadas externas fuera de la transacción SQL y guarda IDs de correlación para que reintentos y duplicados sean observables. Azure SQL Database no ofrece Service Broker; usa Azure Queue Storage o Azure Service Bus.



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
## Conclusión y Referencias

Usa activación para procesamiento asincrónico controlado dentro de SQL Server, no como worker ilimitado. El laboratorio verifica drenaje de cola, registro de resultados y cierre de conversación.

- [Microsoft Learn: Activación interna](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedimientos de activación](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
