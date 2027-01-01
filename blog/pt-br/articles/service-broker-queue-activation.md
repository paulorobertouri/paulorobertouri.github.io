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
sequenceDiagram
  participant Sender as Transação de origem
  participant Queue as Fila do Service Broker
  participant Reader as Leitor de ativação

  Sender->>Queue: Envia mensagem XML
  Queue->>Reader: Ativa o leitor
  Reader->>Queue: WAITFOR RECEIVE

  alt Mensagem da aplicação
    Reader->>Reader: Insere o resultado e confirma
    Reader->>Queue: END CONVERSATION
  else EndDialog ou Error
    Reader->>Queue: Fecha o handle da conversa
  else Fila vazia
    Reader->>Reader: Timeout e sai do loop
  end

  Note over Queue,Reader: Repete apenas para mensagens restantes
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



## Crie a Fila

```sql
CREATE QUEUE dbo.SqlFromHellQueue;
CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Crie a Procedure de Recebimento

```sql
CREATE PROCEDURE dbo.ServiceBrokerActivationProc
AS
BEGIN
  DECLARE @Message XML, @Handle UNIQUEIDENTIFIER, @Type SYSNAME;
  WAITFOR (
    RECEIVE TOP (1) @Message = CAST(message_body AS XML),
      @Handle = conversation_handle, @Type = message_type_name
    FROM dbo.SqlFromHellQueue
  ), TIMEOUT 1000;
END;
```

## Habilite a Ativação

```sql
ALTER QUEUE dbo.SqlFromHellQueue WITH ACTIVATION
(STATUS = ON, PROCEDURE_NAME = dbo.ServiceBrokerActivationProc,
 MAX_QUEUE_READERS = 1, EXECUTE AS OWNER);
```

## Envie uma Mensagem

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest
(N'<Request><OrderId>1001</OrderId></Request>');
```

## Verifique o Resultado Assíncrono

```text
1001 | SqlFromHellRequest
0
PASS: activation processed 1001 and drained the queue.
```

A configuração completa está no [laboratório de ativação](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation).

## Artigos Relacionados

- [Monólogo do Service Broker](/pt-br/articles/service-broker-monologue-in-docker/)
- [Diálogo Cross-Database do Service Broker](/pt-br/articles/service-broker-cross-database-dialog/)

## Conclusão e Referências

Use ativação para processamento assíncrono controlado dentro do SQL Server, não como worker interminável. O laboratório verifica drenagem da fila, registro do resultado e fechamento da conversa.

- [Microsoft Learn: Ativação interna](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedures de ativação](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
