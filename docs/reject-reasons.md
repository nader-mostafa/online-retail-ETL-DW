# Reject reasons

Verified run on Dec 1.
Source rows 1,067,371 = 717,095 loaded into FactSales + 350,276 rejected into RejectedRows.

| RejectReason | Rows | Why the rule exists |
|---|---:|---|
| Missing CustomerID | 234,449 | Fact needs a customer key. About 25% of Online Retail II has no customer, that is how the dataset is. |
| Product not found in DimProducts | 85,391 | No ProductKey to link. Includes codes like POST / BANK CHARGES (service fees, not real products) and codes missing from the product dimension. |
| Quantity is zero or negative | 12,670 | A sale line needs a real quantity. |
| Missing Invoice | 10,209 | Can't identify the invoice. |
| InvoiceDate is empty | 4,795 | No date means no DateKey. |
| Price is zero or negative | 2,762 | LineTotal would be wrong. |

## For readers (Power BI)
- SumLineTotal of loaded rows = 15,553,324.65
- Dates from 2009-12-01 to 2011-12-09
