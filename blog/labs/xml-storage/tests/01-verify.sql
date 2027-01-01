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
