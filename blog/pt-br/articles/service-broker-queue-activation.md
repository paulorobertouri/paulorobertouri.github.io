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



## Exemplo Curto Executável

### Criar um pequeno resultado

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

### Verificar o resultado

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

## Conclusão e Referências

Use ativação para processamento assíncrono controlado dentro do SQL Server, não como worker interminável. O laboratório verifica drenagem da fila, registro do resultado e fechamento da conversa.

- [Microsoft Learn: Ativação interna](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedures de ativação](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
