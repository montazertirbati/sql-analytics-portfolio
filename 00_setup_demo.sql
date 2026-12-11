-- Synthetic, independently authored fixture for reviewing seven coursework exercises.
-- Creates a NEW database only. Never restores or resets a source database.
USE master;
GO
IF DB_ID(N'SQLPortfolioDemo') IS NOT NULL
    THROW 51000, 'SQLPortfolioDemo already exists. Reuse it for queries; setup will not overwrite it.', 1;
GO
CREATE DATABASE SQLPortfolioDemo;
GO
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
CREATE SCHEMA SLS;
GO
CREATE SCHEMA INV;
GO
CREATE SCHEMA FMK;
GO
CREATE TABLE dbo.Patients (
    patient_id int PRIMARY KEY, first_name nvarchar(40), last_name nvarchar(40),
    gender char(1), birth_date date, height decimal(6,2), weight decimal(6,2), allergies nvarchar(80) NULL
);
INSERT dbo.Patients VALUES
(1,N'Charles',N'Cole','M','20100401',170,110,NULL),
(45,N'Clara',N'Reed','F','20000510',165,65,N'NKA'),
(534,N'Alice',N'Lane','F','20100603',190,115,N'Pollen'),
(879,N'Ben',N'Stone','M','19800902',150,80,NULL),
(1000,N'Chris',N'Vale','M','20110704',175,120,N'NKA'),
(1001,N'Dana',N'Park','F','20100308',155,60,NULL);
CREATE TABLE dbo.Customers (CustomerID char(4) PRIMARY KEY, ContactName nvarchar(60));
CREATE TABLE dbo.Suppliers (SupplierID int PRIMARY KEY, CompanyName nvarchar(60));
CREATE TABLE dbo.Categories (CategoryID int PRIMARY KEY, CategoryName nvarchar(60));
CREATE TABLE dbo.Products (
    ProductID int PRIMARY KEY, ProductName nvarchar(60),
    CategoryID int NULL REFERENCES dbo.Categories(CategoryID),
    SupplierID int REFERENCES dbo.Suppliers(SupplierID)
);
CREATE TABLE dbo.Orders (
    OrderID int PRIMARY KEY, CustomerID char(4) REFERENCES dbo.Customers(CustomerID)
);
CREATE TABLE dbo.OrderDetails (
    OrderID int REFERENCES dbo.Orders(OrderID), ProductID int REFERENCES dbo.Products(ProductID),
    Quantity int, PRIMARY KEY(OrderID,ProductID)
);
INSERT dbo.Customers VALUES ('C001',N'Alex Demo'),('C002',N'Blair Demo'),('C003',N'Casey Demo');
INSERT dbo.Suppliers VALUES (1,N'Synthetic Supplier A'),(2,N'Synthetic Supplier B');
INSERT dbo.Categories VALUES (1,N'Confectionery'),(2,N'Beverages');
INSERT dbo.Products VALUES (101,N'Halva Classic',1,1),(102,N'Halva Cocoa',1,1),(103,N'Tea',2,2),(104,N'Uncategorized sample',NULL,2);
INSERT dbo.Orders VALUES (1,'C001'),(2,'C001'),(3,'C002');
INSERT dbo.OrderDetails VALUES (1,101,2),(1,103,1),(2,102,3),(3,103,4);
CREATE TABLE dbo.ProductVariants (
    ID int PRIMARY KEY, ProductCode nvarchar(20), ProductVariantCode nvarchar(30) UNIQUE,
    IsActive bit, BusinessType nvarchar(20) CHECK (BusinessType IN ('MarketPlace','Retail'))
);
INSERT dbo.ProductVariants VALUES
(1,N'P001',N'P001-A',1,N'MarketPlace'),(2,N'P001',N'P001-B',1,N'MarketPlace'),
(3,N'P002',N'P002-A',1,N'MarketPlace'),(4,N'P002',N'P002-B',1,N'Retail'),
(5,N'P003',N'P003-A',1,N'Retail'),(6,N'P004',N'P004-A',0,N'MarketPlace'),
(7,N'P004',N'P004-B',1,N'Retail'),(8,N'P005',N'P005-A',0,N'MarketPlace');
CREATE TABLE INV.Unit (UnitID int PRIMARY KEY, Title nvarchar(30), ConversionFactor decimal(12,4));
CREATE TABLE INV.Item (
    ItemID int PRIMARY KEY, Code nvarchar(20), Title nvarchar(80),
    IsActive bit, UnitRef int REFERENCES INV.Unit(UnitID)
);
CREATE TABLE SLS.SaleType (SaleTypeId int PRIMARY KEY, Title nvarchar(40));
CREATE TABLE FMK.[User] (UserID int PRIMARY KEY, Name_En nvarchar(60));
CREATE TABLE SLS.Invoice (
    InvoiceId int PRIMARY KEY, CustomerRef int, CustomerRealName nvarchar(60),
    [Date] datetime2, Number int UNIQUE, SaleTypeRef int NULL REFERENCES SLS.SaleType(SaleTypeId),
    Creator int REFERENCES FMK.[User](UserID)
);
CREATE TABLE SLS.InvoiceItem (
    InvoiceItemID int PRIMARY KEY, InvoiceRef int REFERENCES SLS.Invoice(InvoiceId),
    ItemRef int NULL REFERENCES INV.Item(ItemID), Quantity decimal(12,3), Price decimal(12,2)
);
CREATE TABLE FMK.ExtraData (
    ExtraDataID int PRIMARY KEY, EntityRef int, EntityTypeName nvarchar(150), IntegerColumn3 decimal(12,3) NULL
);
INSERT INV.Unit VALUES (1,N'Unit',1);
INSERT INV.Item VALUES (10,N'I010',N'حلوا ساده',1,1),(20,N'I020',N'Tea',1,1),
(30,N'I030',N'Unsold product',0,1),(40,N'I040',N'Unknown-weight sample',1,1);
INSERT SLS.SaleType VALUES (1,N'Retail'),(2,N'MarketPlace');
INSERT FMK.[User] VALUES (1,N'Seller A'),(2,N'Seller B');
-- Customers 1 and 4 deliberately share a display name: group by ID, not name alone.
INSERT SLS.Invoice VALUES
(100,1,N'Demo Customer A','20261201 09:00',1000,1,1),
(101,1,N'Demo Customer A','20261201 11:00',1001,1,1),
(102,2,N'Demo Customer B','20261201 10:00',1002,2,2),
(103,2,N'Demo Customer B','20261202 10:00',1003,2,2),
(104,3,N'Demo Customer C','20261202 11:00',1004,1,1),
(105,4,N'Demo Customer A','20261202 12:00',1005,NULL,1);
INSERT SLS.InvoiceItem VALUES
(1001,100,10,2,10),(1002,100,20,1,5),(1003,101,10,3,12),
(1004,102,10,1,11),(1005,103,20,4,6),(1006,104,40,2,8),(1007,105,20,1,5);
INSERT FMK.ExtraData VALUES
(1,10,N'SG.Inventory.ItemManagement.Common.DsItem',0.500),
(2,20,N'SG.Inventory.ItemManagement.Common.DsItem',0.200),
(3,30,N'SG.Inventory.ItemManagement.Common.DsItem',1.000),
(4,10,N'OtherEntityType',999);
-- Quantity is expressed in base units; demo unit weights are kilograms/base unit.
PRINT 'SQLPortfolioDemo created with synthetic data.';
