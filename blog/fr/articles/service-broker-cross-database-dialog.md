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



## Types de Messages Correspondants

```sql
CREATE MESSAGE TYPE SfhRequest VALIDATION = WELL_FORMED_XML;
CREATE MESSAGE TYPE SfhResponse VALIDATION = WELL_FORMED_XML;
```

## Contrat Correspondant

```sql
CREATE CONTRACT SfhDialogContract
(
  SfhRequest SENT BY INITIATOR,
  SfhResponse SENT BY TARGET
);
```

## Envoyer la Requête

```sql
DECLARE @DialogHandle UNIQUEIDENTIFIER;
BEGIN DIALOG CONVERSATION @DialogHandle
FROM SERVICE SfhInitiatorService TO SERVICE N'SfhTargetService'
ON CONTRACT SfhDialogContract WITH ENCRYPTION = OFF;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhRequest
(N'<Request><CorrelationKey>REQ-1001</CorrelationKey></Request>');
```

## Répondre dans la Base Cible

```sql
RECEIVE TOP (1) @Request = CAST(message_body AS XML),
  @DialogHandle = conversation_handle
FROM dbo.SfhTargetQueue;
SEND ON CONVERSATION @DialogHandle
MESSAGE TYPE SfhResponse
(N'<Response><CorrelationKey>REQ-1001</CorrelationKey><Status>processed</Status></Response>');
```

## Recevoir la Réponse et Fermer

```text
processed
PASS: REQ-1001 response recorded.
```

La configuration complète est disponible dans le [laboratoire cross-database](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/service-broker-cross-database-dialog).

## Articles Connexes

- [Monologue Service Broker](/fr/articles/service-broker-monologue-in-docker/)
- [Activation de File Service Broker](/fr/articles/service-broker-queue-activation/)

## Conclusion et Références

Utilisez des contrats explicites de requête-réponse, une conversation par opération logique et une observation complète du cycle de vie. Le laboratoire vérifie cet échange sur SQL Server 2022.

- [Microsoft Learn: Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker)
- [Microsoft Learn: Sécurité Service Broker](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-security)
- [Microsoft Learn: Routes](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/routes)
