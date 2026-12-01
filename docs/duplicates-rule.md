# Duplicates rule

Duplicate StockCodes in `DimProducts` are removed. We keep the key that `FactSales` references.
Before any delete I check the key with a LEFT JOIN count on FactSales (SalesReferences), so a key that has sales is never deleted.

Evidence: StockCode `47503J` showed up more than once in DimProducts after repeated loads. The extra keys had 0 sales references and were removed, and the duplicate check (`SQL/04_dimension_validation.sql`) now returns 0 rows.
