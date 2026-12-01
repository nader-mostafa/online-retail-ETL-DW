-- 04 - dimension validation
-- quick checks on the dimensions after loading them (counts, distinct, missing values, samples)

USE OnlineRetailDW;
GO

-- Countries
SELECT COUNT(*) AS CountriesCount
FROM dbo.DimCountries;

-- Customers
SELECT COUNT(*) AS CustomersCount
FROM dbo.DimCustomers;

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT CustomerID) AS DistinctCustomers
FROM dbo.DimCustomers;

SELECT TOP (10) CustomerKey, CustomerID, Country
FROM dbo.DimCustomers;

-- Products
-- 1. Products loaded
SELECT COUNT(*) AS TotalProducts
FROM dbo.DimProducts;

-- 2. Rejected products
SELECT COUNT(*) AS RejectedProducts
FROM dbo.RejectedRows
WHERE RejectReason LIKE 'PRODUCT:%';

-- 3. Total vs unique products
SELECT
    COUNT(*) AS TotalProducts,
    COUNT(DISTINCT StockCode) AS UniqueProducts
FROM dbo.DimProducts;

-- 4. Duplicate StockCodes (should return 0 rows)
SELECT StockCode, COUNT(*) AS DuplicateCount
FROM dbo.DimProducts
GROUP BY StockCode
HAVING COUNT(*) > 1;

-- 5. Products with missing descriptions
SELECT COUNT(*) AS MissingDescriptions
FROM dbo.DimProducts
WHERE Description IS NULL
   OR LTRIM(RTRIM(Description)) = '';

-- التأكد من الأكواد الفارغة
SELECT COUNT(*) AS EmptyStockCodes
FROM dbo.DimProducts
WHERE StockCode IS NULL OR LTRIM(RTRIM(StockCode)) = '';

-- sample of loaded products
SELECT TOP (10) ProductKey, StockCode, Description
FROM dbo.DimProducts
ORDER BY ProductKey;

-- Date
SELECT COUNT(*) AS TotalRows,
       COUNT(DISTINCT DateKey) AS DistinctKeys,
       MIN([Date]) AS FirstDate,
       MAX([Date]) AS LastDate
FROM dbo.DimDate;

SELECT TOP 5 * FROM dbo.DimDate ORDER BY DateKey;
GO
