# Aden Retail — PL-300 teaching database

Fictional data for a Power BI course. No real customer or employee information.

## Requirements
PostgreSQL 14+ and psql or pgAdmin.

## Installation with psql
```bash
createdb aden_retail
psql -d aden_retail -f 01_schema.sql
psql -d aden_retail -f 02_seed.sql
psql -d aden_retail -f 03_powerbi_views.sql
```

In pgAdmin, create database `aden_retail`, open Query Tool, and run the three files **in order**.

**Warning:** `01_schema.sql` drops and recreates the `training` schema and its contents. Run only on a dedicated training database.

## Check
```sql
SELECT count(*) FROM training.sales; -- 50000
SELECT count(*) FROM training.sale_items; -- 125000
SELECT count(*) FROM training.fact_sales; -- 125000
SELECT count(*) FROM training.inventory; -- 4500
SELECT count(*) FROM training.sales_targets; -- 540
```

## Power BI
Connect to PostgreSQL database `aden_retail` and import `training.fact_sales`, `training.products`, `training.customers`, `training.stores`, `training.employees`, and `training.sales_targets`.

Build one-to-many relationships from dimensions to `fact_sales` on matching IDs. Build a separate Date dimension in Power BI and link it to `fact_sales[sale_date]` and, as appropriate, to `sales_targets[target_month]`. The `fact_sales` view is at **sale-item** grain. `sales_targets` is at **store-month** grain: don't join these two fact tables directly.

The `net_sales_amount` measure is a simplified training convention: returned orders are negative, cancelled orders zero. This is not a complete financial accounting model.

For lessons on cleaning errors, use a **separate intentionally dirty CSV** rather than corrupting the main relational database.
