-- Exercise 6: at least one ACTIVE Marketplace variant, including mixed-channel products.
-- The original HAVING condition required ALL active variants to be Marketplace.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT ProductCode
FROM dbo.ProductVariants
GROUP BY ProductCode
HAVING SUM(CASE WHEN IsActive=1 AND BusinessType=N'MarketPlace' THEN 1 ELSE 0 END) >= 1
ORDER BY ProductCode;
