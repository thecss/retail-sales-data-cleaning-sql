/* ============================================================
   FILE NAME: 02_data_exploration.sql

   OBJECTIVE:
   1. Preview the raw sales records.
   2. Identify the total number of records in the dataset.
   3. Examine the table structure and column data types.
   ============================================================ */
   
-- Preview the first 10 records to understand the dataset
SELECT *
FROM sales_raw
LIMIT 10;

-- Identify the total number of records in the dataset
SELECT COUNT(*) AS total_records
FROM sales_raw;

-- Examine the table structure, including column names and data types
DESCRIBE sales_raw;