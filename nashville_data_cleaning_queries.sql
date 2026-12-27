/* ============================================================================
   NASHVILLE HOUSING DATA CLEANING IN MYSQL
   Dataset: 56,636 raw rows -> 56,532 cleaned rows
   ============================================================================ */

CREATE DATABASE IF NOT EXISTS housing_project;
USE housing_project;

-- ----------------------------------------------------------------------------
-- 1. CREATE RAW TABLE & STAGING COPY
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS nashville_raw;

CREATE TABLE nashville_raw (
    RowIndex1 VARCHAR(50),
    Unnamed VARCHAR(50),
    ParcelID VARCHAR(50),
    LandUse VARCHAR(50),
    PropertyAddress VARCHAR(255),
    SuiteCondo VARCHAR(50),
    PropertyCity VARCHAR(50),
    SaleDate VARCHAR(50),
    SalePrice VARCHAR(50),
    LegalReference VARCHAR(50),
    SoldAsVacant VARCHAR(50),
    MultipleParcelsInvolvedinSale VARCHAR(50),
    OwnerName TEXT,
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    Acreage VARCHAR(50),
    TaxDistrict VARCHAR(50),
    Neighborhood VARCHAR(50),
    image VARCHAR(50),
    LandValue VARCHAR(50),
    BuildingValue VARCHAR(50),
    TotalValue VARCHAR(50),
    FinishedArea VARCHAR(50),
    FoundationType VARCHAR(50),
    YearBuilt VARCHAR(50),
    ExteriorWall VARCHAR(50),
    Grade VARCHAR(50),
    Bedrooms VARCHAR(50),
    FullBath VARCHAR(50),
    HalfBath VARCHAR(50)
);

-- Create working staging table and add unique primary key
DROP TABLE IF EXISTS nashville_staging;
CREATE TABLE nashville_staging LIKE nashville_raw;
INSERT INTO nashville_staging SELECT * FROM nashville_raw;

ALTER TABLE nashville_staging
ADD COLUMN clean_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- ----------------------------------------------------------------------------
-- 2. IDENTIFY & REMOVE DUPLICATE ROWS (104 duplicates removed)
-- ----------------------------------------------------------------------------
DELETE FROM nashville_staging
WHERE clean_id IN (
    SELECT clean_id FROM (
        SELECT 
            clean_id,
            ROW_NUMBER() OVER(
                PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
                ORDER BY clean_id
            ) AS row_num
        FROM nashville_staging
    ) AS dup_check
    WHERE row_num > 1
);


-- ----------------------------------------------------------------------------
-- 3. STANDARDIZE YES/NO FLAGS & CONVERT EMPTY STRINGS TO NULL
-- ----------------------------------------------------------------------------
UPDATE nashville_staging
SET 
    SoldAsVacant = CASE 
        WHEN TRIM(SoldAsVacant) = 'Y' THEN 'Yes'
        WHEN TRIM(SoldAsVacant) = 'N' THEN 'No'
        ELSE NULLIF(TRIM(SoldAsVacant), '')
    END,
    MultipleParcelsInvolvedinSale = CASE 
        WHEN TRIM(MultipleParcelsInvolvedinSale) = 'Y' THEN 'Yes'
        WHEN TRIM(MultipleParcelsInvolvedinSale) = 'N' THEN 'No'
        ELSE NULLIF(TRIM(MultipleParcelsInvolvedinSale), '')
    END,
    PropertyAddress = NULLIF(TRIM(PropertyAddress), ''),
    SuiteCondo = NULLIF(TRIM(SuiteCondo), ''),
    PropertyCity = NULLIF(TRIM(PropertyCity), ''),
    OwnerName = NULLIF(TRIM(OwnerName), ''),
    Address = NULLIF(TRIM(Address), ''),
    City = NULLIF(TRIM(City), ''),
    State = NULLIF(TRIM(State), ''),
    TaxDistrict = NULLIF(TRIM(TaxDistrict), ''),
    Neighborhood = NULLIF(TRIM(Neighborhood), ''),
    image = NULLIF(TRIM(image), ''),
    FoundationType = NULLIF(TRIM(FoundationType), ''),
    ExteriorWall = NULLIF(TRIM(ExteriorWall), ''),
    Grade = NULLIF(TRIM(Grade), '');


-- ----------------------------------------------------------------------------
-- 4. POPULATE MISSING PROPERTY ADDRESSES VIA SELF-JOIN
-- ----------------------------------------------------------------------------
UPDATE nashville_staging a
JOIN nashville_staging b
    ON a.ParcelID = b.ParcelID
    AND a.clean_id <> b.clean_id
SET a.PropertyAddress = b.PropertyAddress
WHERE a.PropertyAddress IS NULL
  AND b.PropertyAddress IS NOT NULL;


-- ----------------------------------------------------------------------------
-- 5. PARSE DATES, CLEAN NUMERIC STRINGS & ENFORCE SCHEMA DATA TYPES
-- ----------------------------------------------------------------------------
UPDATE nashville_staging
SET SaleDate = STR_TO_DATE(TRIM(SaleDate), '%c/%e/%Y')
WHERE SaleDate IS NOT NULL AND TRIM(SaleDate) <> '';

UPDATE nashville_staging
SET 
    SalePrice = NULLIF(REPLACE(REPLACE(TRIM(SalePrice), '$', ''), ',', ''), ''),
    Acreage = NULLIF(TRIM(Acreage), ''),
    LandValue = NULLIF(REPLACE(TRIM(LandValue), ',', ''), ''),
    BuildingValue = NULLIF(REPLACE(TRIM(BuildingValue), ',', ''), ''),
    TotalValue = NULLIF(REPLACE(TRIM(TotalValue), ',', ''), ''),
    FinishedArea = NULLIF(REPLACE(TRIM(FinishedArea), ',', ''), ''),
    YearBuilt = NULLIF(TRIM(YearBuilt), ''),
    Bedrooms = NULLIF(TRIM(Bedrooms), ''),
    FullBath = NULLIF(TRIM(FullBath), ''),
    HalfBath = NULLIF(TRIM(HalfBath), '');

ALTER TABLE nashville_staging
MODIFY COLUMN SaleDate DATE,
MODIFY COLUMN SalePrice DECIMAL(12, 2),
MODIFY COLUMN Acreage DECIMAL(10, 4),
MODIFY COLUMN LandValue INT,
MODIFY COLUMN BuildingValue INT,
MODIFY COLUMN TotalValue INT,
MODIFY COLUMN FinishedArea DECIMAL(10, 2),
MODIFY COLUMN YearBuilt INT,
MODIFY COLUMN Bedrooms INT,
MODIFY COLUMN FullBath INT,
MODIFY COLUMN HalfBath INT;


-- ----------------------------------------------------------------------------
-- 6. DROP REDUNDANT INDEX COLUMNS & VERIFY FINAL TABLE
-- ----------------------------------------------------------------------------
ALTER TABLE nashville_staging
DROP COLUMN RowIndex1,
DROP COLUMN Unnamed;

SELECT COUNT(*) AS final_row_count FROM nashville_staging;
SELECT * FROM nashville_staging LIMIT 20;
