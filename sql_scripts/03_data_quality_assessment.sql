/* ============================================================
   FILE NAME: 03_data_quality_assessment.sql

   OBJECTIVE:
   Assess the quality, consistency and validity of the raw
   retail sales data before cleaning.

   CHECKS:
   1. Identify missing values across all columns.
   2. Identify duplicate transaction IDs.
   3. Examine distinct values in categorical columns.
   4. Validate numerical data formats.
   5. Identify zero and negative numerical values.
   6. Validate the relationship between price, quantity
      and total spent.
   7. Check quantity values for unexpected decimal values.
   8. Validate transaction dates and examine the date range.
   ============================================================ */


-- ============================================================
-- 1. MISSING VALUE ASSESSMENT
-- ============================================================
-- Identify SQL NULL values across all columns
SELECT COUNT(*) AS total_records,
COUNT(*) - COUNT(transaction_id) AS missing_transaction_id,
COUNT(*) - COUNT(customer_id) AS missing_customer_id,
COUNT(*) - COUNT(category) AS missing_category,
COUNT(*) - COUNT(item) AS missing_item,
COUNT(*) - COUNT(price_per_unit) AS missing_price_per_unit,
COUNT(*) - COUNT(quantity) AS missing_quantity,
COUNT(*) - COUNT(total_spent) AS missing_total_spent,
COUNT(*) - COUNT(payment_method) AS missing_payment_method,
COUNT(*) - COUNT(location) AS missing_location,
COUNT(*) - COUNT(transaction_date) AS missing_transaction_date,
COUNT(*) - COUNT(discount_applied) AS missing_discount_applied
FROM sales_raw;

-- Identify empty or whitespace-only values across all columns
SELECT 
SUM(TRIM(transaction_id)='') AS missing_transaction_id,
SUM(TRIM(customer_id)='') AS missing_customer_id,
SUM(TRIM(category)='') AS missing_category,
SUM(TRIM(item)='') AS missing_item,
SUM(TRIM(price_per_unit)='') AS missing_price_per_unit,
SUM(TRIM(quantity)='') AS missing_quantity,
SUM(TRIM(total_spent)='') AS missing_total_spent,
SUM(TRIM(payment_method)='') AS missing_payment_method,
SUM(TRIM(location)='') AS missing_location,
SUM(TRIM(transaction_date)='') AS missing_transaction_date,
SUM(TRIM(discount_applied)='') AS missing_discount_applied
FROM sales_raw;

