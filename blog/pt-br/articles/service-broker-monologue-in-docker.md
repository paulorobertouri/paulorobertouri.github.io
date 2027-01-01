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



## Tipo de Mensagem

Um tipo de mensagem valida o conteúdo enviado:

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

## Fila e Serviço

```sql
CREATE QUEUE dbo.SqlFromHellQueue;
CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Abrir Diálogo e Enviar

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest
(N'<Request><OrderId>1001</OrderId></Request>');
```

## Receber e Fechar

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

A configuração completa está no [laboratório de monólogo](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker).

## Artigos Relacionados

- [Diálogo Cross-Database do Service Broker](/pt-br/articles/service-broker-cross-database-dialog/)
- [Ativação de Fila do Service Broker](/pt-br/articles/service-broker-queue-activation/)

## Conclusão e Referências

O Service Broker é excelente quando você precisa de processamento assíncrono estritamente transacional e ordenado dentro do SQL Server ou Azure SQL Managed Instance. Trate fechamento de diálogos (`EndDialog`), poison messages e monitoramento da `sys.transmission_queue` desde o primeiro dia.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
