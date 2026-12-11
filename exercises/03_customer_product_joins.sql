-- Exercise 3: inner/left joins and missing-relationship detection.
-- Northwind-style synthetic tables; see README for original database mapping.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT c.CustomerID, c.ContactName, o.OrderID
FROM dbo.Customers AS c INNER JOIN dbo.Orders AS o ON o.CustomerID=c.CustomerID
ORDER BY c.CustomerID,o.OrderID;
SELECT c.CustomerID, c.ContactName, o.OrderID
FROM dbo.Customers AS c LEFT JOIN dbo.Orders AS o ON o.CustomerID=c.CustomerID
ORDER BY c.CustomerID,o.OrderID;
SELECT c.CustomerID, c.ContactName
FROM dbo.Customers AS c LEFT JOIN dbo.Orders AS o ON o.CustomerID=c.CustomerID
WHERE o.OrderID IS NULL ORDER BY c.CustomerID;
SELECT p.ProductID,p.ProductName,c.CategoryName
FROM dbo.Products AS p LEFT JOIN dbo.Categories AS c ON c.CategoryID=p.CategoryID
ORDER BY p.ProductID;
SELECT p.ProductID,p.ProductName,c.CategoryName,s.CompanyName AS SupplierName
FROM dbo.Products AS p
LEFT JOIN dbo.Categories AS c ON c.CategoryID=p.CategoryID
LEFT JOIN dbo.Suppliers AS s ON s.SupplierID=p.SupplierID
ORDER BY p.ProductID;
SELECT p.ProductID,p.ProductName FROM dbo.Products AS p
LEFT JOIN dbo.Categories AS c ON c.CategoryID=p.CategoryID
WHERE c.CategoryID IS NULL ORDER BY p.ProductID;
SELECT od.OrderID,od.ProductID,p.ProductName
FROM dbo.OrderDetails AS od JOIN dbo.Products AS p ON p.ProductID=od.ProductID
ORDER BY od.OrderID,od.ProductID;
