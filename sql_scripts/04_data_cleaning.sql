/* ============================================================
   FILE NAME: 04_data_cleaning.sql

   OBJECTIVE:
   Create a cleaned retail sales table by standardising
   data types, handling missing values and validating
   numerical and date fields.

   STEPS:
   1. Create the cleaned table.
   2. Insert and transform data from the raw table.
   3. Inspect the cleaned table structure.
   4. Investigate and recover missing price values.
   5. Validate missing numerical values.
   6. Validate transaction amounts.
   7. Compare raw and cleaned record counts.

   ============================================================ */


-- ============================================================
-- 1. CREATE THE CLEANED TABLE
-- ============================================================
-- Remove the existing cleaned table, if it exists,
-- before creating a fresh version
DROP TABLE IF EXISTS sales_cleaned;

-- Create the cleaned table with appropriate data types
CREATE TABLE sales_cleaned(
transaction_id  VARCHAR(50),
customer_id VARCHAR(50),
category VARCHAR(100),
item VARCHAR(100),
price_per_unit DECIMAL(10,2),
quantity INT,
total_spent DECIMAL(10,2),
payment_method VARCHAR(50),
location VARCHAR(50),
transaction_date DATE,
discount_applied BOOLEAN
);


-- ============================================================
-- 2. INSERT AND TRANSFORM DATA
-- ============================================================
-- Transfer records from the raw table into the cleaned table.
-- Trim unwanted spaces, convert data types and 
-- handle  missing or invalid values during the transformation.
INSERT INTO sales_cleaned(
transaction_id,
customer_id,
category,
item,
price_per_unit,
quantity,
total_spent,
payment_method,
location,
transaction_date,
discount_applied
)
SELECT 
	transaction_id,
	customer_id,
	category,
	NULLIF(TRIM(item),''),
	CAST(NULLIF(TRIM(price_per_unit),'') AS DECIMAL(10,2)),
	CAST(CAST(NULLIF(TRIM(quantity),'') AS DECIMAL(10,2)) AS SIGNED),
	CAST(NULLIF(TRIM(total_spent),'') AS DECIMAL(10,2)),
	payment_method,
	location,
	STR_TO_DATE(TRIM(transaction_date),'%Y-%m-%d'),
	CASE 
		WHEN LOWER(TRIM(discount_applied))='true' THEN 1
		WHEN LOWER(TRIM(discount_applied))='false' THEN 0
		ELSE NULL
	END
FROM sales_raw;


-- ============================================================
-- 3. INVESTIGATE MISSING PRICE VALUES
-- ============================================================
-- Identify records where price per unit is missing,but quantity and total spending are available.
-- These records may contain enough information to calculate the missing unit price.
SELECT price_per_unit,quantity,total_spent,ROUND(total_spent / quantity, 2) AS calculated_price
FROM sales_cleaned
WHERE price_per_unit IS NULL AND quantity IS NOT NULL AND total_spent IS NOT NULL AND quantity<>0;

-- Identify records where quantity is missing,but price per unit and total spending are available.
SELECT price_per_unit,quantity,total_spent,ROUND(total_spent / price_per_unit, 2) AS calculated_quantity
FROM sales_cleaned
WHERE quantity IS NULL AND price_per_unit IS NOT NULL AND total_spent IS NOT NULL AND price_per_unit<>0;

-- Identify records where total spending is missing,but price per unit and quantity are available.
SELECT price_per_unit,quantity,total_spent,ROUND(price_per_unit*quantity, 2) AS calculated_total_spent
FROM sales_cleaned
WHERE total_spent IS NULL AND price_per_unit IS NOT NULL AND quantity IS NOT NULL;

-- Count the number of records where price per unit is missing but  quantity and total spending are available.
SELECT COUNT(*) AS recoverable_missing_prices
FROM sales_cleaned
WHERE price_per_unit IS NULL
  AND quantity IS NOT NULL
  AND total_spent IS NOT NULL
  AND quantity <> 0;
  
  
-- ============================================================
-- 4. RECOVER MISSING PRICE VALUES
-- ============================================================
-- Disable safe update mode temporarily to allow the update.
SET SQL_SAFE_UPDATES = 0;

-- Calculate missing unit prices using total spending divided by quantity.
-- Round the calculated price to two decimal places.
-- Assumes total_spent represents price multiplied by quantity, without discounts or additional charges
UPDATE sales_cleaned
SET price_per_unit=ROUND(total_spent/quantity,2)
WHERE price_per_unit IS NULL AND quantity IS NOT NULL AND total_spent IS NOT NULL AND quantity<>0;

-- Restore safe update mode after completing the update.
SET SQL_SAFE_UPDATES = 1;

