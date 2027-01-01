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
