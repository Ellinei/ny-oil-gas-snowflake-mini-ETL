USE DATABASE PROD_DWH;
USE SCHEMA STAGE;

-- ========================
-- STAGE MONTHLY
-- ========================
CREATE OR REPLACE TABLE STG_NY_OIL_GAS_2024 AS
SELECT
  TRIM(API_WELLNO) AS api_wellno,
  TRIM(COUNTY) AS county,
  TRIM(COMPANY_NAME) AS company_name,
  TRIM(HOLE) AS hole,
  TRIM(SIDETRACK) AS sidetrack,
  TRIM(COMPLETION) AS completion,
  TRIM(WELL_TYPE) AS well_type,
  TRIM(FIELD_NAME) AS field_name,
  TRIM(WELL_STATUS) AS well_status,
  TRIM(WELL_NAME) AS well_name,
  TRIM(TOWN) AS town,
  TRIM(PROD_FORM) AS prod_form,
  TRY_TO_NUMBER(MONTH_PROD) AS month_prod,
  TRY_TO_NUMBER(GAS_PROD) AS gas_prod,
  TRY_TO_NUMBER(WATER_PROD) AS water_prod,
  TRY_TO_NUMBER(OIL_PROD) AS oil_prod
FROM PROD_DWH.RAW.RAW_NY_OIL_GAS_2024_VARCHAR;


-- ========================
-- STAGE DAILY
-- ========================
CREATE OR REPLACE TABLE STG_DAILY_PRODUCTION AS
SELECT
  TO_DATE(PRODUCTION_DATE, 'YYYY-MM-DD') AS production_date,
  TRIM(API_WELLNO) AS api_wellno,
  TRIM(COUNTY) AS county,
  TRIM(COMPANY_NAME) AS company_name,
  TRIM(HOLE) AS hole,
  TRIM(SIDETRACK) AS sidetrack,
  TRIM(COMPLETION) AS completion,
  TRIM(WELL_TYPE) AS well_type,
  TRIM(FIELD_NAME) AS field_name,
  TRIM(WELL_STATUS) AS well_status,
  TRIM(WELL_NAME) AS well_name,
  TRIM(TOWN) AS town,
  TRIM(PROD_FORM) AS prod_form,
  TRY_TO_NUMBER(OIL_BBL) AS oil_bbl,
  TRY_TO_NUMBER(GAS_MCF) AS gas_mcf,
  TRY_TO_NUMBER(WATER_BBL) AS water_bbl,
  TRY_TO_NUMBER(DOWNTIME_HOURS) AS downtime_hours,
  TRY_TO_NUMBER(CO2_TONNES) AS co2_tonnes
FROM PROD_DWH.RAW.RAW_DAILY_PRODUCTION_VARCHAR;