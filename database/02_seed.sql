SET search_path TO training;
INSERT INTO categories(category_name) SELECT unnest(ARRAY['Laptops','Phones','Tablets','Monitors','Printers','Headphones','Keyboards','Mice','Networking','Storage','Cameras','Accessories']);
INSERT INTO suppliers(supplier_name,country) SELECT 'Supplier '||g, (ARRAY['Saudi Arabia','UAE','China','Germany','Japan'])[1+(g%5)] FROM generate_series(1,25) g;
INSERT INTO stores(store_name,city,region,opening_date)
SELECT 'Aden Store '||g,(ARRAY['Riyadh','Jeddah','Dammam','Makkah','Madinah','Abha','Tabuk','Hail','Jazan','Khobar','Taif','Buraidah','Najran','Yanbu','Al Ahsa'])[g],(CASE WHEN g IN (1,12,15) THEN 'Central' WHEN g IN (2,4,5,11,14) THEN 'West' WHEN g IN (3,10) THEN 'East' ELSE 'Other' END),date '2020-01-01'+(g*32) FROM generate_series(1,15) g;
INSERT INTO products(sku,product_name,category_id,supplier_id,unit_cost,list_price)
SELECT 'SKU-'||lpad(g::text,5,'0'),'Product '||g,1+((g-1)%12),1+((g-1)%25),round((30+(g*17)%2500)::numeric,2),round(((30+(g*17)%2500)*1.3)::numeric,2) FROM generate_series(1,300) g;
INSERT INTO employees(store_id,employee_name,hire_date)
SELECT 1+((g-1)%15),'Employee '||g,date '2021-01-01'+((g*13)%1400) FROM generate_series(1,105) g;
INSERT INTO customers(customer_name,city,segment,signup_date)
SELECT 'Customer '||g,(ARRAY['Riyadh','Jeddah','Dammam','Makkah','Madinah'])[1+(g%5)],(ARRAY['Consumer','Corporate','Small Business'])[1+(g%3)],date '2022-01-01'+((g*11)%1400) FROM generate_series(1,5000) g;
-- 50,000 transactions across 2023-2025, with some cancelled and returned orders.
INSERT INTO sales(sale_date,customer_id,store_id,employee_id,sales_channel,status)
SELECT date '2023-01-01'+((g*37)%1095),1+((g*71)%5000),1+((g-1)%15),1+((g-1)%105),CASE WHEN g%5=0 THEN 'Online' ELSE 'In-store' END,CASE WHEN g%37=0 THEN 'Cancelled' WHEN g%23=0 THEN 'Returned' ELSE 'Completed' END FROM generate_series(1,50000) g;
-- 2-3 line items per transaction; product and quantity vary predictably.
INSERT INTO sale_items(sale_id,product_id,quantity,unit_price,discount_pct)
SELECT s.sale_id,1+((s.sale_id*13+line.n*29)%300)::int,1+((s.sale_id+line.n)%4)::int,p.list_price,CASE WHEN (s.sale_id+line.n)%7=0 THEN 10 ELSE 0 END
FROM sales s CROSS JOIN LATERAL generate_series(1,2+(s.sale_id%2)::int) line(n)
JOIN products p ON p.product_id=1+((s.sale_id*13+line.n*29)%300)::int;
INSERT INTO inventory(store_id,product_id,stock_on_hand,reorder_level)
SELECT st.store_id,p.product_id,((st.store_id*17+p.product_id*7)%180),20 FROM stores st CROSS JOIN products p;
INSERT INTO sales_targets(store_id,target_month,target_amount)
SELECT st.store_id,month::date,200000+(st.store_id*12000) FROM stores st CROSS JOIN generate_series(date '2023-01-01',date '2025-12-01',interval '1 month') month;
ANALYZE;
