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
