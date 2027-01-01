# Générer du XML avec FOR XML dans SQL Server

> Générez du XML déterministe dans SQL Server 2022 avec RAW, AUTO, PATH, EXPLICIT, XSINIL et BINARY BASE64, accompagné d'un laboratoire Docker autonome.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: FOR XML, XML, T-SQL, Docker

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml

## Problème

De nombreuses intégrations exigent encore des contrats XML stricts : échanges SOAP, facturation électronique, flux ERP historiques et messages Service Broker. Construire du XML par concaténation de chaînes en T-SQL casse sur les caractères spéciaux (`<`, `&`, `"`), dégrade la sémantique des valeurs `NULL` et masque les dérives de structure.

La clause `FOR XML` de SQL Server gère l'échappement, le typage, les valeurs nulles et l'encodage Base64 directement dans le moteur. Encore faut-il choisir le bon mode (`RAW`, `AUTO`, `PATH` ou `EXPLICIT`) et protéger le contrat par des assertions reproductibles.

## Solution et Architecture

```mermaid
flowchart LR
  Query[ForXmlCategory + ForXmlProduct] --> Raw[RAW: one element per row]
  Query --> Auto[AUTO: nested by joined tables]
  Query --> Path[PATH: explicit attributes and elements]
  Query --> Explicit[EXPLICIT: explicit Tag and Parent]
  Raw --> Result[XML result plus TYPE]
  Auto --> Result
  Path --> Result
  Explicit --> Result
```

- **RAW** produit un élément plat par ligne.
- **AUTO** déduit l'imbrication de l'ordre des jointures, pratique pour un export rapide mais fragile pour un contrat externe.
- **PATH** est le choix moderne recommandé : les alias expriment directement attributs (`@id`) et sous-éléments (`Name/text()`).
- **EXPLICIT** s'appuie sur `Tag` et `Parent` pour les schémas historiques atypiques.
- Ajoutez toujours `TYPE` lors de l'affectation à une variable `xml` ou dans une sous-requête.

## Cas d'Usage, Compromis et Pièges Réels

- **Piège réel 1 (alias `@` avec RAW et AUTO)** : Dans `PATH`, `@id` désigne un attribut. Dans `RAW` et `AUTO`, les colonnes sont déjà des attributs par défaut ; préfixer par `@` génère `_x0040_id`.
- **Piège réel 2 (`Msg 1086` avec `EXPLICIT` + `UNION ALL`)** : Affecter `FOR XML EXPLICIT` contenant `UNION ALL` dans une sous-requête déclenche l'erreur 1086. Encapsulez le `UNION ALL` dans une table dérivée ou une CTE avant `FOR XML EXPLICIT`.
- **Valeurs nulles et binaires** : `ELEMENTS ABSENT` omet les nœuds nuls, `ELEMENTS XSINIL` produit `xsi:nil="true"`, et `BINARY BASE64` augmente la taille d'environ 33 %.
- **Azure SQL** : L'ensemble de ces modes fonctionne de façon cohérente sur SQL Server 2022 et Azure SQL Database.



## Réutiliser les Mêmes Tables

Tous les exemples ci-dessous utilisent le même scénario avec deux petites tables:

```sql
SELECT CategoryId, CategoryName
FROM dbo.ForXmlCategory;

SELECT ProductId, CategoryId, ProductName, MiddleName
FROM dbo.ForXmlProduct;
```

Vous obtenez des catégories comme `Accessories` et `Clothing`, ainsi que des produits comme `Bike Rack` et `Bike Stand`. Ainsi, seul le mode XML observé change.

```text
Accessories (1) | Clothing (2)
Bike Rack (1) | Bike Stand (2) | Road Helmet (3)
```

## FOR XML RAW: Un Élément par Ligne

`RAW` est la forme la plus directe. Chaque ligne devient un élément, et les colonnes sont des attributs par défaut.

```sql
SELECT ProductId AS id, ProductName, CategoryId
FROM dbo.ForXmlProduct
ORDER BY ProductId
FOR XML RAW('Product'), ROOT('Products'), TYPE;
```

Chaque produit possède son propre élément:

```text
<Products>
  <Product id="1" ProductName="Bike Rack" CategoryId="1"/>
  <Product id="2" ProductName="Bike Stand" CategoryId="1"/>
</Products>
```

Avec `RAW`, utilisez des alias simples. Avec `AS @id`, SQL Server peut encoder `@` sous `_x0040_id`.

## FOR XML AUTO: Laisser le JOIN Définir la Hiérarchie

