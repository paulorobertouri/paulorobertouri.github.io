# Service Broker : monologue, dialogue, activation et messages XML

> Exécutez un laboratoire asynchrone Service Broker dans SQL Server 2022 avec contrats XML, files, activation interne, fermeture EndDialog et preuves réelles.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker

## Problème

Exécuter des traitements lourds de façon synchrone dans une transaction SQL prolonge la durée des verrous et pénalise chaque appelant. À l'inverse, publier vers un broker externe sans motif outbox expose à des incohérences de double écriture.

Service Broker fournit une messagerie asynchrone strictement transactionnelle au cœur de SQL Server, à condition de maîtriser le contrat, la file, l'activation interne et la fermeture des conversations (`EndDialog`).

## Solution et Architecture

```mermaid
sequenceDiagram
  participant Caller as Appelant T-SQL
  participant Queue as dbo.SqlFromHellQueue
  participant Proc as Proc Activation
  participant Result as Table ActivationResult
  Caller->>Queue: BEGIN DIALOG + SEND Requête XML
  Queue->>Proc: Activation interne réveille le lecteur
  Proc->>Result: INSERT OrderId extrait
  Proc->>Queue: END CONVERSATION (émet EndDialog)
  Queue-->>Proc: RECEIVE EndDialog + ferme le dialogue
```

## Exemple Minimal

Voici la conversation minimale: ouvrir un dialogue, envoyer un XML puis fermer après lecture:

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest (N'<Request><OrderId>1001</OrderId></Request>');
```

Résultat attendu: un message XML avec `OrderId` égal à `1001`.

## Cas d'Usage, Compromis et Limites

- **Fermeture des dialogues (`EndDialog`)** : Traitez toujours les messages système `EndDialog` et `Error` afin d'éviter la fuite d'entrées dans `sys.conversation_endpoints`.
- **Messages empoisonnés** : Cinq rollbacks consécutifs désactivent automatiquement la file (`STATUS = OFF`).
- **Différence Azure SQL** : Service Broker est pris en charge dans SQL Server et **Azure SQL Managed Instance**, mais **pas** dans **Azure SQL Database**.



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
## Conclusion et Références

Service Broker reste un excellent choix pour un traitement asynchrone transactionnel natif dans SQL Server ou Azure SQL Managed Instance, à condition de gérer rigoureusement `EndDialog`, les erreurs et la surveillance des files.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
