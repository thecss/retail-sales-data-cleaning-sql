/* ============================================================
   FILE NAME: 01_database_setup.sql

   OBJECTIVE:
   1. Create and select the Retail Sales database.
   2. Create a raw table to store the imported sales data.
   3. Import the raw dataset from the CSV file.
   4. Inspect the imported records to verify the data load.
   ============================================================ */

-- Remove the existing database if it already exists
DROP DATABASE IF EXISTS retail_sales_db;

-- Create and select the project database
CREATE DATABASE retail_sales_db;
USE retail_sales_db;

-- Create a raw  table to store the original dataset
-- Import all columns as VARCHAR to preserve the raw values
-- before handling data type conversions during data cleaning
CREATE TABLE sales_raw (
transaction_id  VARCHAR(50),
customer_id VARCHAR(50),
category VARCHAR(100),
item VARCHAR(100),
price_per_unit VARCHAR(50),
quantity VARCHAR(50),
total_spent VARCHAR(50),
payment_method VARCHAR(50),
location VARCHAR(50),
transaction_date VARCHAR(50),
discount_applied VARCHAR(50)
);

-- Enable local file loading for CSV data import
SET GLOBAL local_infile=true;

-- Import the raw sales records from the CSV file
LOAD DATA LOCAL INFILE "C:/Users/workt/OneDrive/Documents/datasets/retail_sales_raw.csv"
INTO TABLE sales_raw
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Preview the imported records to verify the data load
SELECT *
FROM sales_raw
LIMIT 10;