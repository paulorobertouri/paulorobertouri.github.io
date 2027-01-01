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



## Réutiliser Deux Documents XML

Les exemples utilisent `dbo.XQueryDocumentProbe`: le document 1 contient `Heading=Reminder`, le document 2 contient `Heading=Reply`.

## value(): Extraire une Valeur Typée

```sql
SELECT
  probe.DocumentId,
  noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
1 | Reminder
2 | Reply
```

## exist(): Tester l'Existence d'un Chemin

```sql
SELECT DocumentId
FROM dbo.XQueryDocumentProbe
WHERE Payload.exist('/note[id="2"]') = 1;
```

```text
DocumentId
2
```

## nodes(): Transformer des Nœuds en Lignes

```sql
SELECT
  probe.DocumentId,
  noteNode.value('date[1]', 'date') AS EventDate
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode);
```

```text
1 | 2026-01-15
2 | 2026-01-16
```

## modify(): Remplacer un Texte et un Attribut

```sql
DECLARE @Xml XML = N'<Wardrobe><Product Id="1">Nike</Product></Wardrobe>';
SET @Xml.modify('replace value of (/Wardrobe/Product/text())[1] with ("Adidas")');
SET @Xml.modify('replace value of (/Wardrobe/Product/@Id)[1] with ("4")');
SELECT @Xml;
```

```text
<Wardrobe><Product Id="4">Adidas</Product></Wardrobe>
```

## WITH XMLNAMESPACES: Lire les Espaces de Noms

Déclarez l'espace de noms par défaut et les préfixes avant l'expression XPath:

```sql
WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/',
                    'http://tempuri2.org/' AS ns2)
SELECT regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
```

```text
Active
```

La configuration complète, les tests et les preuves sont disponibles dans le [laboratoire XQuery](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/querying-xml-with-xquery).

## Articles Connexes

- [Générer du XML avec FOR XML](/fr/articles/generating-xml-with-for-xml/)
- [Colonnes XML et Index XML](/fr/articles/xml-columns-and-primary-xml-indexes/)

## Conclusion et Références

Utilisez `nodes()` et `value()` pour l'extraction structurée, `exist()` pour le filtrage, `modify()` pour les retouches ciblées et `WITH XMLNAMESPACES` dès qu'un espace de noms est présent.

- [Microsoft Learn: xml Data Type Methods](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-type-methods)
- [Microsoft Learn: XML Data Modification Language (XML DML)](https://learn.microsoft.com/en-us/sql/t-sql/xml/xml-data-modification-language-xml-dml)
- [Microsoft Learn: Add Namespaces to Queries with WITH XMLNAMESPACES](https://learn.microsoft.com/en-us/sql/relational-databases/xml/add-namespaces-to-queries-with-with-xmlnamespaces)
