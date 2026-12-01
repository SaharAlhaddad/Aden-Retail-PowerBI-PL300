SET search_path TO training;
-- Fact sales at line-item grain, with signed revenue for returned transactions.
CREATE OR REPLACE VIEW fact_sales AS
SELECT i.sale_item_id,s.sale_id,s.sale_date,s.customer_id,s.store_id,s.employee_id,i.product_id,s.sales_channel,s.status,i.quantity,i.unit_price,i.discount_pct,
ROUND(i.quantity*i.unit_price*(1-i.discount_pct/100),2) AS gross_line_amount,
CASE WHEN s.status='Completed' THEN ROUND(i.quantity*i.unit_price*(1-i.discount_pct/100),2)
WHEN s.status='Returned' THEN -ROUND(i.quantity*i.unit_price*(1-i.discount_pct/100),2)
ELSE 0 END AS net_sales_amount
FROM sale_items i JOIN sales s ON s.sale_id=i.sale_id;
-- Use products, customers, stores, employees, and sales_targets as dimensions/other facts in Power BI.
