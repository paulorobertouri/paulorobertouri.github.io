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



## Tipos de Mensagem Correspondentes

```sql
CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
```

## Contrato Correspondente

```sql
CREATE CONTRACT SfhDialogContract
(
  SfhRequest SENT BY INITIATOR,
  SfhResponse SENT BY TARGET
);
```

## Enviar a Requisição

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest
(N'<Request><CorrelationKey>REQ-1001</CorrelationKey></Request>');
```

## Responder no Banco de Destino

```sql
RECEIVE TOP (1) @Request = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SfhTargetQueue;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhResponse
(N'<Response><CorrelationKey>REQ-1001</CorrelationKey><Status>processed</Status></Response>');
```

## Receber a Resposta e Fechar

```text
processed
PASS: REQ-1001 response recorded.
```

A configuração completa está no [laboratório cross-database](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog).

## Artigos Relacionados

- [Monólogo do Service Broker](/pt-br/articles/service-broker-monologue-in-docker/)
- [Ativação de Fila do Service Broker](/pt-br/articles/service-broker-queue-activation/)

## Conclusão e Referências

Use contratos explícitos de requisição e resposta, uma conversa por operação lógica e monitoramento observável do ciclo de vida. O laboratório verifica a troca completa no SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Segurança do Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Rotas](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
