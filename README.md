# Nashville Housing Data Cleaning in MySQL

An end-to-end SQL data cleaning project transforming **56,636 rows** of raw Nashville property sales data into a structured, analysis-ready database using **MySQL** and **HeidiSQL**.

## Project Overview
Raw spreadsheets often break strict database rules due to currency symbols, inconsistent date strings, blank cells, and duplicate records. This project demonstrates a safe, reproducible SQL cleaning pipeline—from initial schema design and raw CSV ingestion to type enforcement and deduplication.

## How I Built It

### 1. Database Setup & Raw Ingestion
* Created a dedicated `housing_project` database in MySQL via HeidiSQL.
* Designed a 31-column `nashville_raw` table using flexible `VARCHAR` and `TEXT` types so messy formatting (such as `$` signs, commas, and slash dates) could import cleanly without dropping rows.
* Cloned the raw table into a `nashville_staging` table and added an `AUTO_INCREMENT` primary key (`clean_id`) to protect the original dataset while enabling row-level operations.

### 2. Deduplication (`ROW_NUMBER`)
* Used a Common Table Expression (CTE) with `ROW_NUMBER() OVER (PARTITION BY ...)` across core business keys (`ParcelID`, `PropertyAddress`, `SalePrice`, `SaleDate`, `LegalReference`) to identify exact duplicate entries.
* Safely removed **104 duplicate records**, leaving **56,532 unique property sales**.

### 3. Standardization & `NULL` Handling
* Unified inconsistent `Yes`/`No` flags (`Y`/`N` → `Yes`/`No`) across `SoldAsVacant` and `MultipleParcelsInvolvedinSale` using `CASE` statements.
* Trimmed leading/trailing whitespace and converted empty CSV strings (`''`) into true SQL `NULL` values using `NULLIF(TRIM(...), '')`.

### 4. Missing Data Imputation (Self-Join)
* Populated missing `PropertyAddress` fields by performing a self-join on matching `ParcelID` values, copying verified addresses from repeat sales of the same parcel.

### 5. Parsing & Schema Type Enforcement
* Parsed US slash-formatted dates (`M/D/YYYY`) into standard MySQL `YYYY-MM-DD` format using `STR_TO_DATE`.
* Stripped currency symbols (`$`) and thousand-separator commas from financial and measurement columns using nested `REPLACE` functions.
* Enforced proper schema constraints with `ALTER TABLE ... MODIFY COLUMN`, converting columns from `VARCHAR` to `DATE`, `DECIMAL(12,2)`, `DECIMAL(10,4)`, and `INT`.
* Dropped redundant spreadsheet index columns (`RowIndex1`, `Unnamed`) to leave a lean, production-ready table.

## Tools Used
* **Database:** MySQL 8.0
* **SQL Client:** HeidiSQL
* **Key SQL Concepts:** Window Functions (`ROW_NUMBER`), CTEs, Self-Joins, `CASE` Expressions, `STR_TO_DATE`, `NULLIF`, DDL Schema Alterations (`ALTER TABLE`)

## Files in This Repository
* `nashville_data_cleaning_queries.sql` — Complete, step-by-step SQL script used to create, clean, and transform the dataset.
* `nashville_housing_cleaned.sql` — Exported backup containing the final schema and 56,532 cleaned records.

