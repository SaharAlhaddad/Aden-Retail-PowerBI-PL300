-- Expected baseline after running all scripts: 15 stores, 300 products,
-- 5000 customers, 50000 orders, 125000 sales lines, 4500 inventory rows,
-- 540 monthly targets, 630 dirty import rows.
SELECT 'stores' AS dataset,COUNT(*) AS rows FROM training.stores
UNION ALL SELECT 'products',COUNT(*) FROM training.products
UNION ALL SELECT 'customers',COUNT(*) FROM training.customers
UNION ALL SELECT 'sales',COUNT(*) FROM training.sales
UNION ALL SELECT 'sale_items',COUNT(*) FROM training.sale_items
UNION ALL SELECT 'fact_sales',COUNT(*) FROM analytics.fact_sales
UNION ALL SELECT 'inventory',COUNT(*) FROM analytics.fact_inventory
UNION ALL SELECT 'targets',COUNT(*) FROM analytics.fact_targets
UNION ALL SELECT 'dirty_sales_import',COUNT(*) FROM lab.dirty_sales_import;
-- Every sales line must match a dimension row; test relationship keys.
SELECT COUNT(*) AS unmatched_products FROM analytics.fact_sales f LEFT JOIN analytics.dim_product p ON p.product_id=f.product_id WHERE p.product_id IS NULL;
SELECT COUNT(*) AS unmatched_customers FROM analytics.fact_sales f LEFT JOIN analytics.dim_customer c ON c.customer_id=f.customer_id WHERE c.customer_id IS NULL;
-- Synthetic seed ensures employee home store matches sales store.
SELECT COUNT(*) AS employee_store_mismatches FROM analytics.fact_sales f JOIN analytics.dim_employee e ON e.employee_id=f.employee_id WHERE f.store_id<>e.home_store_id;
-- Check for synthetic data patterns before recording: deterministic data is not a statistical sample.
SELECT status,COUNT(*) AS lines,SUM(net_sales_amount) AS net_sales FROM analytics.fact_sales GROUP BY status ORDER BY status;
