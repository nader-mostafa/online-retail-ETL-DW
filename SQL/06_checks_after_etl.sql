-- 06 - checks after ETL
-- run after the package finishes: fact + rejected total, reject reasons, date range, sum, sample

USE OnlineRetailDW;
GO

-- fact + rejected = total rows loaded
SELECT (SELECT COUNT(*) FROM dbo.FactSales)    AS FactRows,
       (SELECT COUNT(*) FROM dbo.RejectedRows) AS RejectedRows,
       (SELECT COUNT(*) FROM dbo.FactSales) + (SELECT COUNT(*) FROM dbo.RejectedRows) AS Total;

-- why rows were rejected
SELECT RejectReason, COUNT(*) AS Cnt
FROM dbo.RejectedRows
GROUP BY RejectReason
ORDER BY Cnt DESC;

-- date range + total
SELECT MIN(DateKey) AS FirstDateKey, MAX(DateKey) AS LastDateKey, SUM(LineTotal) AS SumLineTotal
FROM dbo.FactSales;

-- sample
SELECT TOP 10 * FROM dbo.FactSales ORDER BY SalesKey;
GO
