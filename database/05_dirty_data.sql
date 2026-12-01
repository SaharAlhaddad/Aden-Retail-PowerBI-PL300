-- Deliberately messy lab data, isolated from production-like training tables.
-- Re-run safely. These tables are ONLY for Power Query exercises.
DROP TABLE IF EXISTS lab.dirty_sales_import;
CREATE TABLE lab.dirty_sales_import (
raw_row_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,order_ref text,order_date_text text,
store_name_text text,product_sku_text text,quantity_text text,unit_price_text text,
discount_text text,customer_email_text text);
INSERT INTO lab.dirty_sales_import(order_ref,order_date_text,store_name_text,product_sku_text,quantity_text,unit_price_text,discount_text,customer_email_text)
SELECT 'ORD-'||g,CASE WHEN g%19=0 THEN 'not-a-date' WHEN g%7=0 THEN TO_CHAR(DATE '2025-01-01'+g%300,'DD/MM/YYYY') ELSE TO_CHAR(DATE '2025-01-01'+g%300,'YYYY-MM-DD') END,
CASE WHEN g%13=0 THEN ' riyadh ' WHEN g%11=0 THEN 'RIYADH' ELSE (ARRAY['Riyadh','Jeddah','Dammam'])[1+(g%3)] END,
'SKU-'||LPAD((1+(g%300))::text,5,'0'),
CASE WHEN g%23=0 THEN NULL WHEN g%29=0 THEN 'unknown' ELSE (1+g%5)::text END,
CASE WHEN g%31=0 THEN 'SAR 1,200.00' ELSE (100+g%500)::text END,
CASE WHEN g%17=0 THEN '10%' ELSE '0' END,
CASE WHEN g%37=0 THEN NULL ELSE 'customer'||(1+g%5000)||'@example.test' END
FROM generate_series(1,600) g;
-- Exact duplicate business record, distinct row ID.
INSERT INTO lab.dirty_sales_import(order_ref,order_date_text,store_name_text,product_sku_text,quantity_text,unit_price_text,discount_text,customer_email_text)
SELECT order_ref,order_date_text,store_name_text,product_sku_text,quantity_text,unit_price_text,discount_text,customer_email_text
FROM lab.dirty_sales_import WHERE raw_row_id<=30;
DROP TABLE IF EXISTS lab.monthly_sales_wide;
CREATE TABLE lab.monthly_sales_wide(store_name text,jan_2025 numeric,feb_2025 numeric,mar_2025 numeric);
INSERT INTO lab.monthly_sales_wide VALUES ('Riyadh',120000,135000,142000),('Jeddah',97000,105000,99000),('Dammam',85000,91000,96000);
DROP TABLE IF EXISTS lab.online_orders;
DROP TABLE IF EXISTS lab.instore_orders;
CREATE TABLE lab.online_orders(order_ref text,channel text,amount numeric);
CREATE TABLE lab.instore_orders(order_ref text,channel text,amount numeric);
INSERT INTO lab.online_orders SELECT 'ON-'||g,'Online',100+g*3 FROM generate_series(1,30) g;
INSERT INTO lab.instore_orders SELECT 'ST-'||g,'In-store',200+g*4 FROM generate_series(1,30) g;
