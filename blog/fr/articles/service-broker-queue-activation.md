# Activation des files Service Broker pour le traitement asynchrone

> Traitez les messages de façon asynchrone avec des procédures d'activation, des boucles bornées, la protection contre les messages empoisonnés et des résultats observables.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, Activation, Asynchrone, SQL Server

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-queue-activation

## Problème

Une base peut envoyer du travail dans une file sans attendre son traitement aval. Cette file exige un lecteur contrôlé qui reçoit les messages hors de la transaction initiatrice, met à jour l'état applicatif et ferme correctement chaque conversation.

Une procédure d'activation joue ce rôle. Elle démarre automatiquement lorsque SQL Server détecte des messages. Elle doit recevoir un nombre borné de messages, sortir lorsque la file est vide et s'arrêter après des échecs répétés.

## Cycle de Vie de l'Activation

La file active une procédure en démarrant des lecteurs lorsque des messages arrivent. Chaque lecteur traite un ou plusieurs messages dans une boucle courte, valide seulement le travail réussi et retourne quand la file est vide.

```mermaid
flowchart LR
  Sender[Transaction émettrice] --> Queue[File Service Broker]
  Queue --> Reader[Lecteur activé]
  Reader --> Receive[WAITFOR RECEIVE]
  Receive --> Commit[Traiter et valider]
  Receive --> EndDialog[EndDialog ou Error]
  Commit --> Queue
```

## Exemple Minimal

Cette boucle traite un message XML puis quitte lorsque la file ne contient plus d'élément:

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

Résultat attendu: `SqlFromHellRequest` et l'`OrderId` demandé.

## Boucle de Réception

Utilisez `WAITFOR (RECEIVE ...)` avec un timeout court afin de ne pas conserver les lecteurs indéfiniment. Branchez sur `message_type_name`, car `EndDialog` et `Error` sont des types de système.

Gardez la boucle bornée. Fermer une conversation après le traitement de sa requête n'est pas équivalent à vider toutes les files sans politique. Limitez les lecteurs et surveillez CPU, I/O, verrouillages et profondeur de file.

## Messages Empoisonnés et Idempotence

Un rollback peut remettre le même message dans la file. La procédure d'activation doit rendre ses effets latéraux idempotents et rejeter les payloads malformés avant d'écrire les données applicatives.

SQL Server désactive une file après des rollbacks répétés de messages empoisonnés. Surveillez l'état de la file et `sys.transmission_queue`, journalisez les erreurs, déplacez les messages invalides vers une politique dead-letter explicite et redémarrez après correction.

## Compromis et Pannes

L'activation convient à un travail local dans SQL Server qui bénéficie d'une livraison ordonnée et d'une mise en file transactionnelle. Elle ne remplace pas une flotte externe résiliente et ne doit pas appeler une API lente dans la transaction de réception.

Utilisez l'activation pour un travail borné dans SQL, gardez les appels externes hors transaction et stockez les identifiants de corrélation afin que retries et doublons restent observables. Azure SQL Database ne prend pas Service Broker en charge; utilisez Azure Queue Storage ou Azure Service Bus.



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
## Conclusion et Références

Utilisez l'activation pour un traitement asynchrone contrôlé dans SQL Server, pas comme worker sans limite. Le laboratoire vérifie la vidange de la file, l'enregistrement des résultats et la fermeture des conversations.

- [Microsoft Learn: Activation interne](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedures d'activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
