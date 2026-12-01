# DAX exercises (Power BI Desktop)

Load analytics.dim_date, dim_product, dim_customer, dim_store, dim_employee, fact_sales, fact_targets, fact_inventory. Rename tables in Power BI to DimDate, DimProduct, DimCustomer, DimStore, DimEmployee, FactSales, FactTargets, FactInventory.

## Base measures
```dax
Net Sales = SUM(FactSales[net_sales_amount])
Net Cost = SUM(FactSales[net_cost_amount])
Gross Profit = [Net Sales] - [Net Cost]
Gross Margin % = DIVIDE([Gross Profit], [Net Sales])
Orders = CALCULATE(DISTINCTCOUNT(FactSales[sale_id]), FactSales[status] = "Completed")
Average Order Value = DIVIDE(CALCULATE([Net Sales], FactSales[status] = "Completed"), [Orders])
Total Discount = CALCULATE(SUM(FactSales[discount_amount]), FactSales[status] = "Completed")
Units Sold = CALCULATE(SUM(FactSales[quantity]), FactSales[status] = "Completed")
Returned Orders = CALCULATE(DISTINCTCOUNT(FactSales[sale_id]), FactSales[status] = "Returned")
Cancelled Orders = CALCULATE(DISTINCTCOUNT(FactSales[sale_id]), FactSales[status] = "Cancelled")
Sales LY = CALCULATE([Net Sales], SAMEPERIODLASTYEAR(DimDate[date_key]))
Sales YoY % = DIVIDE([Net Sales] - [Sales LY], [Sales LY])
Sales YTD = TOTALYTD([Net Sales], DimDate[date_key])
Sales % All Stores = DIVIDE([Net Sales], CALCULATE([Net Sales], REMOVEFILTERS(DimStore)))
Sales % Selected Stores = DIVIDE([Net Sales], CALCULATE([Net Sales], ALLSELECTED(DimStore)))
Product Rank = RANKX(ALLSELECTED(DimProduct[product_name]), [Net Sales], , DESC, DENSE)
Target Sales = SUM(FactTargets[target_amount])
Target Achievement % = DIVIDE([Net Sales], [Target Sales])
Stock Units = SUM(FactInventory[stock_on_hand])
Stock Value = SUMX(FactInventory, FactInventory[stock_on_hand] * RELATED(DimProduct[current_unit_cost]))
```

## Exam scenario prompts
1. Why use SUMX for stock valuation rather than SUM?
2. Explain row context and filter context with `SUMX` and `CALCULATE`.
3. Compare `REMOVEFILTERS` vs `ALLSELECTED` for regional sales percentages.
4. Explain `SAMEPERIODLASTYEAR` and why a continuous Date table matters.
5. Explain `RELATED` vs `RELATEDTABLE` using store and employee dimensions.
6. Use `USERELATIONSHIP` after adding an optional shipping-date field in a future lab.
7. Compare calculated column vs measure for gross profit.
8. Use `PERCENTILEX.INC` for transaction value thresholds.
9. Explain why `CROSSJOIN(DimProduct,DimStore)` includes combinations with zero sales.
10. Discuss semi-additive stock: the current snapshot must not be summed across dates.

**Target caveat:** `FactTargets` is monthly and `FactSales` is daily. Monthly targets are not automatically day-prorated. Compare at month/store level or explicitly implement allocation logic.

**Returns caveat:** The signed returns convention in this course treats a returned order as fully reversed at the original order date. Real return-date accounting needs a separate return event/date.
