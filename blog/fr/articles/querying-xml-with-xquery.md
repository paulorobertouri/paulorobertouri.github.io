# Interroger et modifier du XML avec XQuery dans SQL Server

> Lisez, décomposez en lignes, modifiez et interrogez du XML avec espaces de noms dans SQL Server 2022 via query(), value(), exist(), nodes(), modify() et WITH XMLNAMESPACES.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: XQuery, XML, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery

## Problème

Stocker du XML dans SQL Server reste peu utile si les requêtes doivent recourir à `LIKE` sur du texte ou rapatrier tout le document côté application. De plus, dès qu'un document déclare un espace de noms par défaut (`xmlns="http://..."`), un chemin XPath sans `WITH XMLNAMESPACES` renvoie silencieusement zéro ligne.

L'objectif est d'extraire des colonnes typées, projeter des nœuds répétés en lignes, modifier des nœuds de manière atomique via XML DML et résoudre les espaces de noms dans SQL Server 2022.

## Solution et Architecture

```mermaid
flowchart LR
  Doc[(Charge xml)] --> Read[query / value / exist]
  Doc --> Shred[nodes via CROSS APPLY]
  Doc --> Mutate[modify: replace / insert / delete]
  Doc --> Ns[WITH XMLNAMESPACES]
  Read --> Result[Valeurs T-SQL typées]
  Shred --> Result
  Mutate --> Updated[Document xml mis à jour]
  Ns --> Result
```

- `query()` retourne un fragment XML.
- `value()` extrait une valeur scalaire typée (exige un singleton `[1]`).
- `exist()` évalue un prédicat booléen dans `WHERE`.
- `nodes()` décompose les éléments répétés en lignes avec `CROSS APPLY`.
- `modify()` applique les opérations XML DML (`replace value of`, `insert`, `delete`).
- `WITH XMLNAMESPACES` déclare les espaces de noms par défaut et préfixés.

## Cas d'Usage, Compromis et Limites

- **Espaces de noms silencieux** : Omettre `WITH XMLNAMESPACES` sur un XML avec `xmlns` renvoie un jeu vide sans erreur.
- **Option de session requise** : `SET QUOTED_IDENTIFIER ON` est indispensable pour toute méthode du type `xml`.
- **Filtrage** : Privilégiez `.exist()` à `.value()` dans `WHERE` afin d'exploiter les index XML.
- **Portée de `.modify()`** : Chaque appel effectue une seule opération XML DML.
- **Azure SQL** : L'ensemble de ces méthodes se comporte à l'identique sur SQL Server 2022 et Azure SQL Database.



## Exemple Court Exécutable

### Créer un petit résultat

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

SELECT @Xml.value('(Catalog/Product/@Id)[1]', 'INT') AS ProductId,
       @Xml.value('(Catalog/Product/Name)[1]', 'NVARCHAR(100)') AS ProductName;
```

Résultat attendu:

```text
1 | Bike Rack
PASS: matching Product was found.
```

### Vérifier le résultat

```sql
DECLARE @Xml XML = N'<Catalog><Product Id="1"><Name>Bike Rack</Name></Product></Catalog>';

IF @Xml.exist('/Catalog/Product[@Id=1]') = 1
  PRINT 'PASS: matching Product was found.';
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Conclusion et Références

Utilisez `nodes()` et `value()` pour l'extraction structurée, `exist()` pour le filtrage, `modify()` pour les retouches ciblées et `WITH XMLNAMESPACES` dès qu'un espace de noms est présent.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
