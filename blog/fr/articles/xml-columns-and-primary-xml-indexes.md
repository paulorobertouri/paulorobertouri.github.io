# Colonnes XML et index XML primaires ou secondaires

> Concevez un stockage hybride relationnel et xml dans SQL Server 2022, créez des index XML primaires et secondaires et vérifiez les métadonnées sous Docker.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: advanced
- Tags: XML, XML Index, SQL Server, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes

## Problème

Stocker des documents hiérarchiques en `nvarchar(max)` force SQL Server à ré-analyser le texte à chaque lecture sans garantie de validité XML. À l'inverse, interroger une colonne `xml` sans indexation entraîne une décomposition complète du document à chaque requête.

L'objectif est un modèle hybride : conserver les clés stables (`DocumentId`, `SearchKey`) en colonnes relationnelles et placer la hiérarchie dans une colonne `xml` appuyée par un index XML primaire et des index secondaires `PROPERTY` et `PATH`.

## Solution et Architecture

```mermaid
flowchart TD
  Table[(dbo.XmlDocumentProbe + PK Clustered)] --> Primary[Index XML primaire : tous les nœuds]
  Primary --> Prop[Secondaire FOR PROPERTY : lectures multiples]
  Primary --> Path[Secondaire FOR PATH : filtres exist() par chemin]
  Primary --> Val[Secondaire FOR VALUE : recherche par valeur]
```

- **Index XML primaire** : prérequis pour tout index XML secondaire.
- **Secondaire `FOR PROPERTY`** : optimise la lecture de plusieurs valeurs par ligne.
- **Secondaire `FOR PATH`** : accélère les prédicats `.exist()` ciblant un chemin XPath précis.

## Cas d'Usage, Compromis et Limites

- **Stockage et écritures** : Un index XML primaire occupe souvent 2 à 5 fois la taille du XML brut et ralentit `INSERT`, `UPDATE` et `DELETE`.
- **Alternative relationnelle** : Si seuls un ou deux champs scalaires servent au filtrage, préférez des colonnes relationnelles ou calculées persistées.
- **Clé primaire clustered** : Indispensable sur la table de base avant la création de l'index XML primaire.
- **Azure SQL** : Compatible sur SQL Server 2022 et Azure SQL Database.



## Exemple Court Exécutable

### Créer un petit résultat

```sql
CREATE PRIMARY XML INDEX IX_XmlDocument_Primary
ON dbo.XmlDocumentProbe(DocumentXml);
```

Résultat attendu:

```text
Primary index: 1
Secondary PROPERTY index: 1
PASS: XML indexes verified.
```

### Vérifier le résultat

```sql
CREATE XML INDEX IX_XmlDocument_Property
ON dbo.XmlDocumentProbe(DocumentXml)
USING XML INDEX IX_XmlDocument_Primary
FOR PROPERTY;
```

The complete setup, assertion scripts, and full evidence are in the [runnable lab](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/xml-columns-and-primary-xml-indexes).

## Conclusion et Références

Gardez les clés de recherche dans des colonnes relationnelles, réservez `xml` aux hiérarchies réelles et n'ajoutez des index XML qu'après avoir évalué le compromis entre accélération des lectures et coût d'écriture.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
