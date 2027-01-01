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

## Casos de Uso, Compensaciones y Limitaciones

- **Cierre de diálogos (`EndDialog`)**: Procesa siempre los mensajes de sistema `EndDialog` y `Error` para evitar fugas en `sys.conversation_endpoints`.
- **Mensajes envenenados**: Cinco reversiones consecutivas deshabilitan automáticamente la cola (`STATUS = OFF`).
- **Diferencia en Azure SQL**: Service Broker está disponible en SQL Server y **Azure SQL Managed Instance**, pero **no** en **Azure SQL Database**.

## Conclusión y Referencias

Service Broker es ideal para procesamiento asíncrono transaccional dentro de SQL Server o Azure SQL Managed Instance, siempre que controles el cierre `EndDialog` y el manejo de errores en la activación.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
