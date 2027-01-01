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
