# Ativação de filas do Service Broker para processamento assíncrono

> Processe mensagens assincronamente com procedures de ativação, loops bounded, proteção contra poison messages e resultados observáveis.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, Ativação de fila, Assíncrono, SQL Server

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation

## Problema

Um banco pode enviar trabalho para uma fila sem esperar pelo processamento downstream. A fila ainda precisa de um leitor controlado que receba mensagens fora da transação de origem, atualize o estado da aplicação e feche cada conversa corretamente.

A procedure de ativação é esse leitor. Ela começa automaticamente quando o SQL Server detecta mensagens pendentes e deve receber uma quantidade limitada, sair quando a fila estiver vazia e parar com segurança após falhas repetidas.

## Ciclo de Vida da Ativação

A fila ativa uma procedure iniciando leitores quando chegam mensagens. Cada leitor processa uma ou várias mensagens em loops curtos, confirma somente o trabalho bem-sucedido e retorna quando não há mensagens restantes.

```mermaid
flowchart LR
  Sender[Transação de origem] --> Queue[Fila do Service Broker]
  Queue --> Reader[Leitor de ativação]
  Reader --> Receive[WAITFOR RECEIVE]
  Receive --> Commit[Processar e confirmar]
  Receive --> EndDialog[EndDialog ou Error]
  Commit --> Queue
```

## Exemplo Mínimo

Este loop processa uma mensagem XML e sai quando não resta nenhum item:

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

Resultado esperado: `SqlFromHellRequest` e o `OrderId` solicitado.

## Loop de Recebimento

Use `WAITFOR (RECEIVE ...)` com timeout curto para não manter leitores indefinidamente. Ramifique por `message_type_name`, pois `EndDialog` e `Error` são tipos de mensagem de sistema.

Mantenha o loop limitado. Fechar uma conversa após processar sua requisição é diferente de drenar todas as mensagens sem regra. Configure o número de leitores e observe CPU, I/O, locks e profundidade da fila.

## Poison Messages e Idempotência

Um rollback pode devolver a mesma mensagem para a fila. A procedure de ativação deve tornar efeitos laterais idempotentes e rejeitar payloads malformados antes de escrever dados da aplicação.

O SQL Server desativa uma fila após rollbacks repetidos de poison messages. Monitore o estado da fila e `sys.transmission_queue`, registre falhas, mova mensagens inválidas para uma política explícita de dead-letter e reative somente após corrigir o problema.

## Tradeoffs e Falhas

A ativação é adequada para trabalho local no banco que se beneficia de entrega ordenada e enqueue transacional. Não substitui um fleet externo resiliente e não deve chamar APIs lentas dentro da transação de recebimento.

Use ativação para trabalho limitado no banco, mantenha chamadas externas fora da transação SQL e armazene IDs de correlação para que retries e entregas duplicadas permaneçam observáveis. Azure SQL Database não oferece filas do Service Broker; use Azure Queue Storage ou Azure Service Bus nessa plataforma.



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
## Conclusão e Referências

Use ativação para processamento assíncrono controlado dentro do SQL Server, não como worker interminável. O laboratório verifica drenagem da fila, registro do resultado e fechamento da conversa.

- [Microsoft Learn: Ativação interna](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedures de ativação](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
