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



## Exemple Court Exécutable

### Créer un petit résultat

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

Résultat attendu:

```text
SqlFromHellRequest | 1001
PASS: activation processed 1001.
```

### Vérifier le résultat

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

## Conclusion et Références

Utilisez l'activation pour un traitement asynchrone contrôlé dans SQL Server, pas comme worker sans limite. Le laboratoire vérifie la vidange de la file, l'enregistrement des résultats et la fermeture des conversations.

- [Microsoft Learn: Activation interne](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-service-broker-internal-activation)
- [Microsoft Learn: Procedures d'activation](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/activation-stored-procedure)
- [Microsoft Learn: Poison Message Handling](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/poison-message-handling)
