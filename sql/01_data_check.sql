-- 01_data_check.sql
-- Basic data checks for the Olist e-commerce dataset
-- Project: SQL E-commerce Analysis
-- Tool: SQL Server Management Studio

USE OlistEcommerce;
GO

-- 1. Check all tables available in the database

SELECT 
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO


-- 2. Check number of rows in each table

SELECT 'customers' AS table_name, COUNT(*) AS rows_count FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation;
GO


-- 3. Preview main tables

SELECT TOP 10 *
FROM orders;
GO

SELECT TOP 10 *
FROM customers;
GO

SELECT TOP 10 *
FROM order_items;
GO

SELECT TOP 10 *
FROM payments;
GO

SELECT TOP 10 *
FROM reviews;
GO

SELECT TOP 10 *
FROM products;
GO


-- 4. Check order statuses

SELECT 
    order_status,
    COUNT(*) AS number_of_orders
FROM orders
GROUP BY order_status
ORDER BY number_of_orders DESC;
GO


-- 5. Count unique customers

SELECT 
    COUNT(*) AS total_customer_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;
GO


-- 6. Check duplicate order IDs in orders table

SELECT 
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;
GO


-- 7. Check duplicate customer IDs in customers table

SELECT 
    customer_id,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;
GO


-- 8. Check missing values in important order date columns

SELECT
    SUM(CASE WHEN order_purchase_timestamp IS NULL OR order_purchase_timestamp = '' THEN 1 ELSE 0 END) AS missing_purchase_timestamp,
    SUM(CASE WHEN order_approved_at IS NULL OR order_approved_at = '' THEN 1 ELSE 0 END) AS missing_approved_at,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL OR order_delivered_carrier_date = '' THEN 1 ELSE 0 END) AS missing_delivered_carrier_date,
    SUM(CASE WHEN order_delivered_customer_date IS NULL OR order_delivered_customer_date = '' THEN 1 ELSE 0 END) AS missing_delivered_customer_date,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL OR order_estimated_delivery_date = '' THEN 1 ELSE 0 END) AS missing_estimated_delivery_date
FROM orders;
GO


-- 9. Check if date columns can be converted to date/time format

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE 
            WHEN TRY_CONVERT(datetime2, order_purchase_timestamp) IS NULL 
                 AND order_purchase_timestamp IS NOT NULL 
                 AND order_purchase_timestamp <> '' 
            THEN 1 ELSE 0 
        END) AS invalid_purchase_timestamp,
    SUM(CASE 
            WHEN TRY_CONVERT(datetime2, order_approved_at) IS NULL 
                 AND order_approved_at IS NOT NULL 
                 AND order_approved_at <> '' 
            THEN 1 ELSE 0 
        END) AS invalid_approved_at,
    SUM(CASE 
            WHEN TRY_CONVERT(datetime2, order_delivered_customer_date) IS NULL 
                 AND order_delivered_customer_date IS NOT NULL 
                 AND order_delivered_customer_date <> '' 
            THEN 1 ELSE 0 
        END) AS invalid_delivered_customer_date
FROM orders;
GO


-- 10. Check if price and freight values can be converted to decimal numbers

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE 
            WHEN TRY_CAST(price AS decimal(18,2)) IS NULL 
                 AND price IS NOT NULL 
                 AND price <> '' 
            THEN 1 ELSE 0 
        END) AS invalid_price_values,
    SUM(CASE 
            WHEN TRY_CAST(freight_value AS decimal(18,2)) IS NULL 
                 AND freight_value IS NOT NULL 
                 AND freight_value <> '' 
            THEN 1 ELSE 0 
        END) AS invalid_freight_values
FROM order_items;
GO


-- 11. Check review score distribution

SELECT 
    review_score,
    COUNT(*) AS number_of_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;
GO