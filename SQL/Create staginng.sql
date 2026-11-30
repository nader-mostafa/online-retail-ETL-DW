CREATE DATABASE OnlineRetailDW;

USE OnlineRetailDW;
CREATE TABLE stg_InvoiceLines (
    Invoice      nvarchar(20),
    StockCode    nvarchar(50),
    Description  nvarchar(500),
    Quantity     nvarchar(50),
    InvoiceDate  nvarchar(50),
    Price        nvarchar(50),
    CustomerID   nvarchar(50),
    Country      nvarchar(100)
);