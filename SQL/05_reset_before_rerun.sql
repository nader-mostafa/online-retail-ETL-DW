-- 05 - reset before rerun
-- clear the fact and the rejects so the package can load from zero again
-- (DELETE not TRUNCATE, FactSales has foreign keys to the dims)
-- stg_InvoiceLines and the dims are not touched here

USE OnlineRetailDW;
GO

DELETE FROM dbo.FactSales;
DELETE FROM dbo.RejectedRows;
GO

-- should be 0 and 0
SELECT (SELECT COUNT(*) FROM dbo.FactSales)    AS FactRows,
       (SELECT COUNT(*) FROM dbo.RejectedRows) AS RejectedRows;
GO
