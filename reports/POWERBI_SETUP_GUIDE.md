# Power BI Setup Guide — No Snowflake Required

Your Snowflake trial ended, but all the data is available as local CSV files under `data/star_schema/`.  
This guide walks you through connecting Power BI directly to those files and rebuilding the report.

---

## Star Schema Tables

| File | Rows | Description |
|------|------|-------------|
| `DIM_WELL.csv` | 10,255 | One row per unique well |
| `DIM_LOCATION.csv` | 188 | One row per county–town pair |
| `DIM_DATE.csv` | 366 | Every day of 2024 |
| `FACT_MONTHLY_PRODUCTION.csv` | 10,506 | Monthly oil/gas/water per well |
| `FACT_DAILY_PRODUCTION.csv` | 324,061 | Daily oil/gas/water/downtime/CO₂ per well |

---

## Step 1 — Import the CSV files

1. Open **Power BI Desktop**
2. Click **Home → Get Data → Text/CSV**
3. Import each file one by one from `data/star_schema/`:
   - `DIM_WELL.csv`
   - `DIM_LOCATION.csv`
   - `DIM_DATE.csv`
   - `FACT_MONTHLY_PRODUCTION.csv`
   - `FACT_DAILY_PRODUCTION.csv`
4. For each file, click **Transform Data** and confirm column types look correct (IDs as Whole Number, dates as Date, numerics as Decimal).
5. Click **Close & Apply**.

---

## Step 2 — Set up relationships (Model view)

Go to **Model view** (the diagram icon on the left sidebar) and create these relationships:

| From (Many side) | Key | To (One side) |
|------------------|-----|---------------|
| `FACT_MONTHLY_PRODUCTION[WELL_DIM_ID]` | → | `DIM_WELL[WELL_DIM_ID]` |
| `FACT_MONTHLY_PRODUCTION[LOCATION_DIM_ID]` | → | `DIM_LOCATION[LOCATION_DIM_ID]` |
| `FACT_DAILY_PRODUCTION[WELL_DIM_ID]` | → | `DIM_WELL[WELL_DIM_ID]` |
| `FACT_DAILY_PRODUCTION[LOCATION_DIM_ID]` | → | `DIM_LOCATION[LOCATION_DIM_ID]` |
| `FACT_DAILY_PRODUCTION[DATE_DIM_ID]` | → | `DIM_DATE[DATE_DIM_ID]` |

> All relationships are **Many-to-One**, **Single** direction, **Active**.

---

## Step 3 — Create DAX measures

In the **Data view**, select `FACT_MONTHLY_PRODUCTION` and add these measures  
(**Home → New Measure**):

```dax
Total Oil (BBL) =
SUM(FACT_MONTHLY_PRODUCTION[OIL_PROD])

Total Gas (MCF) =
SUM(FACT_MONTHLY_PRODUCTION[GAS_PROD])

Total Water (BBL) =
SUM(FACT_MONTHLY_PRODUCTION[WATER_PROD])

Active Wells =
DISTINCTCOUNT(FACT_MONTHLY_PRODUCTION[WELL_DIM_ID])

Active Counties =
DISTINCTCOUNT(DIM_LOCATION[COUNTY])
```

Add these to `FACT_DAILY_PRODUCTION`:

```dax
Daily Oil (BBL) =
SUM(FACT_DAILY_PRODUCTION[OIL_BBL])

Daily Gas (MCF) =
SUM(FACT_DAILY_PRODUCTION[GAS_MCF])

Total Downtime (Hrs) =
SUM(FACT_DAILY_PRODUCTION[DOWNTIME_HOURS])

Total CO2 (Tonnes) =
SUM(FACT_DAILY_PRODUCTION[CO2_TONNES])

Avg Daily Downtime =
AVERAGE(FACT_DAILY_PRODUCTION[DOWNTIME_HOURS])
```

---

## Step 4 — Build the report pages

### Page 1 — Production Overview
| Visual | Fields |
|--------|--------|
| Card × 3 | Total Oil (BBL), Total Gas (MCF), Total Water (BBL) |
| Card × 2 | Active Wells, Active Counties |
| Line chart | X: `DIM_DATE[MONTH_NAME]` · Y: Total Oil (BBL) |
| Line chart | X: `DIM_DATE[MONTH_NAME]` · Y: Total Gas (MCF) |
| Donut chart | Legend: well type · Values: Total Oil (BBL) |

### Page 2 — County Breakdown
| Visual | Fields |
|--------|--------|
| Bar chart | Axis: `DIM_LOCATION[COUNTY]` · Values: Total Oil (BBL) |
| Bar chart | Axis: `DIM_LOCATION[COUNTY]` · Values: Total Gas (MCF) |
| Table | County, Town, Total Oil, Total Gas, Total Water |

### Page 3 — Well Performance
| Visual | Fields |
|--------|--------|
| Bar chart (top N) | Axis: `DIM_WELL[WELL_NAME]` · Values: Total Oil (BBL) — filter Top 15 |
| Donut chart | Legend: `DIM_WELL[WELL_TYPE]` · Values: Total Gas (MCF) |
| Table | Operator Name, Total Oil, Total Gas, Active Wells |

### Page 4 — Daily Operations
| Visual | Fields |
|--------|--------|
| Card × 2 | Total Downtime (Hrs), Total CO2 (Tonnes) |
| Bar chart | Axis: `DIM_DATE[MONTH_NAME]` · Values: Total Downtime (Hrs) |
| Line chart | Axis: `DIM_DATE[FULL_DATE]` · Values: Daily Oil (BBL) |
| Bar chart | Axis: `DIM_LOCATION[COUNTY]` · Values: Total Downtime (Hrs) |

### Slicers (add to all pages)
- `DIM_LOCATION[COUNTY]`
- `DIM_WELL[WELL_TYPE]`
- `DIM_DATE[MONTH_NAME]`

---

## Step 5 — Save and update README

Once the report is working:

1. **File → Save As** → overwrite `reports/NY_OIL_GAS_2024.pbix`
2. In `README.md`, update the data source note:

```
> Note: The Power BI report connects to local CSV files in `data/star_schema/`
> (generated from the original Snowflake pipeline). To reconnect to Snowflake,
> update the data source in Power BI Desktop → Transform Data → Data Source Settings.
```

---

## Month name sort order fix

By default Power BI sorts months alphabetically (April, August…).  
Fix it by sorting `MONTH_NAME` by `MONTH` number:

1. In **Data view**, select `DIM_DATE[MONTH_NAME]`
2. **Column Tools → Sort by Column → MONTH**
