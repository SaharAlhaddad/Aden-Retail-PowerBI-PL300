# Power Query teaching labs (Arabic explanation + English terminology)

Use `lab` for intentionally dirty tables. Keep `analytics` clean.

| Lab | Source | Student task | PL-300 concepts |
|---|---|---|---|
| PQ01 | lab.dirty_sales_import | Column Quality/Distribution/Profile; count errors/nulls | Data profiling |
| PQ02 | lab.dirty_sales_import | Trim/Clean, standardize Riyadh variants | Replace Values, Text.Transform |
| PQ03 | lab.dirty_sales_import | Remove duplicate `order_ref` after deciding business key | Remove Duplicates |
| PQ04 | lab.dirty_sales_import | Parse mixed date formats using explicit locale; flag invalid dates | Change Type Using Locale, errors |
| PQ05 | lab.dirty_sales_import | Remove SAR and thousands separator; parse unit price | Transform columns |
| PQ06 | lab.dirty_sales_import | Convert discount text `10%` to decimal 0.10 | Data types |
| PQ07 | lab.monthly_sales_wide | Unpivot month columns, extract month and year | Unpivot |
| PQ08 | lab.online_orders + lab.instore_orders | Append to one fact table | Append |
| PQ09 | lab.dirty_sales_import + analytics.dim_product | Merge on SKU with left outer join | Merge, join types |
| PQ10 | analytics.fact_sales | Create staging reference, disable load on staging; compare Duplicate | Reference vs Duplicate |
| PQ11 | analytics.dim_product | Group by category; count products and average price | Group By |
| PQ12 | analytics.fact_sales | Compare source-side aggregation, query folding, refresh time | Query folding |

For every lesson: business requirement -> demonstrate -> explain why other choices are wrong -> one original PL-300-style question. Note that query references do not guarantee a single SQL source request during refresh.
