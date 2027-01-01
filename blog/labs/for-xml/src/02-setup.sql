SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

IF OBJECT_ID(N'dbo.ForXmlProduct', N'U') IS NOT NULL
    DROP TABLE dbo.ForXmlProduct;
IF OBJECT_ID(N'dbo.ForXmlCategory', N'U') IS NOT NULL
    DROP TABLE dbo.ForXmlCategory;
GO

CREATE TABLE dbo.ForXmlCategory
(
    CategoryId int NOT NULL CONSTRAINT PK_ForXmlCategory PRIMARY KEY,
    CategoryName nvarchar(50) NOT NULL
);

CREATE TABLE dbo.ForXmlProduct
(
    ProductId int NOT NULL CONSTRAINT PK_ForXmlProduct PRIMARY KEY,
    CategoryId int NOT NULL,
    ProductName nvarchar(50) NOT NULL,
    MiddleName nvarchar(20) NULL,
    Thumbnail varbinary(max) NULL,
    CONSTRAINT FK_ForXmlProduct_Category FOREIGN KEY (CategoryId)
        REFERENCES dbo.ForXmlCategory(CategoryId)
);
GO

INSERT INTO dbo.ForXmlCategory (CategoryId, CategoryName)
VALUES
    (1, N'Accessories'),
    (2, N'Clothing');

INSERT INTO dbo.ForXmlProduct (ProductId, CategoryId, ProductName, MiddleName, Thumbnail)
VALUES
    (1, 1, N'Bike Rack', NULL, CONVERT(varbinary(max), 0x474946383961)),
    (2, 1, N'Bike Stand', N'Modern', CONVERT(varbinary(max), 0x89504E47)),
    (3, 2, N'Road Helmet', NULL, NULL);
GO

PRINT 'Setup complete: dbo.ForXmlCategory (2 rows) and dbo.ForXmlProduct (3 rows) created.';
GO
