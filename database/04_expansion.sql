-- Run after 01_schema.sql and 02_seed.sql. Safe to rerun.
BEGIN;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS lab;
ALTER TABLE training.products ADD COLUMN IF NOT EXISTS brand text;
ALTER TABLE training.products ADD COLUMN IF NOT EXISTS launch_date date;
ALTER TABLE training.customers ADD COLUMN IF NOT EXISTS loyalty_tier text;
ALTER TABLE training.customers ADD COLUMN IF NOT EXISTS email text;
UPDATE training.products SET brand=(ARRAY['NovaTech','Desert Digital','Orbit','Falcon','Atlas'])[1+(product_id%5)], launch_date=DATE '2020-01-01'+(product_id*9)%2000;
UPDATE training.customers SET loyalty_tier=(ARRAY['Bronze','Silver','Gold','Platinum'])[1+(customer_id%4)], email='customer'||customer_id||'@example.test';
-- Record historical item cost to avoid using today's catalog cost for old transactions.
ALTER TABLE training.sale_items ADD COLUMN IF NOT EXISTS unit_cost_at_sale numeric(12,2);
UPDATE training.sale_items i SET unit_cost_at_sale=p.unit_cost FROM training.products p WHERE i.product_id=p.product_id AND i.unit_cost_at_sale IS NULL;
ALTER TABLE training.sale_items ALTER COLUMN unit_cost_at_sale SET NOT NULL;
-- Order status is the authoritative return/cancellation indicator for this synthetic dataset.
-- Target amounts are gross sales targets; compare to net sales only if that is the business definition.
CREATE OR REPLACE VIEW analytics.dim_product AS
SELECT p.product_id,p.sku,p.product_name,p.brand,p.launch_date,c.category_name,s.supplier_name,s.country AS supplier_country,p.unit_cost AS current_unit_cost,p.list_price
FROM training.products p JOIN training.categories c USING(category_id) JOIN training.suppliers s USING(supplier_id);
CREATE OR REPLACE VIEW analytics.dim_customer AS
SELECT customer_id,customer_name,city AS customer_city,segment,signup_date,loyalty_tier FROM training.customers;
CREATE OR REPLACE VIEW analytics.dim_store AS
SELECT store_id,store_name,city AS store_city,region,opening_date FROM training.stores;
CREATE OR REPLACE VIEW analytics.dim_employee AS
SELECT employee_id,employee_name,store_id AS home_store_id,hire_date FROM training.employees;
CREATE OR REPLACE VIEW analytics.dim_date AS
SELECT d::date AS date_key, EXTRACT(YEAR FROM d)::int AS year, EXTRACT(QUARTER FROM d)::int AS quarter,
EXTRACT(MONTH FROM d)::int AS month_number,TO_CHAR(d,'Mon') AS month_name,
TO_CHAR(d,'YYYY-MM') AS year_month,EXTRACT(ISODOW FROM d)::int AS weekday_number,
TO_CHAR(d,'Dy') AS weekday_name
FROM generate_series(DATE '2022-01-01',DATE '2027-12-31',INTERVAL '1 day') AS d;
CREATE OR REPLACE VIEW analytics.fact_sales AS
SELECT i.sale_item_id,s.sale_id,s.sale_date AS order_date,s.customer_id,s.store_id,s.employee_id,i.product_id,
s.sales_channel,s.status,i.quantity,i.unit_price,i.unit_cost_at_sale,i.discount_pct,
ROUND(i.quantity*i.unit_price,2) AS list_amount,
ROUND(i.quantity*i.unit_price*i.discount_pct/100,2) AS discount_amount,
CASE WHEN s.status='Completed' THEN ROUND(i.quantity*i.unit_price*(1-i.discount_pct/100),2)
WHEN s.status='Returned' THEN -ROUND(i.quantity*i.unit_price*(1-i.discount_pct/100),2) ELSE 0 END AS net_sales_amount,
CASE WHEN s.status='Completed' THEN ROUND(i.quantity*i.unit_cost_at_sale,2)
WHEN s.status='Returned' THEN -ROUND(i.quantity*i.unit_cost_at_sale,2) ELSE 0 END AS net_cost_amount
FROM training.sale_items i JOIN training.sales s ON s.sale_id=i.sale_id;
CREATE OR REPLACE VIEW analytics.fact_targets AS SELECT store_id,target_month AS month_start,target_amount FROM training.sales_targets;
-- Inventory is a current-state snapshot, not a historical movement fact.
CREATE OR REPLACE VIEW analytics.fact_inventory AS SELECT store_id,product_id,stock_on_hand,reorder_level FROM training.inventory;
-- RLS demonstration: synthetic viewer identity mapped to a region.
CREATE TABLE IF NOT EXISTS lab.region_access (user_email text PRIMARY KEY, region text NOT NULL);
INSERT INTO lab.region_access(user_email,region) VALUES
('central.manager@example.test','Central'),('west.manager@example.test','West'),('east.manager@example.test','East'),('other.manager@example.test','Other')
ON CONFLICT(user_email) DO UPDATE SET region=EXCLUDED.region;
COMMIT;
