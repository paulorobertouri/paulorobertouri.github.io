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



## Tipos de Mensaje Coincidentes

```sql
CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
```

## Contrato Coincidente

```sql
CREATE CONTRACT SfhDialogContract
(
  SfhRequest SENT BY INITIATOR,
  SfhResponse SENT BY TARGET
);
```

## Enviar la Solicitud

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest
(N'<Request><CorrelationKey>REQ-1001</CorrelationKey></Request>');
```

## Responder en la Base de Destino

```sql
RECEIVE TOP (1) @Request = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SfhTargetQueue;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhResponse
(N'<Response><CorrelationKey>REQ-1001</CorrelationKey><Status>processed</Status></Response>');
```

## Recibir la Respuesta y Finalizar

```text
processed
PASS: REQ-1001 response recorded.
```

La configuración completa está en el [laboratorio cross-database](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog).

## Artículos Relacionados

- [Monólogo de Service Broker](/es/articles/service-broker-monologue-in-docker/)
- [Activación de Cola de Service Broker](/es/articles/service-broker-queue-activation/)

## Conclusión y Referencias

Usa contratos explícitos de solicitud y respuesta, una conversación por operación lógica y observabilidad del ciclo de vida. El laboratorio verifica el intercambio completo en SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Seguridad de Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Rutas](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
