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



## Tipo de Mensaje

Un tipo de mensaje valida el contenido enviado:

```sql
CREATE MESSAGE TYPE SqlFromHellRequest
VALIDATION = WELL_FORMED_XML;
```

## Contrato

```sql
CREATE CONTRACT SqlFromHellContract
(
  SqlFromHellRequest SENT BY INITIATOR
);
```

## Cola y Servicio

```sql
CREATE QUEUE dbo.SqlFromHellQueue;
CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Abrir el Diálogo y Enviar

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest
(N'<Request><OrderId>1001</OrderId></Request>');
```

## Recibir y Finalizar

```sql
DECLARE @Message XML, @DialogHandle UNIQUEIDENTIFIER;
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

La configuración completa está en el [laboratorio de monólogo](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker).

## Artículos Relacionados

- [Diálogo Cross-Database de Service Broker](/es/articles/service-broker-cross-database-dialog/)
- [Activación de Cola de Service Broker](/es/articles/service-broker-queue-activation/)

## Conclusión y Referencias

Service Broker es ideal para procesamiento asíncrono transaccional dentro de SQL Server o Azure SQL Managed Instance, siempre que controles el cierre `EndDialog` y el manejo de errores en la activación.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
