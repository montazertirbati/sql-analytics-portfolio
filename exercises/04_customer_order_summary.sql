-- Exercise 4: customer-level and global invoice/date summaries.
-- Use a stable customer identifier: different customers can share a name.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT CustomerRef,CustomerRealName,COUNT(DISTINCT InvoiceId) AS InvoiceCount,
       (SELECT COUNT(DISTINCT InvoiceId) FROM SLS.Invoice) AS AllInvoiceCount
FROM SLS.Invoice GROUP BY CustomerRef,CustomerRealName ORDER BY CustomerRef;
SELECT CustomerRef,CustomerRealName,COUNT(DISTINCT InvoiceId) AS InvoiceCount,
       MIN(CAST([Date] AS date)) AS FirstOrderDate,MAX(CAST([Date] AS date)) AS LastOrderDate
FROM SLS.Invoice GROUP BY CustomerRef,CustomerRealName ORDER BY CustomerRef;
-- The prompt's last task describes a global summary; that is one row.
-- Its stated 824-row expectation conflicts with that grain.
SELECT COUNT(DISTINCT InvoiceId) AS AllInvoiceCount,
       MIN(CAST([Date] AS date)) AS FirstOrderDate,MAX(CAST([Date] AS date)) AS LastOrderDate
FROM SLS.Invoice;
