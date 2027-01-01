SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @NoteXml xml =
(
    SELECT Payload.query('/note')
    FROM dbo.XQueryDocumentProbe
    WHERE DocumentId = 1
);

IF @NoteXml.value('(note/id)[1]', 'int') <> 1
   OR @NoteXml.value('(note/to)[1]/@mail', 'varchar(50)') <> 'maria@example.com'
   OR @NoteXml.exist('/note/date') <> 1
    THROW 50201, 'FAIL: XQuery read methods (query/value/exist) returned unexpected results.', 1;

DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');

IF @InventoryXml.exist('/Wardrobe/Product[@Id="4" and text()="Adidas"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[@Id="5" and text()="Reebok"]') <> 1
   OR @InventoryXml.exist('/Wardrobe/Product[text()="Puma"]') <> 0
    THROW 50202, 'FAIL: XQuery modify() insert, replace, or delete did not match expected state.', 1;

DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';
DECLARE @StatusName varchar(25);

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT @StatusName = regionNode.value('ns2:Status[1]', 'varchar(25)')
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);

IF @StatusName <> 'Active'
    THROW 50203, 'FAIL: WITH XMLNAMESPACES failed to resolve prefixed status element.', 1;

PRINT 'PASS: XQuery query(), value(), exist(), and nodes() verified.';
PRINT 'PASS: XQuery modify() replace, insert, and delete verified.';
PRINT 'PASS: WITH XMLNAMESPACES default and prefixed namespace resolution verified.';
GO
