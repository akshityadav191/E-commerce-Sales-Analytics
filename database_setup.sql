-- ==========================================
-- E-COMMERCE SALES ANALYSIS PROJECT
-- Author: Akshit Yadav
-- Description: Database setup and cleaning
-- ==========================================

-- 1. Table Creation (Schema)
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(2)
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

-- 2. Data Cleaning & Master View
-- This view handles extra spaces (TRIM) and case sensitivity
CREATE OR REPLACE VIEW reporting_sales_data AS
SELECT 
    o.order_id,
    o.order_purchase_timestamp,
    LOWER(o.order_status) AS order_status,
    oi.price,
    oi.freight_value,
    p.product_category_name,
    c.customer_city,
    c.customer_state,
    (oi.price + oi.freight_value) AS total_order_value
FROM orders o
JOIN order_items oi ON TRIM(o.order_id) = TRIM(oi.order_id)
JOIN products p ON TRIM(oi.product_id) = TRIM(p.product_id)
JOIN customers c ON TRIM(o.customer_id) = TRIM(c.customer_id);

-- 3. Sample Business Query: Top 10 Categories by Revenue
SELECT 
    product_category_name, 
    SUM(price) as total_revenue
FROM reporting_sales_data
GROUP BY product_category_name
ORDER BY total_revenue DESC
LIMIT 10;
