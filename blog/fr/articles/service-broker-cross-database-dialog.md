# Service Broker : dialogues requête-réponse entre bases

> Concevez une conversation entre deux bases SQL Server avec contrats, routes, autorisations et gestion des erreurs explicites.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2027-01-01
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: Service Broker, SQL Server, Dialogue, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog

## Problème

Une charge distribuée demande parfois qu'une base sollicite un résultat auprès d'une autre tout en conservant la transaction initiatrice. Un appel de procédure distante laisse les retries, la livraison et la corrélation de réponse hors du moteur SQL Server.

Service Broker transporte cette requête et cette réponse dans une conversation transactionnelle et ordonnée. La topologie reste fiable seulement si les types de message et les contrats sont identiques dans les deux bases et si la sécurité est délibérée.

## Exemple Minimal

Un seul dialogue peut envoyer une requête avant l'implémentation complète du service cible:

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

Résultat attendu: un message `SfhRequest` livré avec `REQ-1001`.

## Modèle de Conversation

La conversation possède un initiateur et une cible. L'initiateur envoie une requête, la cible la reçoit et répond sur le même identifiant de conversation, puis chaque côté ferme la conversation après le dernier message applicatif ou système.

```mermaid
sequenceDiagram
  participant A as Base Applicative
  participant I as File de l'Initiateur
  participant T as File Cible
  participant B as Base Cible
  A->>I: Ouvrir le dialogue
  I->>T: Envoyer la requête XML
  B->>T: Recevoir la requête
  B->>I: Envoyer la réponse XML
  A->>I: Recevoir la réponse
  A->>I: Fermer la conversation
  B->>T: Fermer la conversation
```

## Sécurité et Routage

Les types de message et les contrats doivent avoir des définitions équivalentes dans les deux bases. Les dialogues locaux peuvent utiliser des routes et certificats restreints. Les topologies distantes exigent aussi des endpoints et une sécurité de route.

N'utilisez pas `TRUSTWORTHY ON` comme substitut générique aux autorisations Service Broker. Cette option accorde un accès beaucoup plus large. Préférez des certificats ou l'authentification Windows avec les permissions minimales nécessaires.

## Limites de Fiabilité

Chaque handle de conversation relie une requête à une réponse. Ne réutilisez pas un handle fermé ou annulé. Ne supposez pas que la réponse arrive avant le commit de la transaction initiatrice.

Gérez explicitement les messages `Error` et `EndDialog`. Surveillez `sys.transmission_queue` pour les messages non livrés et `sys.conversation_endpoints` pour l'état des conversations. Définissez timeout, retry et traitement dead-letter dans l'application.

## Cas d'Usage et Compromis

Les dialogues inter-bases conviennent aux topologies SQL Server contrôlées qui exigent des échanges transactionnels, ordonnés et asynchrones. Ils conviennent mal aux API exposées sur Internet, aux gros payloads ou aux systèmes exigeant des retries externes durables.

Pour Azure SQL Database, utilisez Azure Service Bus ou Queue Storage avec une outbox explicite. Azure SQL Managed Instance peut supporter Service Broker, mais le réseau et les routes doivent être validés.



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
## Conclusion et Références

Utilisez des contrats explicites de requête-réponse, une conversation par opération logique et une observation complète du cycle de vie. Le laboratoire vérifie cet échange sur SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Sécurité Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Routes](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
