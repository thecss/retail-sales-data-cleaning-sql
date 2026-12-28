# Retail Sales - Data Cleaning (SQL) 
Transformed 12,575 raw retail transactions into a cleaned and validated dataset, recovering 609 missing unit prices and preserving all original records

## Business Problem

Everyday Market is a fictional retail company selling products online and through physical stores.

Management wants to analyse sales performance, product trends and customer purchasing patterns to make better business decisions.
However, the existing sales data contains missing values and data quality issues.

The company needs clean, reliable data before conducting meaningful analysis.

<br>

## Objective

Prepare Everyday Market's sales data for reliable business analysis by identifying and addressing data quality issues, handling missing values and ensuring data consistency.

<br>

## Dataset Overview

* Source: [Retail Store Sales: Dirty for Data Cleaning](https://www.kaggle.com/datasets/ahmedmohamed2003/retail-store-sales-dirty-for-data-cleaning) 
* Total Records: 12,575 
* Total Columns: 11 
* File Format: CSV 

**Important Columns** : `transaction_id`,`customer_id`,`category`,`price_per_unit`,`transaction_date`,`discount_applied`

<br>

## Key Findings

The initial assessment of 12,575 records revealed the following:

<table>
  <thead>
    <tr>
      <th>Data Quality Check</th>
      <th>Finding</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Missing values</td>
      <td>Found in 5 columns</td>
    </tr>
    <tr>
      <td>Duplicate transaction IDs</td>
      <td>None found</td>
    </tr>
    <tr>
      <td>Inconsistent categorical values</td>
      <td>None found</td>
    </tr>
    <tr>
      <td>Invalid numerical values</td>
      <td>None found</td>
    </tr>
    <tr>
      <td>Invalid transaction dates</td>
      <td>None found</td>
    </tr>
    <tr>
      <td>Transaction amount mismatches</td>
      <td>None found</td>
    </tr>
  </tbody>
</table>


**Key observation:** Missing values were stored as empty strings rather than SQL `NULL` values, meaning a standard NULL check alone would not have identified them.
