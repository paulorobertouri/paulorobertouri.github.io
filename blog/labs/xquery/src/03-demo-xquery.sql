SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

PRINT '-- 1. Reading with query(), value(), exist(), and nodes() --';
SELECT
    probe.DocumentId,
    noteNode.value('id[1]', 'int') AS NoteId,
    noteNode.value('date[1]', 'date') AS EventDate,
    noteNode.value('from[1]/@mail', 'varchar(50)') AS SenderMail,
    noteNode.value('to[1]/@mail', 'varchar(50)') AS RecipientMail,
    noteNode.value('heading[1]', 'nvarchar(30)') AS Heading
FROM dbo.XQueryDocumentProbe AS probe
CROSS APPLY probe.Payload.nodes('/note') AS shredded(noteNode)
ORDER BY probe.DocumentId;

PRINT '-- 2. Modifying XML atomically with modify() --';
DECLARE @InventoryXml xml = N'<Wardrobe><Product Id="1">Nike</Product><Product Id="2">Puma</Product><Product Id="3">Freeway</Product></Wardrobe>';
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/text())[1] with ("Adidas")');
SET @InventoryXml.modify('replace value of (/Wardrobe/Product[1]/@Id)[1] with ("4")');
SET @InventoryXml.modify('insert <Product Id="5">Reebok</Product> as last into (/Wardrobe)[1]');
SET @InventoryXml.modify('delete (/Wardrobe/Product[2])[1]');
PRINT CAST(@InventoryXml AS nvarchar(max));

PRINT '-- 3. Querying XML with default and prefixed namespaces --';
DECLARE @NamespacedXml xml = N'<ArrayOfRegion xmlns="http://tempuri.org/" xmlns:ns2="http://tempuri2.org/"><Region Name="Parana" Code="PR"><ns2:Status>Active</ns2:Status></Region></ArrayOfRegion>';

;WITH XMLNAMESPACES (DEFAULT 'http://tempuri.org/', 'http://tempuri2.org/' AS ns2)
SELECT
    regionNode.value('@Name', 'varchar(25)') AS StateName,
    regionNode.value('@Code', 'char(2)') AS Abbreviation,
    regionNode.value('ns2:Status[1]', 'varchar(25)') AS StatusName
FROM @NamespacedXml.nodes('/ArrayOfRegion/Region') AS shredded(regionNode);
GO
