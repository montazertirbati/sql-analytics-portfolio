-- Exercise 7: one row per sale date, seller, product and sales channel.
-- No customer/invoice grouping: those would split the requested reporting grain.
-- TotalAmount is gross line value (Quantity * Price), before discounts/tax/returns.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
-- ExtraData can be one-to-many. Reject ambiguous weight records before joining;
-- do not silently select MAX(weight) or duplicate invoice-line amounts.
IF EXISTS (
    SELECT EntityRef FROM FMK.ExtraData
    WHERE EntityTypeName=N'SG.Inventory.ItemManagement.Common.DsItem'
    GROUP BY EntityRef HAVING COUNT(*) > 1
) THROW 51001, 'Multiple item-weight records: resolve metadata before sales reporting.', 1;
SELECT CAST(inv.[Date] AS date) AS SaleDate,
       usr.UserID AS SellerID,usr.Name_En AS SellerName,
       it.Code AS ProductCode,it.Title AS ProductName,
       st.SaleTypeId AS SalesChannelID,st.Title AS SalesChannelName,
       u.Title AS UnitTitle,u.ConversionFactor,
       SUM(ii.Quantity) AS TotalQuantity,
       SUM(ii.Quantity*ii.Price) AS TotalAmount,
       CASE WHEN SUM(CASE WHEN ed.IntegerColumn3 IS NULL THEN 1 ELSE 0 END)>0 THEN NULL
            ELSE SUM(ii.Quantity*ed.IntegerColumn3) END AS TotalWeightKg,
       SUM(CASE WHEN ed.IntegerColumn3 IS NULL THEN 1 ELSE 0 END) AS MissingWeightLines
FROM SLS.Invoice AS inv
JOIN SLS.InvoiceItem AS ii ON ii.InvoiceRef=inv.InvoiceId
JOIN INV.Item AS it ON it.ItemID=ii.ItemRef
LEFT JOIN INV.Unit AS u ON u.UnitID=it.UnitRef
LEFT JOIN SLS.SaleType AS st ON st.SaleTypeId=inv.SaleTypeRef
LEFT JOIN FMK.[User] AS usr ON usr.UserID=inv.Creator
LEFT JOIN FMK.ExtraData AS ed ON ed.EntityRef=it.ItemID
    AND ed.EntityTypeName=N'SG.Inventory.ItemManagement.Common.DsItem'
GROUP BY CAST(inv.[Date] AS date),usr.UserID,usr.Name_En,it.Code,it.Title,
         st.SaleTypeId,st.Title,u.Title,u.ConversionFactor
ORDER BY SaleDate,SellerID,ProductCode,SalesChannelID;
