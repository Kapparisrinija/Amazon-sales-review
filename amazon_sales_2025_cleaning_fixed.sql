CREATE TABLE IF NOT EXISTS amazon_sales_cleaned (
    order_id VARCHAR(30) PRIMARY KEY,
    date DATE NOT NULL,
    product VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    quantity INT NOT NULL,
    total_sales DECIMAL(14,2) NOT NULL,
    customer_name VARCHAR(150) NOT NULL,
    customer_location VARCHAR(100) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL
);

-- Clean the data and insert into the new table
INSERT INTO amazon_sales_cleaned
(order_id, date, product, category, price, quantity, total_sales,
 customer_name, customer_location, payment_method, status)
SELECT DISTINCT
    TRIM(`Order ID`),
    STR_TO_DATE(TRIM(`Date`), '%d-%m-%y'),
    TRIM(`Product`),
    TRIM(`Category`),
    CAST(`Price` AS DECIMAL(12,2)),
    CAST(`Quantity` AS UNSIGNED),
    CAST(`Total Sales` AS DECIMAL(14,2)),
    TRIM(`Customer Name`),
    TRIM(`Customer Location`),
    TRIM(`Payment Method`),
    TRIM(`Status`)
FROM amazon_sales_staging
WHERE NULLIF(TRIM(`Order ID`), '') IS NOT NULL
  AND STR_TO_DATE(TRIM(`Date`), '%d-%m-%y') IS NOT NULL
  AND NULLIF(TRIM(`Product`), '') IS NOT NULL
  AND NULLIF(TRIM(`Category`), '') IS NOT NULL
  AND CAST(`Price` AS DECIMAL(12,2)) > 0
  AND CAST(`Quantity` AS UNSIGNED) > 0
  AND CAST(`Total Sales` AS DECIMAL(14,2)) > 0
  AND NULLIF(TRIM(`Customer Name`), '') IS NOT NULL
  AND NULLIF(TRIM(`Customer Location`), '') IS NOT NULL
  AND NULLIF(TRIM(`Payment Method`), '') IS NOT NULL
  AND NULLIF(TRIM(`Status`), '') IS NOT NULL
ON DUPLICATE KEY UPDATE order_id = amazon_sales_cleaned.order_id;

-- Check total sales
SELECT order_id, price, quantity, total_sales,
       price * quantity AS calculated_total
FROM amazon_sales_cleaned
WHERE total_sales <> price * quantity;

-- Quality checks
SELECT COUNT(*) AS cleaned_rows FROM amazon_sales_cleaned;
-- Duplicate order IDs
SELECT TRIM(`Order ID`) AS order_id, COUNT(*) AS occurrences
FROM amazon_sales_staging
GROUP BY TRIM(`Order ID`)
HAVING COUNT(*) > 1;
SELECT
    SUM(order_id IS NULL OR order_id = '') AS blank_order_ids,
    SUM(date IS NULL) AS missing_dates,
    SUM(product IS NULL OR product = '') AS blank_products,
    SUM(price <= 0) AS nonpositive_prices,
    SUM(quantity <= 0) AS nonpositive_quantities
FROM amazon_sales_cleaned;
