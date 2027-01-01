SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.XmlDocumentProbe', N'U') IS NOT NULL
    DROP TABLE dbo.XmlDocumentProbe;
GO

CREATE TABLE dbo.XmlDocumentProbe
(
    DocumentId int NOT NULL CONSTRAINT PK_XmlDocumentProbe PRIMARY KEY,
    Payload xml NOT NULL,
    SearchKey nvarchar(100) NOT NULL
);
GO

INSERT INTO dbo.XmlDocumentProbe (DocumentId, Payload, SearchKey)
VALUES
    (1, N'<Document><OrderId>1001</OrderId><Status>Paid</Status><Total>49.90</Total></Document>', N'1001'),
    (2, N'<Document><OrderId>1002</OrderId><Status>Pending</Status><Total>89.90</Total></Document>', N'1002'),
    (3, N'<Document><OrderId>1003</OrderId><Status>Paid</Status><Total>125.00</Total></Document>', N'1003');
GO

CREATE PRIMARY XML INDEX IX_XmlDocumentProbe_Payload
ON dbo.XmlDocumentProbe(Payload);

CREATE XML INDEX IX_XmlDocumentProbe_Payload_Property
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PROPERTY;

CREATE XML INDEX IX_XmlDocumentProbe_Payload_Path
ON dbo.XmlDocumentProbe(Payload)
USING XML INDEX IX_XmlDocumentProbe_Payload
FOR PATH;
GO

PRINT 'Setup complete: dbo.XmlDocumentProbe (3 rows) with primary, PROPERTY, and PATH XML indexes.';
GO
