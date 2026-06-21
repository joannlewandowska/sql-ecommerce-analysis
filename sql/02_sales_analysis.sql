-- 02_sales_analysis.sql
-- Sales analysis for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO


-- 1. Total revenue, freight value and number of order items
-- Revenue is calculated from product price.
-- Freight value is shown separately.

SELECT
    COUNT(*) AS total_order_items,
    SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS total_revenue,
    SUM(TRY_CAST(REPLACE(freight_value, ',', '.') AS decimal(18,2))) AS total_freight_value
FROM order_items;
GO


-- 2. Total delivered orders, total revenue and average order value
-- First, calculate revenue per order.
-- Then aggregate order-level revenue.

WITH order_revenue AS (
    SELECT
        oi.order_id,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items oi
    GROUP BY oi.order_id
)

SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(orv.order_revenue) AS total_revenue,
    AVG(orv.order_revenue) AS average_order_value
FROM orders o
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE o.order_status = 'delivered';
GO


-- 3. Monthly revenue and number of orders
-- This shows how sales changed over time.

WITH order_revenue AS (
    SELECT
        oi.order_id,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items oi
    GROUP BY oi.order_id
)

SELECT
    FORMAT(TRY_CONVERT(datetime2, o.order_purchase_timestamp), 'yyyy-MM') AS order_month,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(orv.order_revenue) AS total_revenue,
    AVG(orv.order_revenue) AS average_order_value
FROM orders o
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_purchase_timestamp) IS NOT NULL
GROUP BY FORMAT(TRY_CONVERT(datetime2, o.order_purchase_timestamp), 'yyyy-MM')
ORDER BY order_month;
GO


-- 4. Revenue by order status
-- This helps check how much revenue is connected with different order statuses.

WITH order_revenue AS (
    SELECT
        oi.order_id,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items oi
    GROUP BY oi.order_id
)

SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(orv.order_revenue) AS total_revenue
FROM orders o
JOIN order_revenue orv
    ON o.order_id = orv.order_id
GROUP BY o.order_status
ORDER BY total_revenue DESC;
GO


-- 5. Revenue by customer state
-- This shows which states generated the highest revenue.

WITH order_revenue AS (
    SELECT
        oi.order_id,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items oi
    GROUP BY oi.order_id
)

SELECT TOP 10
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(orv.order_revenue) AS total_revenue,
    AVG(orv.order_revenue) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;
GO


-- 6. Top 10 product categories by revenue
-- Category names are translated from Portuguese to English.

SELECT TOP 10
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY total_revenue DESC;
GO


-- 7. Top 10 sellers by revenue

SELECT TOP 10
    s.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY 
    s.seller_id,
    s.seller_state
ORDER BY total_revenue DESC;
GO


-- 8. Revenue by payment type
-- This uses payments table and shows which payment methods were most used.

SELECT
    payment_type,
    COUNT(*) AS number_of_payments,
    SUM(TRY_CAST(REPLACE(payment_value, ',', '.') AS decimal(18,2))) AS total_payment_value,
    AVG(TRY_CAST(REPLACE(payment_value, ',', '.') AS decimal(18,2))) AS average_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;
GO


-- 9. Monthly revenue with year and month separated
-- This version is useful if you later want to export results to Excel or Power BI.

WITH order_revenue AS (
    SELECT
        oi.order_id,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items oi
    GROUP BY oi.order_id
)

SELECT
    YEAR(TRY_CONVERT(datetime2, o.order_purchase_timestamp)) AS order_year,
    MONTH(TRY_CONVERT(datetime2, o.order_purchase_timestamp)) AS order_month_number,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(orv.order_revenue) AS total_revenue
FROM orders o
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_purchase_timestamp) IS NOT NULL
GROUP BY 
    YEAR(TRY_CONVERT(datetime2, o.order_purchase_timestamp)),
    MONTH(TRY_CONVERT(datetime2, o.order_purchase_timestamp))
ORDER BY 
    order_year,
    order_month_number;
GO