-- 01 - create the database + staging table
-- Run this first. stg_InvoiceLines is the staging layer (all text columns, raw load from the files)

CREATE DATABASE OnlineRetailDW;
GO

USE OnlineRetailDW;
GO

CREATE TABLE dbo.stg_InvoiceLines (
    Invoice      nvarchar(20),
    StockCode    nvarchar(50),
    Description  nvarchar(500),
    Quantity     nvarchar(50),
    InvoiceDate  nvarchar(50),
    Price        nvarchar(50),
    CustomerID   nvarchar(50),
    Country      nvarchar(100)
);
GO
