

USE OnlineRetailDW;

-- 1) How much data is in the warehouse? 


SELECT 'DimCountries' AS TableName, COUNT(*) AS Rows FROM dbo.DimCountries
UNION ALL SELECT 'DimCustomers', COUNT(*) FROM dbo.DimCustomers
UNION ALL SELECT 'DimProducts',  COUNT(*) FROM dbo.DimProducts
UNION ALL SELECT 'DimDate',      COUNT(*) FROM dbo.DimDate
UNION ALL SELECT 'FactSales',    COUNT(*) FROM dbo.FactSales
UNION ALL SELECT 'RejectedRows', COUNT(*) FROM dbo.RejectedRows;



-- 2) Did any row get lost? Staging must equal Fact + Rejected


SELECT
    (SELECT COUNT(*) FROM dbo.stg_InvoiceLines) AS StagingRows,
    (SELECT COUNT(*) FROM dbo.FactSales) AS FactRows,
    (SELECT COUNT(*) FROM dbo.RejectedRows) AS RejectedRows,
    (SELECT COUNT(*) FROM dbo.FactSales) + (SELECT COUNT(*) FROM dbo.RejectedRows) AS Total;



-- 3) Is the star schema consistent? Every fact key must exist in its dimension


SELECT
    (SELECT COUNT(*) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCustomers d WHERE d.CustomerKey = f.CustomerKey)) AS OrphanCustomers,
    (SELECT COUNT(*) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimProducts  d WHERE d.ProductKey  = f.ProductKey))  AS OrphanProducts,
    (SELECT COUNT(*) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimDate      d WHERE d.DateKey     = f.DateKey))     AS OrphanDates,
    (SELECT COUNT(*) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCountries d WHERE d.CountryKey  = f.CountryKey))  AS OrphanCountries;

--  5) Why were rows rejected?


SELECT
    RejectReason,
    COUNT(*) AS Rows,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.RejectedRows) AS DECIMAL(5,2)) AS PercentOfRejects
FROM dbo.RejectedRows
GROUP BY RejectReason
ORDER BY Rows DESC;

-- 7) Any duplicate business keys in the dimensions? 


SELECT
    (SELECT COUNT(*) FROM (SELECT CustomerID FROM dbo.DimCustomers GROUP BY CustomerID HAVING COUNT(*) > 1) c) AS DuplicateCustomers,
    (SELECT COUNT(*) FROM (SELECT StockCode  FROM dbo.DimProducts  GROUP BY StockCode  HAVING COUNT(*) > 1) p) AS DuplicateProducts,
    (SELECT COUNT(*) FROM (SELECT Country    FROM dbo.DimCountries GROUP BY Country    HAVING COUNT(*) > 1) k) AS DuplicateCountries;

    
    SELECT CustomerID, COUNT(*) AS Cnt, MIN(Country) AS Country1, MAX(Country) AS Country2
        FROM dbo.DimCustomers
        GROUP BY CustomerID
        HAVING COUNT(*) > 1
        ORDER BY CustomerID;

-- 8) Is every run logged?



SELECT RunTime, Stage, RowsCount, Details
FROM dbo.ETL_Audit
ORDER BY RunTime DESC;
GO
