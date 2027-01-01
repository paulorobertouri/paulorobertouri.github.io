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



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-storage.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/src/03-demo-storage.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. Reading scalar properties from indexed XML column --';
SELECT
    DocumentId,
    Payload.value('(Document/OrderId)[1]', 'int') AS OrderId,
    Payload.value('(Document/Status)[1]', 'nvarchar(20)') AS StatusName,
    Payload.value('(Document/Total)[1]', 'decimal(10, 2)') AS TotalAmount,
    SearchKey
FROM dbo.XmlDocumentProbe
ORDER BY DocumentId;

PRINT '-- 2. Filtering with exist() and shredding with nodes() --';
SELECT
    doc.DocumentId,
    node.value('OrderId[1]', 'int') AS OrderId,
    node.value('Status[1]', 'nvarchar(20)') AS StatusName,
    node.value('Total[1]', 'decimal(10, 2)') AS TotalAmount
FROM dbo.XmlDocumentProbe AS doc
CROSS APPLY doc.Payload.nodes('/Document') AS shredded(node)
WHERE doc.Payload.exist('/Document/Status[.="Paid"]') = 1
ORDER BY doc.DocumentId;

PRINT '-- 3. Inspecting created XML indexes in sys.xml_indexes --';
SELECT
    name AS IndexName,
    xml_index_type_description AS IndexKind,
    secondary_type_desc AS SecondaryType
FROM sys.xml_indexes
WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
ORDER BY xml_index_type, name;
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @PaidCount int =
(
    SELECT COUNT(*)
    FROM dbo.XmlDocumentProbe
    WHERE Payload.exist('/Document/Status[.="Paid"]') = 1
);

IF @PaidCount <> 2
    THROW 50301, 'FAIL: Expected 2 Paid XML documents.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload'
)
    THROW 50302, 'FAIL: Missing Primary XML index.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload_Property'
      AND secondary_type = 'R'
)
    THROW 50303, 'FAIL: Missing Secondary PROPERTY XML index.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.xml_indexes
    WHERE object_id = OBJECT_ID(N'dbo.XmlDocumentProbe')
      AND name = N'IX_XmlDocumentProbe_Payload_Path'
      AND secondary_type = 'P'
)
    THROW 50304, 'FAIL: Missing Secondary PATH XML index.', 1;

PRINT 'PASS: XML exist() filtering matched 2 Paid documents.';
PRINT 'PASS: Primary, Secondary PROPERTY, and Secondary PATH XML indexes verified in sys.xml_indexes.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.XmlDocumentProbe (3 rows) with primary, PROPERTY, and PATH XML indexes.

=== src/03-demo-storage.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. Reading scalar properties from indexed XML column --
DocumentId OrderId StatusName TotalAmount SearchKey
---------- ------- ---------- ----------- ---------
1 1001 Paid 49.90 1001
2 1002 Pending 89.90 1002
3 1003 Paid 125.00 1003
-- 2. Filtering with exist() and shredding with nodes() --
DocumentId OrderId StatusName TotalAmount
---------- ------- ---------- -----------
1 1001 Paid 49.90
3 1003 Paid 125.00
-- 3. Inspecting created XML indexes in sys.xml_indexes --
IndexName IndexKind SecondaryType
--------- --------- -------------
IX_XmlDocumentProbe_Payload PRIMARY_XML NULL
IX_XmlDocumentProbe_Payload_Path SECONDARY_XML PATH
IX_XmlDocumentProbe_Payload_Property SECONDARY_XML PROPERTY
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/xml-columns-and-primary-xml-indexes/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: XML exist() filtering matched 2 Paid documents.
PASS: Primary, Secondary PROPERTY, and Secondary PATH XML indexes verified in sys.xml_indexes.
```
## Conclusion et Références

Gardez les clés de recherche dans des colonnes relationnelles, réservez `xml` aux hiérarchies réelles et n'ajoutez des index XML qu'après avoir évalué le compromis entre accélération des lectures et coût d'écriture.

- [Microsoft Learn: XML Indexes (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/xml-indexes-sql-server)
- [Microsoft Learn: CREATE PRIMARY XML INDEX (Transact-SQL)](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-xml-index-transact-sql)
- [Microsoft Learn: sys.xml_indexes (Transact-SQL)](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-xml-indexes-transact-sql)
