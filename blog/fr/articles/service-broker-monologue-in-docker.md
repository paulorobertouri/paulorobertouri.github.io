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



## Type de Message

Un type de message valide le contenu envoyé:

```sql
CREATE MESSAGE TYPE SqlFromHellRequest
VALIDATION = WELL_FORMED_XML;
```

## Contrat

```sql
CREATE CONTRACT SqlFromHellContract
(
  SqlFromHellRequest SENT BY INITIATOR
);
```

## File et Service

```sql
CREATE QUEUE dbo.SqlFromHellQueue;
CREATE SERVICE SqlFromHellService
ON QUEUE dbo.SqlFromHellQueue (SqlFromHellContract);
```

## Ouvrir le Dialogue et Envoyer

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SqlFromHellService TO SERVICE N'SqlFromHellService'
ON CONTRACT SqlFromHellContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SqlFromHellRequest
(N'<Request><OrderId>1001</OrderId></Request>');
```

## Recevoir et Fermer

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

La configuration complète est disponible dans le [laboratoire monologue](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-monologue-in-docker).

## Articles Connexes

- [Dialogue Cross-Database Service Broker](/fr/articles/service-broker-cross-database-dialog/)
- [Activation de File Service Broker](/fr/articles/service-broker-queue-activation/)

## Conclusion et Références

Service Broker reste un excellent choix pour un traitement asynchrone transactionnel natif dans SQL Server ou Azure SQL Managed Instance, à condition de gérer rigoureusement `EndDialog`, les erreurs et la surveillance des files.

- [Microsoft Learn: SQL Server Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-monologue-in-docker)
- [Microsoft Learn: Service Broker Activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/service-broker-monologue-in-docker-activation)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
