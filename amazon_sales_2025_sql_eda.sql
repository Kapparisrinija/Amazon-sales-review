 Confirm database, tables, and columns
SELECT DATABASE() AS selected_database;
SHOW TABLES;
DESCRIBE amazon_sales_cleaned;

Basic dataset overview
-- Number of rows (records)
SELECT COUNT(*) AS total_records
FROM amazon_sales_cleaned;

-- Number of unique order IDs
SELECT COUNT(DISTINCT order_id) AS unique_orders
FROM amazon_sales_cleaned;

-- Number of unique products, categories, and customers
SELECT
    COUNT(DISTINCT product) AS unique_products,
    COUNT(DISTINCT category) AS unique_categories,
    COUNT(DISTINCT customer_name) AS unique_customers
FROM amazon_sales_cleaned;

-- View a small sample of the cleaned data
SELECT *
FROM amazon_sales_cleaned
LIMIT 10;

 Overall sales KPIs (key performance indicators)
SELECT
    COUNT(*) AS total_order_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(total_sales), 2) AS total_revenue,
    ROUND(AVG(total_sales), 2) AS average_order_value,
    ROUND(AVG(price), 2) AS average_unit_price,
    MAX(total_sales) AS highest_order_value,
    MIN(total_sales) AS lowest_order_value
FROM amazon_sales_cleaned;

 Product performance
-- Products ranked by revenue (highest first)
SELECT
    product,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT order_id) AS number_of_orders,
    ROUND(SUM(total_sales), 2) AS total_revenue
FROM amazon_sales_cleaned
GROUP BY product
ORDER BY total_revenue DESC;

-- Products ranked by quantity sold (highest first)
SELECT
    product,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_sales), 2) AS total_revenue
FROM amazon_sales_cleaned
GROUP BY product
ORDER BY units_sold DESC;

Category performance
SELECT
    category,
    COUNT(DISTINCT order_id) AS number_of_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_sales), 2) AS category_revenue,
    ROUND(100.0 * SUM(total_sales) /
          NULLIF((SELECT SUM(total_sales) FROM amazon_sales_cleaned), 0), 2)
          AS revenue_percentage
FROM amazon_sales_cleaned
GROUP BY category
ORDER BY category_revenue DESC;

Monthly sales trend
SELECT
    DATE_FORMAT(date, '%Y-%m') AS sales_month,
    COUNT(DISTINCT order_id) AS number_of_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_sales), 2) AS monthly_revenue
FROM amazon_sales_cleaned
GROUP BY DATE_FORMAT(date, '%Y-%m')
ORDER BY sales_month;

-- Yearly summary (useful if the table later contains multiple years)
SELECT
    YEAR(date) AS sales_year,
    COUNT(DISTINCT order_id) AS number_of_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_sales), 2) AS yearly_revenue
FROM amazon_sales_cleaned
GROUP BY YEAR(date)
ORDER BY sales_year;

Order status analysis
SELECT
    status,
    COUNT(*) AS order_records,
    ROUND(100.0 * COUNT(*) /
          NULLIF((SELECT COUNT(*) FROM amazon_sales_cleaned), 0), 2)
          AS percentage_of_records,
    ROUND(SUM(total_sales), 2) AS recorded_sales_value
FROM amazon_sales_cleaned
GROUP BY status
ORDER BY order_records DESC;

Customer location analysis
SELECT
    customer_location,
    COUNT(DISTINCT order_id) AS number_of_orders,
    COUNT(DISTINCT customer_name) AS unique_customers,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_sales), 2) AS total_revenue
FROM amazon_sales_cleaned
GROUP BY customer_location
ORDER BY total_revenue DESC;

 Payment method analysis
SELECT
    payment_method,
    COUNT(DISTINCT order_id) AS number_of_orders,
    ROUND(SUM(total_sales), 2) AS total_revenue,
    ROUND(AVG(total_sales), 2) AS average_order_value
FROM amazon_sales_cleaned
GROUP BY payment_method
ORDER BY number_of_orders DESC;

Customer purchase analysis
-- Customers with the highest recorded sales value
SELECT
    customer_name,
    COUNT(DISTINCT order_id) AS number_of_orders,
    SUM(quantity) AS units_purchased,
    ROUND(SUM(total_sales), 2) AS customer_total_spend
FROM amazon_sales_cleaned
GROUP BY customer_name
ORDER BY customer_total_spend DESC
LIMIT 10;

-- Customers who placed more than one order
SELECT
    customer_name,
    COUNT(DISTINCT order_id) AS number_of_orders,
    ROUND(SUM(total_sales), 2) AS customer_total_spend
FROM amazon_sales_cleaned
GROUP BY customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY number_of_orders DESC, customer_total_spend DESC;

-- SECTION 10: Price and order-value ranges
SELECT
    CASE
        WHEN total_sales < 100 THEN 'Below 100'
        WHEN total_sales < 300 THEN '100 to 299.99'
        WHEN total_sales < 500 THEN '300 to 499.99'
        ELSE '500 and above'
    END AS order_value_range,
    COUNT(*) AS number_of_orders,
    ROUND(SUM(total_sales), 2) AS revenue_in_range
FROM amazon_sales_cleaned
GROUP BY order_value_range
ORDER BY MIN(total_sales);

-- SECTION 11: Data validation checks
-- Check whether total_sales equals price multiplied by quantity.
-- Review returned rows; do not automatically change them.
SELECT
    order_id,
    price,
    quantity,
    total_sales,
    ROUND(price * quantity, 2) AS calculated_total
FROM amazon_sales_cleaned
WHERE ABS(total_sales - (price * quantity)) > 0.01;

-- Check for duplicate order IDs
SELECT order_id, COUNT(*) AS occurrences
FROM amazon_sales_cleaned
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check for missing values in important columns
SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(date IS NULL) AS missing_dates,
    SUM(product IS NULL OR TRIM(product) = '') AS missing_products,
    SUM(category IS NULL OR TRIM(category) = '') AS missing_categories,
    SUM(price IS NULL) AS missing_prices,
    SUM(quantity IS NULL) AS missing_quantities,
    SUM(total_sales IS NULL) AS missing_total_sales,
    SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_names,
    SUM(customer_location IS NULL OR TRIM(customer_location) = '') AS missing_locations,
    SUM(payment_method IS NULL OR TRIM(payment_method) = '') AS missing_payment_methods,
    SUM(status IS NULL OR TRIM(status) = '') AS missing_statuses
FROM amazon_sales_cleaned;

-- =============================================================
-- END OF EDA SCRIPT
-- Tip: Save important result grids or export them for your report.
-- Do not write conclusions until you have checked the actual results.
-- =============================================================IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(date IS NULL) AS missing_dates,
    SUM(product IS NULL OR TRIM(product) = '') AS missing_products,
    SUM(category IS NULL OR TRIM(category) = '') AS missing_categories,
    SUM(price IS NULL) AS missing_prices,
    SUM(quantity IS NULL) AS missing_quantities,
    SUM(total_sales IS NULL) AS missing_total_sales,
    SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_names,
    SUM(customer_location IS NULL OR TRIM(customer_location) = '') AS missing_locations,
    SUM(payment_method IS NULL OR TRIM(payment_method) = '') AS missing_payment_methods,
    SUM(status IS NULL OR TRIM(status) = '') AS missing_statuses
FROM amazon_sales_cleaned;

-- =============================================================
-- END OF EDA SCRIPT
-- Tip: Save important result grids or export them for your report.
-- D