-- Identify text placeholders representing missing values
SELECT 
SUM(LOWER(TRIM(transaction_id)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_transaction_id,
SUM(LOWER(TRIM(customer_id)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_customer_id,
SUM(LOWER(TRIM(category)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_category,
SUM(LOWER(TRIM(item)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_item,
SUM(LOWER(TRIM(price_per_unit)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_price_per_unit,
SUM(LOWER(TRIM(quantity)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_quantity,
SUM(LOWER(TRIM(total_spent)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_total_spent,
SUM(LOWER(TRIM(payment_method)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_payment_method,
SUM(LOWER(TRIM(location)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_location,
SUM(LOWER(TRIM(transaction_date)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_transaction_date,
SUM(LOWER(TRIM(discount_applied)) IN ('null','missing','none', 'n/a', 'na', 'unknown')) AS missing_discount_applied
FROM sales_raw;


-- ============================================================
-- 2. DUPLICATE TRANSACTION ID ASSESSMENT
-- ============================================================
-- Identify transaction IDs appearing more than once
SELECT transaction_id,COUNT(*) AS duplicate_records
FROM sales_raw
GROUP BY transaction_id
HAVING COUNT(*)>1;


-- ============================================================
-- 3. CATEGORICAL VALUE ASSESSMENT
-- ============================================================
-- Examine distinct product categories
SELECT DISTINCT category
FROM sales_raw
ORDER BY category;

-- Examine distinct item names within each category
SELECT DISTINCT
    category,
    item
FROM sales_raw
ORDER BY category, item;

-- Examine distinct payment methods
SELECT DISTINCT payment_method
FROM sales_raw
ORDER BY payment_method;

-- Examine distinct store locations
SELECT DISTINCT location
FROM sales_raw
ORDER BY location;

-- Examine distinct discount values
SELECT DISTINCT discount_applied
FROM sales_raw
ORDER BY discount_applied;


-- ============================================================
-- 4. NUMERICAL FORMAT VALIDATION
-- ============================================================

-- Identify price values containing non-numeric characters
SELECT price_per_unit
FROM sales_raw
WHERE TRIM(price_per_unit) <> '' AND TRIM(price_per_unit) NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';

-- Identify quantity values containing non-numeric characters
SELECT quantity
FROM sales_raw
WHERE TRIM(quantity) <> '' AND TRIM(quantity) NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';

-- Identify total spending values containing non-numeric characters
SELECT total_spent
FROM sales_raw
WHERE TRIM(total_spent) <> '' AND TRIM(total_spent) NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';


-- ============================================================
-- 5. NUMERICAL VALUE ASSESSMENT
-- ============================================================
-- Identify zero and negative price values
SELECT price_per_unit,COUNT(*) AS total_occurences
FROM sales_raw
WHERE TRIM(price_per_unit) <> '' AND CAST(TRIM(price_per_unit) AS DECIMAL(10,2))<=0
GROUP BY price_per_unit;

-- Identify zero and negative quantity values
SELECT quantity,COUNT(*) AS total_occurences
FROM sales_raw
WHERE TRIM(quantity) <> '' AND CAST(TRIM(quantity) AS DECIMAL(10,2))<=0
GROUP BY quantity;

-- Identify zero and negative total spending values
SELECT total_spent,COUNT(*) AS total_occurences
FROM sales_raw
WHERE TRIM(total_spent) <> '' AND CAST(TRIM(total_spent) AS DECIMAL(10,2))<=0
GROUP BY total_spent;


-- ============================================================
-- 6. TRANSACTION AMOUNT VALIDATION
-- ============================================================

-- Compare recorded total spending with the calculated amount
-- to identify discrepancies between price, quantity and total
SELECT transaction_id,price_per_unit,quantity,total_spent, 
CAST(TRIM(price_per_unit) AS DECIMAL(10,2)) *CAST(TRIM(quantity) AS DECIMAL(10,2)) AS calculated_total
FROM sales_raw
WHERE  TRIM(price_per_unit) <> '' AND 
TRIM(quantity) <> '' AND 
TRIM(total_spent) <> '' AND 
CAST(TRIM(total_spent) AS DECIMAL(10,2)) <> CAST(TRIM(price_per_unit) AS DECIMAL(10,2))*CAST(TRIM(quantity) AS DECIMAL(10,2));


-- ============================================================
-- 7. QUANTITY FORMAT VALIDATION
-- ============================================================
-- Identify quantity values containing decimal places
SELECT DISTINCT quantity
FROM sales_raw
WHERE TRIM(quantity) <> ''
  AND CAST(TRIM(quantity) AS DECIMAL(10,2))
      <> FLOOR(CAST(TRIM(quantity) AS DECIMAL(10,2)));


-- ============================================================
-- 8. DATE VALIDATION
-- ============================================================
-- Identify transaction dates that cannot be converted
-- into the expected YYYY-MM-DD date format
SELECT transaction_date
FROM sales_raw
WHERE TRIM(transaction_date)<>'' AND STR_TO_DATE(TRIM(transaction_date), '%Y-%m-%d') IS NULL;

-- Identify transactions dated after the current date
SELECT transaction_date, COUNT(*) AS occurrences
FROM sales_raw
WHERE TRIM(transaction_date) <> '' AND STR_TO_DATE(TRIM(transaction_date), '%Y-%m-%d') > CURDATE()
GROUP BY transaction_date;

-- Examine the earliest and latest valid transaction dates
SELECT MIN(STR_TO_DATE(TRIM(transaction_date), '%Y-%m-%d')) AS earliest_date,
MAX(STR_TO_DATE(TRIM(transaction_date), '%Y-%m-%d')) AS latest_date
FROM sales_raw
WHERE TRIM(transaction_date)<>'';

