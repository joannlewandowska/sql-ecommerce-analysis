-- 04_product_seller_analysis.sql
-- Product, category and seller analysis for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO


-- 1. Number of products by category
-- Category names are translated from Portuguese to English.

SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(DISTINCT p.product_id) AS number_of_products
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY number_of_products DESC;
GO


-- 2. Top 10 product categories by revenue

SELECT TOP 10
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue,
    AVG(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS average_item_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY total_revenue DESC;
GO


-- 3. Top 10 product categories by number of items sold

SELECT TOP 10
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(*) AS number_of_items_sold,
    COUNT(DISTINCT oi.order_id) AS number_of_orders
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY number_of_items_sold DESC;
GO


-- 4. Top 10 products by revenue
-- Product IDs are used because the dataset does not contain product names.

SELECT TOP 10
    oi.product_id,
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(*) AS number_of_items_sold,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    oi.product_id,
    COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY total_revenue DESC;
GO


-- 5. Product price statistics by category

SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(*) AS number_of_order_items,
    MIN(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS min_price,
    MAX(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS max_price,
    AVG(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS average_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
HAVING COUNT(*) >= 100
ORDER BY average_price DESC;
GO


-- 6. Top 10 sellers by revenue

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


-- 7. Revenue by seller state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS number_of_sellers,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;
GO


-- 8. Seller performance groups by revenue

WITH seller_revenue AS (
    SELECT
        s.seller_id,
        s.seller_state,
        SUM(TRY_CAST(REPLACE(oi.price, ',', '.') AS decimal(18,2))) AS total_revenue
    FROM order_items oi
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    GROUP BY
        s.seller_id,
        s.seller_state
)

SELECT
    CASE
        WHEN total_revenue >= 100000 THEN 'High revenue seller'
        WHEN total_revenue >= 10000 THEN 'Medium revenue seller'
        ELSE 'Low revenue seller'
    END AS seller_group,
    COUNT(*) AS number_of_sellers,
    SUM(total_revenue) AS group_total_revenue,
    AVG(total_revenue) AS average_seller_revenue
FROM seller_revenue
GROUP BY
    CASE
        WHEN total_revenue >= 100000 THEN 'High revenue seller'
        WHEN total_revenue >= 10000 THEN 'Medium revenue seller'
        ELSE 'Low revenue seller'
    END
ORDER BY group_total_revenue DESC;
GO


-- 9. Categories with highest freight value

SELECT TOP 10
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(*) AS number_of_order_items,
    SUM(TRY_CAST(REPLACE(oi.freight_value, ',', '.') AS decimal(18,2))) AS total_freight_value,
    AVG(TRY_CAST(REPLACE(oi.freight_value, ',', '.') AS decimal(18,2))) AS average_freight_value
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY total_freight_value DESC;
GO


-- 10. Average product dimensions and weight by category
-- This can help identify categories with larger/heavier products.

SELECT TOP 10
    COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    COUNT(DISTINCT p.product_id) AS number_of_products,
    AVG(TRY_CAST(product_weight_g AS decimal(18,2))) AS average_weight_g,
    AVG(TRY_CAST(product_length_cm AS decimal(18,2))) AS average_length_cm,
    AVG(TRY_CAST(product_height_cm AS decimal(18,2))) AS average_height_cm,
    AVG(TRY_CAST(product_width_cm AS decimal(18,2))) AS average_width_cm
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE 
    TRY_CAST(product_weight_g AS decimal(18,2)) IS NOT NULL
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name)
ORDER BY average_weight_g DESC;
GO