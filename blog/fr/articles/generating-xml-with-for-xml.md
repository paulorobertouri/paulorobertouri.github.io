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
  Rows[(ForXmlCategory + ForXmlProduct)] --> Raw[RAW: un élément par ligne]
  Rows --> Auto[AUTO: hiérarchie déduite par JOIN]
  Rows --> Path[PATH: chemins XPath explicites]
  Rows --> Explicit[EXPLICIT: table Tag/Parent]
  Raw --> Xml[XML typé via TYPE]
  Auto --> Xml
  Path --> Xml
  Explicit --> Xml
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



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-modes.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/src/03-demo-modes.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. FOR XML RAW --';
DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName, CategoryId
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@RawXml AS nvarchar(max));

PRINT '-- 2. FOR XML AUTO --';
DECLARE @AutoXml xml =
(
    SELECT
        category.CategoryName AS name,
        product.ProductName AS Product
    FROM dbo.ForXmlCategory AS category
    INNER JOIN dbo.ForXmlProduct AS product
        ON product.CategoryId = category.CategoryId
    ORDER BY category.CategoryId, product.ProductId
    FOR XML AUTO, ROOT('Catalog'), TYPE
);
PRINT CAST(@AutoXml AS nvarchar(max));

PRINT '-- 3. FOR XML PATH --';
DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);
PRINT CAST(@PathXml AS nvarchar(max));

PRINT '-- 4. FOR XML EXPLICIT --';
DECLARE @ExplicitXml xml =
(
    SELECT
        Tag,
        Parent,
        [Category!1!Id],
        [Category!1!Name],
        [Product!2!Id],
        [Product!2!Name]
    FROM
    (
        SELECT
            1 AS Tag,
            NULL AS Parent,
            category.CategoryId AS [Category!1!Id],
            category.CategoryName AS [Category!1!Name],
            NULL AS [Product!2!Id],
            NULL AS [Product!2!Name]
        FROM dbo.ForXmlCategory AS category
        UNION ALL
        SELECT
            2,
            1,
            category.CategoryId,
            NULL,
            product.ProductId,
            product.ProductName
        FROM dbo.ForXmlCategory AS category
        INNER JOIN dbo.ForXmlProduct AS product
            ON product.CategoryId = category.CategoryId
    ) AS explicitRows
    ORDER BY [Category!1!Id], [Product!2!Id]
    FOR XML EXPLICIT, ROOT('Catalog'), TYPE
);
PRINT CAST(@ExplicitXml AS nvarchar(max));

PRINT '-- 5. ELEMENTS XSINIL and BINARY BASE64 --';
DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);
PRINT CAST(@XsiNilXml AS nvarchar(max));

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);
PRINT CAST(@Base64Xml AS nvarchar(max));
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @RawXml xml =
(
    SELECT ProductId AS id, ProductName
    FROM dbo.ForXmlProduct
    ORDER BY ProductId
    FOR XML RAW('Product'), ROOT('Products'), TYPE
);

DECLARE @PathXml xml =
(
    SELECT
        product.ProductId AS '@id',
        product.ProductName AS 'Name/text()',
        category.CategoryName AS 'Category/text()'
    FROM dbo.ForXmlProduct AS product
    INNER JOIN dbo.ForXmlCategory AS category
        ON category.CategoryId = product.CategoryId
    ORDER BY product.ProductId
    FOR XML PATH('Product'), ROOT('Products'), TYPE
);

DECLARE @AbsentXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS ABSENT, TYPE
);

DECLARE @XsiNilXml xml =
(
    SELECT ProductName, MiddleName
    FROM dbo.ForXmlProduct
    WHERE ProductId = 1
    FOR XML RAW('Product'), ELEMENTS XSINIL, TYPE
);

DECLARE @Base64Xml xml =
(
    SELECT ProductId, Thumbnail
    FROM dbo.ForXmlProduct
    WHERE Thumbnail IS NOT NULL
    ORDER BY ProductId
    FOR XML RAW('Product'), BINARY BASE64, TYPE
);

IF @RawXml.exist('/Products/Product[@id="1" and @ProductName="Bike Rack"]') <> 1
    THROW 50101, 'FAIL: FOR XML RAW did not produce expected Product attribute shape.', 1;