`AUTO` déduit la hiérarchie à partir de l'ordre des tables et des jointures.

```sql
SELECT category.CategoryName AS name,
       product.ProductName AS Product
FROM dbo.ForXmlCategory AS category
INNER JOIN dbo.ForXmlProduct AS product
  ON product.CategoryId = category.CategoryId
ORDER BY category.CategoryId, product.ProductId
FOR XML AUTO, ROOT('Catalog'), TYPE;
```

```text
<Catalog>
  <category name="Accessories">
    <product Product="Bike Rack"/>
    <product Product="Bike Stand"/>
  </category>
  <category name="Clothing">
    <product Product="Road Helmet"/>
  </category>
</Catalog>
```

Ce format est concis, mais une inférence implicite ne convient pas aux contrats externes stricts.

## FOR XML PATH: Contrôler Chaque Attribut et Élément

`PATH` est généralement le choix par défaut. `@id` crée un attribut, tandis que `Name/text()` crée un sous-élément.

```sql
SELECT product.ProductId AS '@id',
       product.ProductName AS 'Name/text()',
       category.CategoryName AS 'Category/text()'
FROM dbo.ForXmlProduct AS product
INNER JOIN dbo.ForXmlCategory AS category
  ON category.CategoryId = product.CategoryId
WHERE product.ProductId <= 2
FOR XML PATH('Product'), ROOT('Products'), TYPE;
```

```text
<Products>
  <Product id="1">
    <Name>Bike Rack</Name><Category>Accessories</Category>
  </Product>
  <Product id="2">
    <Name>Bike Stand</Name><Category>Accessories</Category>
  </Product>
</Products>
```

## FOR XML EXPLICIT: Réserver aux Contrats Historiques

`EXPLICIT` utilise `Tag` et `Parent` pour décrire des structures atypiques ou historiques.

```sql
SELECT
  1 AS Tag, NULL AS Parent,
  category.CategoryId AS [Category!1!Id],
  category.CategoryName AS [Category!1!Name],
  NULL AS [Product!2!Id], NULL AS [Product!2!Name]
FROM dbo.ForXmlCategory AS category
UNION ALL
SELECT
  2, 1, category.CategoryId, NULL,
  product.ProductId, product.ProductName
FROM dbo.ForXmlCategory AS category
JOIN dbo.ForXmlProduct AS product
  ON product.CategoryId = category.CategoryId
FOR XML EXPLICIT, ROOT('Catalog'), TYPE;
```

```text
<Catalog>
  <Category Id="1" Name="Accessories">
    <Product Id="1" Name="Bike Rack"/>
  </Category>
</Catalog>
```

Privilégiez `PATH`, sauf pour maintenir un contrat `EXPLICIT` existant.

## ELEMENTS ABSENT: Supprimer les Colonnes Nulles

Avec `ELEMENTS ABSENT`, une colonne `NULL` ne produit aucun sous-élément.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE;
```

```text
<Product>
  <ProductName>Bike Rack</ProductName>
</Product>
```

## ELEMENTS XSINIL: Conserver la Valeur Nulle

Avec `XSINIL`, la valeur nulle reste visible sous forme d'élément avec `xsi:nil="true"`.

```sql
SELECT ProductName, MiddleName
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE;
```

```text
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <ProductName>Bike Rack</ProductName>
  <MiddleName xsi:nil="true"/>
</Product>
```

Utilisez `XSINIL` lorsque le consommateur doit distinguer donnée absente et valeur nulle explicite.

## BINARY BASE64: Encoder une Valeur Binaire

Utilisez `BINARY BASE64` uniquement lorsque le contrat attend réellement du contenu binaire dans le XML.

```sql
SELECT ProductId, Thumbnail
FROM dbo.ForXmlProduct
WHERE ProductId = 1
FOR XML RAW('Product'), BINARY BASE64, TYPE;
```

```text
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

Pour les gros fichiers, le stockage objet et une URL signée sont généralement plus adaptés.

La configuration complète, tous les modes, les assertions et les preuves capturées sont disponibles dans le [laboratoire FOR XML](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/generating-xml-with-for-xml).

## Articles Connexes

- [Interroger du XML avec XQuery](/fr/articles/querying-xml-with-xquery/)
- [Colonnes XML et Index XML](/fr/articles/xml-columns-and-primary-xml-indexes/)

## Conclusion et Références

Privilégiez `FOR XML PATH` avec `TYPE` pour générer des contrats XML lisibles et stables dans SQL Server, et sécurisez chaque structure par des assertions XPath exécutées dans Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
