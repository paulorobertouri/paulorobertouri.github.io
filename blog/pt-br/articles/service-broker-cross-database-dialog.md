# Service Broker: diálogos de requisição e resposta entre bancos

> Projete uma conversa entre dois bancos SQL Server com contratos, rotas, permissões e tratamento de falhas explícitos.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, SQL Server, Diálogo, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog

## Problema

Trabalhos distribuídos frequentemente exigem que um banco solicite um resultado a outro banco sem perder a origem da operação. A chamada remota por procedure deixa retry, entrega e correlação da resposta fora do motor do banco.

O Service Broker pode transportar requisição e resposta como uma conversa transacional e ordenada. A topologia fica confiável quando os tipos de mensagem e os contratos são equivalentes nos dois bancos e o modelo de segurança é explícito.

## Exemplo Mínimo

Uma única conversa pode enviar uma requisição antes da implementação completa do serviço de destino:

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

Resultado esperado: uma mensagem `SfhRequest` entregue com `REQ-1001`.

## Modelo da Conversa

A conversa possui um iniciador e um destino. O iniciador envia uma requisição, o destino recebe e envia uma resposta no mesmo identificador de conversa, e cada lado fecha a conversa após processar a mensagem final, seja ela de aplicação ou de sistema.

```mermaid
sequenceDiagram
  participant A as Banco da Aplicação
  participant I as Fila do Iniciador
  participant T as Fila de Destino
  participant B as Banco de Destino
  A->>I: Inicia diálogo
  I->>T: Envia requisição XML
  B->>T: Recebe requisição
  B->>I: Envia resposta XML
  A->>I: Recebe resposta
  A->>I: Finaliza conversa
  B->>T: Finaliza conversa
```

## Segurança e Rotas

Os tipos de mensagem e os nomes dos contratos precisam ter definições equivalentes nos dois bancos. Diálogos na mesma instância podem usar escopo de banco e rotas com certificados controlados. Implementações remotas também exigem endpoints e segurança de rota.

Não use `TRUSTWORTHY ON` como substituto genérico da autorização do Service Broker. A opção concede acesso mais amplo ao banco e deve ser usada somente quando a política exigir. Prefira certificados ou autenticação do Windows com os menores privilégios necessários.

## Limites de Confiabilidade

O identificador da conversa correlaciona uma requisição e uma resposta. Não reutilize identificadores fechados ou revertidos por rollback. Não suponha que a resposta chegará antes do commit da transação iniciadora.

Trate mensagens `Error` e `EndDialog` explicitamente. Monitore `sys.transmission_queue` para mensagens não entregues e `sys.conversation_endpoints` para o estado da conversa. Defina timeout, retry e comportamento de dead-letter na aplicação.

## Casos de Uso e Tradeoffs

Diálogos entre bancos são adequados a topologias controladas do SQL Server que exigem trocas transacionais, ordenadas e assíncronas. Não são uma boa escolha para serviços públicos pela internet, payloads grandes ou sistemas que exigem APIs independentes com retry externo durável.

No Azure SQL Database, prefira Azure Service Bus ou Queue Storage com outbox explícito. O Azure SQL Managed Instance pode oferecer Service Broker, mas rede e política de rota ainda precisam ser validadas.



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
## Conclusão e Referências

Use contratos explícitos de requisição e resposta, uma conversa por operação lógica e monitoramento observável do ciclo de vida. O laboratório verifica a troca completa no SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Segurança do Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Rotas](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
