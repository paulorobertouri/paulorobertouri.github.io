# Service Broker: monólogo, diálogo, ativação e mensagens XML

> Execute um laboratório assíncrono de Service Broker no SQL Server 2022 com contratos XML, filas, ativação interna, fechamento EndDialog e evidências reais.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker

## Problema

Quando uma transação no banco precisa disparar trabalho demorado (agregação de auditoria, integração com ERP ou transformação pesada de XML), fazer isso de forma síncrona dentro de uma trigger ou procedure segura locks por mais tempo e degrada quem chamou. Já jogar para um broker externo sem padrão outbox introduz risco de escrita dupla inconsistente.

O Service Broker do SQL Server resolve mensageria assíncrona transacional dentro do próprio motor. A parte delicada está em configurar corretamente o contrato, a fila, o serviço, a procedure de ativação interna e o fechamento limpo das conversas (`END CONVERSATION` e `EndDialog`) para evitar vazamento de endpoints ou filas desabilitadas.

## Solução e Arquitetura

Este laboratório habilita o Service Broker no banco `SqlFromHellLab`, valida mensagens com `WELL_FORMED_XML`, cria contrato, fila e serviço e ativa a procedure interna `dbo.ServiceBrokerActivationProc` com `WAITFOR (RECEIVE ...)` e tratamento explícito de `EndDialog`:

```mermaid
sequenceDiagram
  participant Caller as Chamador T-SQL
  participant Queue as dbo.SqlFromHellQueue
  participant Proc as Procedure de Ativação
  participant Result as Tabela ActivationResult
  Caller->>Queue: BEGIN DIALOG + SEND Request XML
  Queue->>Proc: Ativação interna acorda o leitor
  Proc->>Result: INSERT do OrderId extraído
  Proc->>Queue: END CONVERSATION (emite EndDialog)
  Queue-->>Proc: RECEIVE EndDialog + fecha endpoint
```

zero mensagens pendentes:

## Exemplo Mínimo

Esta é a menor conversa útil: iniciar um diálogo, enviar um XML e fechar após a leitura:

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>1001</OrderId></Request>');
```

Resultado esperado: uma mensagem XML com `OrderId` igual a `1001`.

## Casos de Uso, Tradeoffs e Limitações

- **Fechamento de conversa (`EndDialog`)**: Quando a procedure de ativação chama `END CONVERSATION` após processar a requisição, enviar uma segunda mensagem no mesmo handle gera corrida com o fechamento. Trate explicitamente `http://schemas.microsoft.com/SQL/ServiceBroker/EndDialog` e `Error` para impedir o crescimento infinito de `sys.conversation_endpoints`.
- **Poison messages**: Cinco rollbacks consecutivos na mesma mensagem desabilitam automaticamente a fila (`STATUS = OFF`). Monitore o status das filas e trate falhas com `TRY...CATCH`.
- **Banco único vs. entre instâncias**: `WITH ENCRYPTION = OFF` atende diálogos locais no mesmo banco; comunicação entre servidores requer endpoints, certificados, rotas e Database Master Key.
- **Diferença crítica no Azure SQL**: O Service Broker é suportado no SQL Server (local, VM, Docker) e no **Azure SQL Managed Instance**, mas **não** existe no **Azure SQL Database** (banco individual). Nesse caso, prefira tabela outbox transacional integrada ao Azure Service Bus ou Azure Queue Storage.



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
## Conclusão e Referências

O Service Broker é excelente quando você precisa de processamento assíncrono estritamente transacional e ordenado dentro do SQL Server ou Azure SQL Managed Instance. Trate fechamento de diálogos (`EndDialog`), poison messages e monitoramento da `sys.transmission_queue` desde o primeiro dia.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
