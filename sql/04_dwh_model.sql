USE DATABASE PROD_DWH;
USE SCHEMA DWH;

-- ========================
-- DIM_WELL
-- ========================
CREATE OR REPLACE TABLE DIM_WELL AS
SELECT
  ROW_NUMBER() OVER (ORDER BY api_wellno) AS WELL_DIM_ID,
  api_wellno    AS WELL_KEY,
  well_name,
  well_type,
  company_name  AS operator_name,
  field_name,
  well_status
FROM (
  SELECT DISTINCT
    api_wellno,
    well_name,
    well_type,
    company_name,
    field_name,
    well_status
  FROM PROD_DWH.STAGE.STG_NY_OIL_GAS_2024
  WHERE api_wellno IS NOT NULL
);


-- ========================
-- DIM_LOCATION
-- ========================
CREATE OR REPLACE TABLE DIM_LOCATION AS
SELECT
  ROW_NUMBER() OVER (ORDER BY county, town) AS LOCATION_DIM_ID,
  CONCAT(county, '-', town) AS LOCATION_KEY,
  county,
  town
FROM (
  SELECT DISTINCT county, town
  FROM PROD_DWH.STAGE.STG_NY_OIL_GAS_2024
);


-- ========================
-- DIM_DATE
-- ========================
CREATE OR REPLACE TABLE DIM_DATE AS
SELECT
  ROW_NUMBER() OVER (ORDER BY FULL_DATE) AS DATE_DIM_ID,
  FULL_DATE,
  YEAR(FULL_DATE)                        AS YEAR,
  MONTH(FULL_DATE)                       AS MONTH,
  DAY(FULL_DATE)                         AS DAY,
  DAYOFWEEK(FULL_DATE)                   AS DAY_OF_WEEK,
  QUARTER(FULL_DATE)                     AS QUARTER
FROM (
  SELECT DATEADD(day, SEQ4(), '2024-01-01') AS FULL_DATE
  FROM TABLE(GENERATOR(ROWCOUNT => 366))
);


-- ========================
-- FACT_MONTHLY_PRODUCTION
-- ========================
CREATE OR REPLACE TABLE FACT_MONTHLY_PRODUCTION AS
SELECT
  dw.WELL_DIM_ID,
  dl.LOCATION_DIM_ID,
  s.month_prod,
  s.oil_prod,
  s.gas_prod,
  s.water_prod
FROM PROD_DWH.STAGE.STG_NY_OIL_GAS_2024 s
JOIN DWH.DIM_WELL dw
  ON dw.WELL_KEY = s.api_wellno
JOIN DWH.DIM_LOCATION dl
  ON dl.LOCATION_KEY = CONCAT(s.county, '-', s.town);


-- ========================
-- FACT_DAILY_PRODUCTION
-- ========================
CREATE OR REPLACE TABLE FACT_DAILY_PRODUCTION AS
SELECT
  dw.WELL_DIM_ID,
  dl.LOCATION_DIM_ID,
  dd.DATE_DIM_ID,
  s.production_date,
  s.oil_bbl,
  s.gas_mcf,
  s.water_bbl,
  s.downtime_hours,
  s.co2_tonnes
FROM PROD_DWH.STAGE.STG_DAILY_PRODUCTION s
JOIN DWH.DIM_WELL dw
  ON dw.WELL_KEY = s.api_wellno
JOIN DWH.DIM_LOCATION dl
  ON dl.LOCATION_KEY = CONCAT(s.county, '-', s.town)
JOIN DWH.DIM_DATE dd
  ON dd.FULL_DATE = s.production_date;