-- 02 - create the DW tables
-- 4 dimensions + FactSales (star schema), RejectedRows for bad rows, ETL_Audit for the package log
-- run after 01

USE OnlineRetailDW;
GO

CREATE TABLE dbo.DimCustomers (
    CustomerKey  int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimCustomers PRIMARY KEY,
    CustomerID   nvarchar(50)  NOT NULL,
    Country      nvarchar(100) NULL
);
GO

CREATE TABLE dbo.DimProducts (
    ProductKey   int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimProducts PRIMARY KEY,
    StockCode    nvarchar(50)  NOT NULL,
    Description  nvarchar(500) NULL
);
GO

CREATE TABLE dbo.DimCountries (
    CountryKey   int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimCountries PRIMARY KEY,
    Country      nvarchar(100) NOT NULL
);
GO

CREATE TABLE dbo.DimDate (
    DateKey   int  NOT NULL CONSTRAINT PK_DimDate PRIMARY KEY,
    [Date]    date NOT NULL,
    [Year]    int  NOT NULL,
    [Month]   int  NOT NULL,
    [Quarter] int  NOT NULL
);
GO

CREATE TABLE dbo.FactSales (
    SalesKey    int IDENTITY(1,1) NOT NULL CONSTRAINT PK_FactSales PRIMARY KEY,
    Invoice     nvarchar(20)  NOT NULL,
    DateKey     int NOT NULL,
    CustomerKey int NOT NULL,
    ProductKey  int NOT NULL,
    CountryKey  int NOT NULL,
    Quantity    int NOT NULL,
    Price       decimal(10,2) NOT NULL,
    LineTotal   decimal(12,2) NOT NULL,
    InvoiceType nvarchar(20)  NOT NULL,
    CONSTRAINT FK_FactSales_DimDate      FOREIGN KEY (DateKey)     REFERENCES dbo.DimDate (DateKey),
    CONSTRAINT FK_FactSales_DimCustomers FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomers (CustomerKey),
    CONSTRAINT FK_FactSales_DimProducts  FOREIGN KEY (ProductKey)  REFERENCES dbo.DimProducts (ProductKey),
    CONSTRAINT FK_FactSales_DimCountries FOREIGN KEY (CountryKey)  REFERENCES dbo.DimCountries (CountryKey)
);
GO


CREATE TABLE dbo.RejectedRows (
    Invoice      nvarchar(20)  NULL,
    StockCode    nvarchar(50)  NULL,
    Description  nvarchar(500) NULL,
    Quantity     nvarchar(50)  NULL,
    InvoiceDate  nvarchar(50)  NULL,
    Price        nvarchar(50)  NULL,
    CustomerID   nvarchar(50)  NULL,
    Country      nvarchar(100) NULL,
    RejectReason nvarchar(200) NOT NULL,
    RejectedAt   datetime NOT NULL CONSTRAINT DF_RejectedRows_RejectedAt DEFAULT (GETDATE())
);
GO

CREATE TABLE dbo.ETL_Audit (
    RunID     int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ETL_Audit PRIMARY KEY,
    RunTime   datetime NOT NULL CONSTRAINT DF_ETL_Audit_RunTime DEFAULT (GETDATE()),
    Stage     nvarchar(100) NOT NULL,
    RowsCount int NULL,
    Details   nvarchar(500) NULL
);
GO
