-- 03 - checks before ETL
-- row count of every table + total LineTotal, to see the state before running the package

USE OnlineRetailDW;
GO

SELECT 'stg_InvoiceLines' AS TableName, COUNT(*) AS Rows FROM dbo.stg_InvoiceLines
UNION ALL SELECT 'DimCustomers', COUNT(*) FROM dbo.DimCustomers
UNION ALL SELECT 'DimProducts',  COUNT(*) FROM dbo.DimProducts
UNION ALL SELECT 'DimCountries', COUNT(*) FROM dbo.DimCountries
UNION ALL SELECT 'DimDate',      COUNT(*) FROM dbo.DimDate
UNION ALL SELECT 'FactSales',    COUNT(*) FROM dbo.FactSales
UNION ALL SELECT 'RejectedRows', COUNT(*) FROM dbo.RejectedRows;

SELECT SUM(LineTotal) AS TotalLineTotal FROM dbo.FactSales;
