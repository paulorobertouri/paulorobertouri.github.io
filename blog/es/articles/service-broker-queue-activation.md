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



## Ejemplo Corto Ejecutable

### Crear un resultado pequeño

```sql
DECLARE @Message XML, @MessageType SYSNAME;

WAITFOR (
  RECEIVE TOP (1)
    @Message = CAST(message_body AS XML),
    @MessageType = message_type_name
  FROM dbo.SqlFromHellQueue
), TIMEOUT 1000;

SELECT @MessageType AS MessageType,
       @Message.value('(Request/OrderId)[1]', 'INT') AS OrderId;
```

Resultado esperado:

```text
SqlFromHellRequest | 1001
PASS: activation processed 1001.
```

### Verificar el resultado

```sql
ALTER QUEUE dbo.SqlFromHellQueue WITH ACTIVATION
(
  STATUS = ON,
  PROCEDURE_NAME = dbo.ServiceBrokerActivationProc,
  MAX_QUEUE_READERS = 1,
  EXECUTE AS OWNER
);
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation).

## Conclusión y Referencias

Usa activación para procesamiento asincrónico controlado dentro de SQL Server, no como worker ilimitado. El laboratorio verifica drenaje de cola, registro de resultados y cierre de conversación.

- [Microsoft Learn: Activación interna](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedimientos de activación](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
