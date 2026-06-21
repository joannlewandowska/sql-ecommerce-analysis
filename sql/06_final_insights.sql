-- 06_final_insights.sql
-- Final business insights for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO


-- 1. Main business KPIs
-- This query summarizes the most important metrics for the project.

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
)

SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    SUM(orv.order_revenue) AS total_revenue,
    AVG(orv.order_revenue) AS average_order_value,
    COUNT(DISTINCT oi.seller_id) AS number_of_sellers
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_revenue orv
    ON o.order_id = orv.order_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';
GO


-- 2. Revenue trend by month
-- This shows how revenue changed over time.

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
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


-- 3. Top 10 product categories by revenue
-- This identifies the strongest product categories.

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


-- 4. Top 10 customer states by revenue
-- This shows where the highest revenue came from.

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
)

SELECT TOP 10
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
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


-- 5. Top 10 sellers by revenue
-- This identifies sellers with the highest generated revenue.

SELECT TOP 10
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC;
GO


-- 6. Payment type performance
-- This shows the most important payment methods by payment value.

SELECT
    payment_type,
    COUNT(*) AS number_of_payments,
    SUM(TRY_CAST(REPLACE(payment_value, ',', '.') AS decimal(18,2))) AS total_payment_value,
    AVG(TRY_CAST(REPLACE(payment_value, ',', '.') AS decimal(18,2))) AS average_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;
GO


-- 7. Delivery performance
-- This compares on-time and delayed deliveries.

SELECT
    CASE
        WHEN TRY_CONVERT(datetime2, order_delivered_customer_date) 
             <= TRY_CONVERT(datetime2, order_estimated_delivery_date)
        THEN 'On time'
        ELSE 'Delayed'
    END AS delivery_status,
    COUNT(*) AS number_of_orders
FROM orders
WHERE 
    order_status = 'delivered'
    AND TRY_CONVERT(datetime2, order_delivered_customer_date) IS NOT NULL
    AND TRY_CONVERT(datetime2, order_estimated_delivery_date) IS NOT NULL
GROUP BY
    CASE
        WHEN TRY_CONVERT(datetime2, order_delivered_customer_date) 
             <= TRY_CONVERT(datetime2, order_estimated_delivery_date)
        THEN 'On time'
        ELSE 'Delayed'
    END
ORDER BY number_of_orders DESC;
GO


-- 8. Average review score by delivery status
-- This checks whether delayed deliveries were connected with lower customer ratings.

SELECT
    CASE
        WHEN TRY_CONVERT(datetime2, o.order_delivered_customer_date) 
             <= TRY_CONVERT(datetime2, o.order_estimated_delivery_date)
        THEN 'On time'
        ELSE 'Delayed'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    AVG(TRY_CAST(r.review_score AS decimal(10,2))) AS average_review_score
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_delivered_customer_date) IS NOT NULL
    AND TRY_CONVERT(datetime2, o.order_estimated_delivery_date) IS NOT NULL
    AND TRY_CAST(r.review_score AS decimal(10,2)) IS NOT NULL
GROUP BY
    CASE
        WHEN TRY_CONVERT(datetime2, o.order_delivered_customer_date) 
             <= TRY_CONVERT(datetime2, o.order_estimated_delivery_date)
        THEN 'On time'
        ELSE 'Delayed'
    END
ORDER BY average_review_score DESC;
GO


-- 9. Average delivery time by review score
-- This helps understand the relationship between delivery time and customer satisfaction.

SELECT
    r.review_score,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    AVG(DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, o.order_purchase_timestamp),
        TRY_CONVERT(datetime2, o.order_delivered_customer_date)
    )) AS average_delivery_days
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_purchase_timestamp) IS NOT NULL
    AND TRY_CONVERT(datetime2, o.order_delivered_customer_date) IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score;
GO


-- 10. Customer purchase frequency groups
-- This shows how many customers purchased once or returned.

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS number_of_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN number_of_orders = 1 THEN 'One-time customer'
        WHEN number_of_orders BETWEEN 2 AND 3 THEN 'Returning customer'
        ELSE 'Frequent customer'
    END AS customer_group,
    COUNT(*) AS number_of_customers
FROM customer_orders
GROUP BY
    CASE
        WHEN number_of_orders = 1 THEN 'One-time customer'
        WHEN number_of_orders BETWEEN 2 AND 3 THEN 'Returning customer'
        ELSE 'Frequent customer'
    END
ORDER BY number_of_customers DESC;
GO