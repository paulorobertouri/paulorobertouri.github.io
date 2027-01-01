# Service Broker: diálogos de solicitud y respuesta entre bases de datos

> Diseña una conversación entre dos bases de datos SQL Server con contratos, rutas, permisos y manejo de errores explícitos.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, SQL Server, Diálogo, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog

## Problema

El trabajo distribuido suele requerir que una base solicite un resultado a otra mientras conserva la operación iniciadora. Una procedure remota deja fuera del motor los reintentos, la entrega y la correlación de la respuesta.

Service Broker puede transportar la solicitud y la respuesta como una conversación transacional y ordenada. La topología solo es confiable cuando los tipos de mensaje y los contratos coinciden en ambas bases y el modelo de seguridad es deliberado.

## Ejemplo Mínimo

Una sola conversación puede enviar una solicitud antes de implementar por completo el servicio de destino:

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

Resultado esperado: un mensaje `SfhRequest` entregado con `REQ-1001`.

## Modelo de Conversación

La conversación tiene un iniciador y un destino. El iniciador envía una solicitud, el destino la recibe y responde con el mismo identificador de conversación, y cada lado finaliza después de procesar el último mensaje de aplicación o sistema.

```mermaid
sequenceDiagram
  participant A as Base de la Aplicación
  participant I as Cola del Iniciador
  participant T as Cola de Destino
  participant B as Base de Destino
  A->>I: Iniciar diálogo
  I->>T: Enviar solicitud XML
  B->>T: Recibir solicitud
  B->>I: Enviar respuesta XML
  A->>I: Recibir respuesta
  A->>I: Finalizar conversación
  B->>T: Finalizar conversación
```

## Seguridad y Rutas

Los tipos de mensaje y los nombres de contrato deben tener definiciones equivalentes en ambas bases. Los diálogos dentro de la misma instancia pueden usar rutas y certificados limitados; las instalaciones remotas también requieren endpoints y seguridad de ruta.

No uses `TRUSTWORTHY ON` como sustituto general de la autorización de Service Broker. Otorga acceso amplio a la base y solo debe usarse cuando la política lo exija. Prefiere certificados o autenticación de Windows con permisos mínimos.

## Límites de Confiabilidad

El identificador de conversación correlaciona una solicitud y una respuesta. No reutilices identificadores cerrados ni revertidos por rollback. No asumas que la respuesta llegará antes del commit de la transacción iniciadora.

Gestiona explícitamente los mensajes `Error` y `EndDialog`. Monitorea `sys.transmission_queue` para mensajes no entregados y `sys.conversation_endpoints` para el estado de las conversaciones. Define timeout, reintento y dead-letter en la aplicación.

## Casos de Uso y Compromisos

Los diálogos entre bases son adecuados para topologías controladas de SQL Server que requieren intercambios transaccionales, ordenados y asincrónicos. No son una buena opción para servicios expuestos a internet, payloads grandes o sistemas que necesitan APIs independientes con reintentos externos durables.

En Azure SQL Database, usa Azure Service Bus o Queue Storage con outbox explícito. Azure SQL Managed Instance puede admitir Service Broker, pero la red y las rutas aún requieren validación.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-dialog.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/src/03-demo-dialog.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SfhInitiator;
GO

TRUNCATE TABLE dbo.CrossDatabaseResponse;

DECLARE @DialogHandle uniqueidentifier;
DECLARE @Request xml = N'<Request><CorrelationKey>REQ-1001</CorrelationKey><Value>approved</Value></Request>';

BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService
TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract
WITH ENCRYPTION = OFF;

SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest (@Request);
GO

USE SfhTarget;
GO

DECLARE @Request xml;
DECLARE @DialogHandle uniqueidentifier;
DECLARE @MessageType sysname;

WAITFOR
(
    RECEIVE TOP (1)
        @Request = CASE WHEN message_type_name = N'SfhRequest' THEN CAST(message_body AS xml) ELSE NULL END,
        @DialogHandle = conversation_handle,
        @MessageType = message_type_name
    FROM dbo.SfhTargetQueue
), TIMEOUT 5000;

PRINT 'Target received message type: ' + COALESCE(@MessageType, N'(none)');

IF @MessageType = N'SfhRequest'
BEGIN
    DECLARE @CorrelationKey nvarchar(50) = @Request.value('(Request/CorrelationKey)[1]', 'nvarchar(50)');
    DECLARE @Response xml = (SELECT @CorrelationKey AS [CorrelationKey], N'processed' AS [Status] FOR XML PATH('Response'), TYPE);

    SEND ON CONVERSATION @DialogHandle
    MESSAGE TYPE SfhResponse (@Response);
END;
GO

USE SfhInitiator;
GO

DECLARE @Response xml;
DECLARE @DialogHandle uniqueidentifier;
DECLARE @MessageType sysname;

WAITFOR
(
    RECEIVE TOP (1)
        @Response = CASE WHEN message_type_name = N'SfhResponse' THEN CAST(message_body AS xml) ELSE NULL END,
        @DialogHandle = conversation_handle,
        @MessageType = message_type_name
    FROM dbo.SfhInitiatorQueue
), TIMEOUT 5000;

PRINT 'Initiator received message type: ' + COALESCE(@MessageType, N'(none)');

IF @MessageType = N'SfhResponse'
BEGIN
    INSERT dbo.CrossDatabaseResponse (CorrelationKey, ResponseValue)
    VALUES (
        @Response.value('(Response/CorrelationKey)[1]', 'nvarchar(50)'),
        @Response.value('(Response/Status)[1]', 'nvarchar(100)')
    );

    END CONVERSATION @DialogHandle;
END;
GO

PRINT '-- Cross-database response recorded --';
SELECT CorrelationKey, ResponseValue, ReceivedAtUtc
FROM dbo.CrossDatabaseResponse;
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SfhInitiator;
GO

IF NOT EXISTS (
    SELECT 1
    FROM dbo.CrossDatabaseResponse
    WHERE CorrelationKey = N'REQ-1001'
      AND ResponseValue = N'processed'
)
    THROW 50411, 'FAIL: Cross-database response was not correlated and recorded.', 1;

IF EXISTS (SELECT 1 FROM SfhTarget.sys.service_queues WHERE name = N'SfhTargetQueue')
    PRINT 'PASS: Target database queue exists.';

PRINT 'PASS: Cross-database request and response conversation completed.';
PRINT 'PASS: Response correlation key REQ-1001 was recorded in SfhInitiator.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'master'.
Changed database context to 'SfhInitiator'.
Changed database context to 'SfhTarget'.
Changed database context to 'msdb'.
Setup complete: initiator and target contracts, queues, services, and local routes are ready.

=== src/03-demo-dialog.sql ===
Changed database context to 'SfhInitiator'.
Changed database context to 'SfhTarget'.
Target received message type: SfhRequest
Changed database context to 'SfhInitiator'.
Initiator received message type: SfhResponse
-- Cross-database response recorded --
CorrelationKey ResponseValue ReceivedAtUtc
-------------- ------------- -------------
REQ-1001 processed 2027-01-01 22:41:54.0411276
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/service-broker-cross-database-dialog/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SfhInitiator'.
PASS: Target database queue exists.
PASS: Cross-database request and response conversation completed.
PASS: Response correlation key REQ-1001 was recorded in SfhInitiator.
```
## Conclusión y Referencias

Usa contratos explícitos de solicitud y respuesta, una conversación por operación lógica y observabilidad del ciclo de vida. El laboratorio verifica el intercambio completo en SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Seguridad de Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Rutas](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
