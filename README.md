# Online Retail Data Warehouse ETL (SSIS + SQL Server)

End-to-end ETL of the UCI Online Retail II dataset into a star-schema SQL Server warehouse, built with SSIS and ready for Power BI analysis. Data Management final team project (Idea 1).

**Status:** SSIS ETL complete. Power BI phase in progress.

## Contents
1. [Dataset](#dataset)
2. [Architecture](#architecture)
3. [Repository structure](#repository-structure)
4. [ETL data flow](#etl-data-flow)
5. [Data quality](#data-quality)
6. [Repeatability and audit](#repeatability-and-audit)
7. [Rebuild from zero](#rebuild-from-zero)
8. [Handoff to Power BI](#handoff-to-power-bi)
9. [Screenshots](#screenshots)
10. [Team](#team)

## Dataset
- Source: [Online Retail II, UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (Chen, 2012), licensed CC BY 4.0.
- About 1.07 million invoice lines from a UK online retailer, December 2009 to December 2011. Prices are in GBP.
- Columns: Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer ID, Country.
- The original file is split into two parts for this project: an Excel file (2009-2010) and a CSV file (2010-2011). The country list is kept in a separate SQL Server database, `OnlineRetailSource` (43 countries), so the ETL reads from SQL, Excel and CSV.

## Architecture
```mermaid
flowchart LR
    X[Excel 2009-2010] --> P
    C[CSV 2010-2011] --> P
    S[(OnlineRetailSource<br/>Countries, 43 rows)] --> P
    P[SSIS package<br/>control flow + data flow] --> DW
    subgraph DW [OnlineRetailDW]
        STG[stg_InvoiceLines]
        F[FactSales]
        D1[DimCustomers]
        D2[DimProducts]
        D3[DimCountries]
        D4[DimDate]
        R[RejectedRows]
        A[ETL_Audit]
    end
    DW --> BI[Power BI]
```

The warehouse is a star schema: one fact table (`FactSales`) with four dimensions. Rows that fail a data quality rule go to `RejectedRows`. Every package run is logged in `ETL_Audit`.

## Repository structure
```
.
├── README.md
├── OnlineRetailETL/          OnlineRetailETL.slnx, .dtproj and the package(s)
├── SQL/
│   ├── 01_create_database_and_staging.sql
│   ├── 02_create_dw_tables.sql
│   ├── 03_checks_before_etl.sql
│   ├── 04_dimension_validation.sql
│   ├── 05_reset_before_rerun.sql
│   └── 06_checks_after_etl.sql
├── Data-Source/              small source files, Instructions.txt, link to the big CSV
└── docs/
    ├── business-rules.md
    ├── duplicates-rule.md
    ├── reject-reasons.md
    └── screenshots/
```

## ETL data flow
1. Two file sources (Excel and CSV) are read.
2. **Data Conversion** casts the text columns to the correct types.
3. **Union All** merges both files into one stream.
4. **Derived Columns** add:
   - `LineTotal = Quantity * Price`
   - `DateKey` as an int in YYYYMMDD format
   - `InvoiceType` (sale, or cancellation when the invoice starts with `C`)
   - `RejectReason`, built from the data quality rules
5. **Row Count** keeps the number of source rows for the audit log.
6. **Conditional Split** separates valid rows from invalid rows.
7. **Lookups** find the surrogate keys in `DimCustomers`, `DimProducts` and `DimCountries`.
8. Valid rows are loaded into `FactSales` through an OLE DB Destination.

Every rejected row, from the split or from a failed lookup, is written to `RejectedRows` with its reason and a timestamp. Nothing is dropped silently. Countries are loaded DB to DB from `OnlineRetailSource` with an OLE DB Source.

More detail: [docs/business-rules.md](docs/business-rules.md).

## Data quality
Verified run on December 1, 2026:

| | Rows |
|---|---:|
| Source rows read | 1,067,371 |
| Loaded into FactSales | 717,095 |
| Rejected into RejectedRows | 350,276 |

The reason for each rejection, with counts, is in [docs/reject-reasons.md](docs/reject-reasons.md). The rule for duplicate products is in [docs/duplicates-rule.md](docs/duplicates-rule.md).

## Repeatability and audit
- `ETL_Audit` stores one row per logged stage of every run (RunID, RunTime, Stage, RowsCount, Details).
- `SQL/05_reset_before_rerun.sql` clears `FactSales` and `RejectedRows` before a reload, so running the package again never doubles the rows. A rerun gives the same 717,095 fact rows.

## Rebuild from zero
1. Run `SQL/01_create_database_and_staging.sql`, then `SQL/02_create_dw_tables.sql` in SSMS.
2. Prepare the sources by following `Data-Source/Instructions.txt` (small files are in the repo, the large CSV is downloaded from UCI) and load the Countries list into `OnlineRetailSource`.
3. Open `OnlineRetailETL.slnx` in Visual Studio (SSDT) and check the connection managers (server name, file paths).
4. Optional: run `SQL/03_checks_before_etl.sql` to see the tables before loading.
5. Run the package.
6. Validate with `SQL/04_dimension_validation.sql` and `SQL/06_checks_after_etl.sql`. Expected: 717,095 rows in FactSales and 350,276 in RejectedRows.
7. To run again, execute `SQL/05_reset_before_rerun.sql` first.

## Handoff to Power BI
- **Server / database:** `localhost` / `OnlineRetailDW` (Windows Authentication).
- **Tables:** `FactSales` (717,095 rows), `DimCustomers` (5,955), `DimProducts` (4,481), `DimCountries` (43), `DimDate` (739). `RejectedRows` (350,276) and `ETL_Audit` are for checking only.
- **Relationships (FactSales many to one):**
  - `DateKey` (int, YYYYMMDD) -> `DimDate.DateKey`
  - `CustomerKey` -> `DimCustomers.CustomerKey`
  - `ProductKey` -> `DimProducts.ProductKey`
  - `CountryKey` -> `DimCountries.CountryKey`
- **Date table:** must cover 2009-12-01 to 2011-12-09.
- **Validation reference:** `SUM(LineTotal)` over FactSales = 15,553,324.65. Use it to check the first DAX total measure.
- **Warning:** rejected rows are not in FactSales. Totals in Power BI will be lower than the raw dataset, by design (see [docs/reject-reasons.md](docs/reject-reasons.md)). Cancellation invoices are marked with `InvoiceType`.

## Screenshots
Control flow, data flow, run results and validation outputs are in [docs/screenshots/](docs/screenshots/).

## Team
- Nader Mostafa
- Youssef Ibrahim
- Youssef Ehab
- Yara Sameh
- Hana Hamam
- Menna Mohamed
- Malak Ismail
