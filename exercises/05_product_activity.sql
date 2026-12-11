-- Exercise 5: Unicode prefix filtering and JOIN/IN/anti-join alternatives.
-- Query 2 returns invoice identifiers (not invoice business numbers).
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT ItemID,Code,Title,IsActive FROM INV.Item WHERE Title LIKE N'حلوا%' ORDER BY ItemID;
SELECT ii.InvoiceItemID,ii.InvoiceRef,i.Code,i.Title
FROM SLS.InvoiceItem AS ii JOIN INV.Item AS i ON i.ItemID=ii.ItemRef
WHERE i.Title LIKE N'حلوا%' ORDER BY ii.InvoiceItemID;
SELECT ii.InvoiceItemID,ii.InvoiceRef FROM SLS.InvoiceItem AS ii
WHERE ii.ItemRef IN (SELECT i.ItemID FROM INV.Item AS i WHERE i.Title LIKE N'حلوا%')
ORDER BY ii.InvoiceItemID;
SELECT i.ItemID,i.Title FROM INV.Item AS i
LEFT JOIN SLS.InvoiceItem AS ii ON ii.ItemRef=i.ItemID
WHERE ii.InvoiceItemID IS NULL ORDER BY i.ItemID;
-- NOT EXISTS also remains correct when InvoiceItem.ItemRef contains NULL.
SELECT i.ItemID,i.Title FROM INV.Item AS i
WHERE NOT EXISTS (SELECT 1 FROM SLS.InvoiceItem AS ii WHERE ii.ItemRef=i.ItemID)
ORDER BY i.ItemID;
