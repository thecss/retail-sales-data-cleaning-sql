
/* ============================================================
   FILE NAME: 05_data_validation.sql

   OBJECTIVE:
   Validate the cleaned retail sales table to ensure that
   the data is complete, consistent and suitable for analysis.

   STEPS:
   1. Compare raw and cleaned record counts.
   2.Inspect the cleaned table structure.
   3. Validate missing values.
   4. Identify duplicate transaction IDs.
   5. Examine distinct values in categorical columns.
   6. Identify zero and negative numerical values.
   7. Validate the relationship between price, quantity
      and total spending.
   ============================================================ */
   
-- ============================================================
-- 1. COMPARE RAW AND CLEANED RECORD COUNTS
-- ============================================================
-- Compare the number of records in the raw and cleaned tables.
-- Confirm that no records were unintentionally lost
-- during the cleaning and transformation process.

SELECT
    (SELECT COUNT(*) FROM sales_raw) AS raw_record_count,
    (SELECT COUNT(*) FROM sales_cleaned) AS cleaned_record_count;
    
    
   -- ============================================================
-- 2. INSPECT THE CLEANED TABLE STRUCTURE
-- ============================================================
-- Examine column names, data types and other table details

DESCRIBE sales_cleaned;

-- ============================================================
-- 3. VALIDATE MISSING VALUES
-- ============================================================
-- Count the remaining NULL values in each column.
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
FROM sales_cleaned;


-- ============================================================
-- 4. IDENTIFY DUPLICATE TRANSACTION IDs
-- ============================================================
-- Check whether any transaction IDs appear more than once.
-- Transaction IDs are expected to be unique in this dataset.

SELECT
    transaction_id,
    COUNT(*) AS duplicate_records
FROM sales_cleaned
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- ============================================================
-- 5. EXAMINE DISTINCT VALUES IN CATEGORICAL COLUMNS
-- ============================================================
-- Inspect unique values in categorical columns.
-- Look for inconsistent spellings, unexpected categories or inconsistent representations.

SELECT DISTINCT category
FROM sales_cleaned
ORDER BY category;

SELECT DISTINCT payment_method
FROM sales_cleaned
ORDER BY payment_method;

SELECT DISTINCT location
FROM sales_cleaned
ORDER BY location;

SELECT DISTINCT discount_applied
FROM sales_cleaned
ORDER BY discount_applied;

-- ============================================================
-- 6. IDENTIFY ZERO AND NEGATIVE NUMERICAL VALUES
-- ============================================================
-- Examine numerical columns for zero or negative values.

SELECT *
FROM sales_cleaned
WHERE price_per_unit <= 0
   OR quantity <= 0
   OR total_spent < 0;
   

-- ============================================================
-- 7. VALIDATE THE RELATIONSHIP BETWEEN PRICE, QUANTITY
--    AND TOTAL SPENDING
-- ============================================================
-- Compare total spending with the expected amount calculated
-- using price per unit multiplied by quantity.

SELECT
    transaction_id,
    price_per_unit,
    quantity,
    total_spent,
    ROUND(price_per_unit * quantity, 2) AS calculated_total
FROM sales_cleaned
WHERE price_per_unit IS NOT NULL
  AND quantity IS NOT NULL
  AND total_spent IS NOT NULL
  AND ROUND(total_spent, 2) <>
      ROUND(price_per_unit * quantity, 2);


