# Business rules

Short notes on how the ETL works and why. Project: Online Retail II -> OnlineRetailDW (SSIS).

## Sources
- `online_retail_II` is split in two files: Excel (2009-2010) and CSV (2010-2011). Both are read by SSIS.
- Countries are in a separate source database `OnlineRetailSource` (43 countries). They are loaded DB to DB with an OLE DB Source, so the ETL has SQL + Excel + CSV sources.

## Derived fields
- `LineTotal = Quantity * Price`
- `DateKey` = int in YYYYMMDD format (example 20091201)
- `InvoiceType` = sale or cancellation (invoices that start with `C` are cancellations)
- `RejectReason` = built from the data quality rules, see `reject-reasons.md`

## Star schema
- Fact: `dbo.FactSales`
- Dimensions: `dbo.DimCustomers`, `dbo.DimProducts`, `dbo.DimCountries`, `dbo.DimDate`
- PK / FK exactly as in `SQL/02_create_dw_tables.sql` (FactSales has a FK to every dimension)
- `stg_InvoiceLines` is the staging table (raw text columns)

## Rejected rows
Bad rows are never deleted silently. They go to `dbo.RejectedRows` with a `RejectReason` and `RejectedAt`.

## Audit
Every package run writes to `dbo.ETL_Audit` (RunID, RunTime, Stage, RowsCount, Details).

## Repeatability
FactSales and RejectedRows are cleared before the reload (`SQL/05_reset_before_rerun.sql`), so running the package again never doubles the rows. Rerun gives the same 717,095 fact rows.
