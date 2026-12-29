markdown
# Nashville Housing Data Cleaning in MySQL

I cleaned **56,636 raw Nashville property sales records** using **MySQL** and **HeidiSQL** (`ROW_NUMBER()`, CTEs, self-joins, `CASE`, `STR_TO_DATE`), transforming a messy CSV export into a structured, deduplicated database of **56,532 analysis-ready records**.

---

## Key Cleaning Steps & Transformations

### 1. Safe Staging & Schema Setup (`housing_project`)
Raw CSV exports often break strict database imports due to `$` currency signs, commas, and slash-formatted dates. To prevent dropped rows:

- **Flexible raw ingestion:** Created a 31-column `nashville_raw` table using `VARCHAR` and `TEXT` types so every messy string imported cleanly.
- **Protected staging copy:** Cloned the raw data into `nashville_staging` with an `AUTO_INCREMENT` primary key (`clean_id`) to keep the original records untouched while enabling row-level updates.

### 2. Deduplication with `ROW_NUMBER()`
Using a Common Table Expression (CTE) with `ROW_NUMBER() OVER (PARTITION BY ...)` across core property details (`ParcelID`, `PropertyAddress`, `SalePrice`, `SaleDate`, `LegalReference`) flagged exact duplicate entries—safely removing **104 duplicate rows** and leaving **56,532 unique property sales**.

### 3. Standardizing Text & Handling `NULL` Values
Inconsistent labels and blank CSV cells can distort aggregations if left uncleaned:

- **Uniform flags:** Standardized `Y`/`N` entries to `Yes`/`No` across `SoldAsVacant` and `MultipleParcelsInvolvedinSale` using `CASE` expressions.
- **True SQL `NULL`s:** Trimmed extra whitespace and converted empty strings (`''`) into real `NULL` values using `NULLIF(TRIM(...), '')`.

### 4. Imputing Missing Addresses via Self-Join
Populated missing `PropertyAddress` fields by running a self-join on matching `ParcelID` values, copying verified addresses from other recorded sales of the exact same parcel.

### 5. Date Parsing, Type Enforcement & Cleanup
Converted text fields into strict database types so the table was ready for downstream SQL and Python analysis:

- **Standardized dates:** Parsed US slash dates (`M/D/YYYY`) into proper `DATE` values using `STR_TO_DATE`.
- **Numeric casting:** Stripped `$` symbols and thousand-separator commas with `REPLACE`, then enforced `DECIMAL(12,2)`, `DECIMAL(10,4)`, and `INT` constraints via `ALTER TABLE`.
- **Schema cleanup:** Dropped leftover spreadsheet index columns (`RowIndex1`, `Unnamed`) to leave a clean, production-ready table.

---

## Tools & Technologies Used
- **Database:** MySQL 8.0 (`housing_project` database)
- **SQL Client:** HeidiSQL
- **SQL Techniques:** Window Functions (`ROW_NUMBER`), CTEs, Self-Joins, `CASE` Expressions, `STR_TO_DATE`, `NULLIF`, DDL (`ALTER TABLE`)

## Repository Structure
- `nashville_data_cleaning_queries.sql` – Complete, step-by-step SQL script used to create, clean, and transform the dataset.
- `nashville_housing_cleaned.sql` – Exported database backup containing the final schema and 56,532 cleaned records.
- `README.md` – Project overview, cleaning pipeline, and SQL methodology.
