-- 05_delivery_review_analysis.sql
-- Delivery and review analysis for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO


-- 1. Delivery status summary
-- This shows how many orders were delivered, canceled, shipped, etc.

SELECT
    order_status,
    COUNT(*) AS number_of_orders
FROM orders
GROUP BY order_status
ORDER BY number_of_orders DESC;
GO


-- 2. Average delivery time for delivered orders
-- Delivery time is calculated as the difference between purchase date and customer delivery date.

SELECT
    AVG(DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, order_purchase_timestamp),
        TRY_CONVERT(datetime2, order_delivered_customer_date)
    )) AS average_delivery_days
FROM orders
WHERE 
    order_status = 'delivered'
    AND TRY_CONVERT(datetime2, order_purchase_timestamp) IS NOT NULL
    AND TRY_CONVERT(datetime2, order_delivered_customer_date) IS NOT NULL;
GO


-- 3. Delivery time by customer state

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    AVG(DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, o.order_purchase_timestamp),
        TRY_CONVERT(datetime2, o.order_delivered_customer_date)
    )) AS average_delivery_days
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_purchase_timestamp) IS NOT NULL
    AND TRY_CONVERT(datetime2, o.order_delivered_customer_date) IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;
GO


-- 4. On-time vs delayed deliveries
-- An order is delayed when delivered_customer_date is later than estimated_delivery_date.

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


-- 5. Delay length for delayed orders
-- This shows how many days late delayed orders were.

SELECT
    COUNT(*) AS delayed_orders,
    AVG(DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, order_estimated_delivery_date),
        TRY_CONVERT(datetime2, order_delivered_customer_date)
    )) AS average_delay_days,
    MAX(DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, order_estimated_delivery_date),
        TRY_CONVERT(datetime2, order_delivered_customer_date)
    )) AS max_delay_days
FROM orders
WHERE 
    order_status = 'delivered'
    AND TRY_CONVERT(datetime2, order_delivered_customer_date) 
        > TRY_CONVERT(datetime2, order_estimated_delivery_date);
GO


-- 6. Average review score

SELECT
    AVG(TRY_CAST(review_score AS decimal(10,2))) AS average_review_score,
    COUNT(*) AS number_of_reviews
FROM reviews
WHERE TRY_CAST(review_score AS decimal(10,2)) IS NOT NULL;
GO


-- 7. Review score distribution

SELECT
    review_score,
    COUNT(*) AS number_of_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;
GO


-- 8. Average review score by delivery status
-- This checks if delayed orders received lower review scores.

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


-- 9. Average review score by customer state

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    AVG(TRY_CAST(r.review_score AS decimal(10,2))) AS average_review_score
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN reviews r
    ON o.order_id = r.order_id
WHERE TRY_CAST(r.review_score AS decimal(10,2)) IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_review_score DESC;
GO


-- 10. Average delivery time by review score
-- This shows whether longer delivery time is connected with lower review scores.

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


-- 11. Orders with the longest delivery time

SELECT TOP 10
    o.order_id,
    c.customer_state,
    c.customer_city,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DATEDIFF(
        DAY,
        TRY_CONVERT(datetime2, o.order_purchase_timestamp),
        TRY_CONVERT(datetime2, o.order_delivered_customer_date)
    ) AS delivery_days,
    r.review_score
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN reviews r
    ON o.order_id = r.order_id
WHERE 
    o.order_status = 'delivered'
    AND TRY_CONVERT(datetime2, o.order_purchase_timestamp) IS NOT NULL
    AND TRY_CONVERT(datetime2, o.order_delivered_customer_date) IS NOT NULL
ORDER BY delivery_days DESC;
GO


-- 12. Review comments availability
-- This checks how many reviews include written comments.

SELECT
    CASE
        WHEN review_comment_message IS NULL OR review_comment_message = '' THEN 'No written comment'
        ELSE 'Written comment'
    END AS comment_status,
    COUNT(*) AS number_of_reviews
FROM reviews
GROUP BY
    CASE
        WHEN review_comment_message IS NULL OR review_comment_message = '' THEN 'No written comment'
        ELSE 'Written comment'
    END
ORDER BY number_of_reviews DESC;
GO