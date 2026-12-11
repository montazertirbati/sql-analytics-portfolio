-- Exercise 2: distribution of invoice counts by sales channel.
-- Invoice grain, not line or customer grain; NULL is retained as an unknown channel.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT DISTINCT SaleTypeRef FROM SLS.Invoice ORDER BY SaleTypeRef;
SELECT SaleTypeRef, COUNT_BIG(*) AS InvoiceCount
FROM SLS.Invoice GROUP BY SaleTypeRef ORDER BY SaleTypeRef;
SELECT SaleTypeRef, COUNT_BIG(*) AS InvoiceCount,
       CAST(100.0 * COUNT_BIG(*) / NULLIF((SELECT COUNT_BIG(*) FROM SLS.Invoice),0) AS decimal(9,4)) AS InvoicePercent
FROM SLS.Invoice
GROUP BY SaleTypeRef
ORDER BY InvoicePercent DESC, SaleTypeRef;