IF @PathXml.exist('/Products/Product[@id="1"]/Name[.="Bike Rack"]') <> 1
   OR @PathXml.exist('/Products/Product[@id="1"]/Category[.="Accessories"]') <> 1
    THROW 50102, 'FAIL: FOR XML PATH did not produce expected nested element shape.', 1;

IF CONVERT(nvarchar(max), @AbsentXml) LIKE '%MiddleName%'
    THROW 50103, 'FAIL: ELEMENTS ABSENT unexpectedly emitted NULL MiddleName element.', 1;

IF CONVERT(nvarchar(max), @XsiNilXml) NOT LIKE '%xsi:nil="true"%'
    THROW 50104, 'FAIL: ELEMENTS XSINIL did not emit xsi:nil="true" for NULL MiddleName.', 1;

IF @Base64Xml.value('count(/Product)', 'int') <> 2
   OR CONVERT(nvarchar(max), @Base64Xml) NOT LIKE '%R0lGODlh%'
    THROW 50105, 'FAIL: BINARY BASE64 did not encode expected GIF header bytes (R0lGODlh).', 1;

PRINT 'PASS: FOR XML RAW shape verified.';
PRINT 'PASS: FOR XML PATH nested elements verified.';
PRINT 'PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".';
PRINT 'PASS: BINARY BASE64 encodes varbinary payloads deterministically.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.ForXmlCategory (2 rows) and dbo.ForXmlProduct (3 rows) created.

=== src/03-demo-modes.sql ===
Changed database context to 'SqlFromHellLab'.
-- 1. FOR XML RAW --
<Products><Product id="1" ProductName="Bike Rack" CategoryId="1"/><Product id="2" ProductName="Bike Stand" CategoryId="1"/><Product id="3" ProductName="Road Helmet" CategoryId="2"/></Products>
-- 2. FOR XML AUTO --
<Catalog><category name="Accessories"><product Product="Bike Rack"/><product Product="Bike Stand"/></category><category name="Clothing"><product Product="Road Helmet"/></category></Catalog>
-- 3. FOR XML PATH --
<Products><Product id="1"><Name>Bike Rack</Name><Category>Accessories</Category></Product><Product id="2"><Name>Bike Stand</Name><Category>Accessories</Category></Product><Product id="3"><Name>Road Helmet</Name><Category>Clothing</Category></Product></Products>
-- 4. FOR XML EXPLICIT --
<Catalog><Category Id="1" Name="Accessories"><Product Id="1" Name="Bike Rack"/><Product Id="2" Name="Bike Stand"/></Category><Category Id="2" Name="Clothing"><Product Id="3" Name="Road Helmet"/></Category></Catalog>
-- 5. ELEMENTS XSINIL and BINARY BASE64 --
<Product xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><ProductName>Bike Rack</ProductName><MiddleName xsi:nil="true"/></Product>
<Product ProductId="1" Thumbnail="R0lGODlh"/>
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/generating-xml-with-for-xml/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: FOR XML RAW shape verified.
PASS: FOR XML PATH nested elements verified.
PASS: ELEMENTS ABSENT omits NULL nodes; ELEMENTS XSINIL emits xsi:nil="true".
PASS: BINARY BASE64 encodes varbinary payloads deterministically.
```
## Conclusion et Références

Privilégiez `FOR XML PATH` avec `TYPE` pour générer des contrats XML lisibles et stables dans SQL Server, et sécurisez chaque structure par des assertions XPath exécutées dans Docker.

- [Microsoft Learn: FOR XML (SQL Server)](https://learn.microsoft.com/en-us/sql/relational-databases/xml/generating-xml-with-for-xml-sql-server)
- [Microsoft Learn: Use PATH mode with FOR XML](https://learn.microsoft.com/en-us/sql/relational-databases/xml/use-path-mode-with-generating-xml-with-for-xml)
- [Microsoft Learn: TYPE directive in FOR XML queries](https://learn.microsoft.com/en-us/sql/relational-databases/xml/type-directive-in-generating-xml-with-for-xml-queries)
