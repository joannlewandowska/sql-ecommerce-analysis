-- 03_customer_analysis.sql
-- Customer analysis for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO


-- 1. Total number of customer records and unique customers

SELECT
    COUNT(*) AS total_customer_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;
GO


-- 2. Customers by state

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers
GROUP BY customer_state
ORDER BY unique_customers DESC;
GO


-- 3. Top 10 cities by number of unique customers

SELECT TOP 10
    customer_city,
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers
GROUP BY 
    customer_city,
    customer_state
ORDER BY unique_customers DESC;
GO


-- 4. Orders by customer state

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS number_of_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY number_of_orders DESC;
GO


-- 5. Revenue by customer state

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
)

SELECT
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


-- 6. Top 10 customers by total revenue

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
)

SELECT TOP 10
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(orv.order_revenue) AS total_revenue,
    AVG(orv.order_revenue) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_revenue DESC;
GO


-- 7. Customer purchase frequency
-- This groups customers by the number of delivered orders they placed.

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
    number_of_orders,
    COUNT(*) AS number_of_customers
FROM customer_orders
GROUP BY number_of_orders
ORDER BY number_of_orders;
GO


-- 8. Customer purchase frequency groups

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


-- 9. Average order value by customer state

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(TRY_CAST(REPLACE(price, ',', '.') AS decimal(18,2))) AS order_revenue
    FROM order_items
    GROUP BY order_id
)

SELECT
    c.customer_state,
    AVG(orv.order_revenue) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_revenue orv
    ON o.order_id = orv.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_order_value DESC;
GO