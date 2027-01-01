SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.XQueryDocumentProbe', N'U') IS NOT NULL
    DROP TABLE dbo.XQueryDocumentProbe;
GO

CREATE TABLE dbo.XQueryDocumentProbe
(
    DocumentId int NOT NULL CONSTRAINT PK_XQueryDocumentProbe PRIMARY KEY,
    Payload xml NOT NULL,
    CategoryName nvarchar(50) NOT NULL
);
GO

INSERT INTO dbo.XQueryDocumentProbe (DocumentId, Payload, CategoryName)
VALUES
    (
        1,
        N'<note><id>1</id><to mail="maria@example.com">maria</to><from mail="ana@example.com">ana</from><heading>Reminder</heading><body>Birthday</body><date>2026-01-15</date></note>',
        N'Personal'
    ),
    (
        2,
        N'<note><id>2</id><to mail="ana@example.com">ana</to><from mail="maria@example.com">maria</from><heading>Reply</heading><body>Thanks</body><date>2026-01-16</date></note>',
        N'Work'
    );
GO

PRINT 'Setup complete: dbo.XQueryDocumentProbe created with 2 XML notes.';
GO
