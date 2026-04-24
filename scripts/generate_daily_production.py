import pandas as pd
import numpy as np
import calendar
from pathlib import Path

# === CONFIG ===
YEAR = 2024
# Paths are relative to the project root; run this script from the root:
#   python scripts/generate_daily_production.py
ROOT = Path(__file__).resolve().parent.parent
INPUT_CSV  = ROOT / "data" / "ny_oil_gas_2024.csv"         # original monthly CSV
OUTPUT_CSV = ROOT / "data" / "ny_oil_gas_2024_daily.csv"   # generated daily CSV

# === 1. Read monthly CSV ===
df = pd.read_csv(INPUT_CSV)

# Rename columns just for convenience in Python
df = df.rename(columns={
    "API_WellNo": "api_wellno",
    "County": "county",
    "CoName": "company_name",
    "Hole": "hole",
    "SideTrck": "sidetrack",
    "Completion": "completion",
    "Well_Typ": "well_type",
    "Field": "field_name",
    "Wl_Status": "well_status",
    "Well_Nm": "well_name",
    "town": "town",
    "Prod Form": "prod_form",
    "MonthProd": "month_prod",
    "GasProd": "gas_prod",
    "WaterProd": "water_prod",
    "OilProd": "oil_prod",
})

rows = []

for _, row in df.iterrows():
    month = int(row["month_prod"])
    # skip weird rows
    if month < 1 or month > 12:
        continue

    days_in_month = calendar.monthrange(YEAR, month)[1]

    # daily values
    oil_daily   = row["oil_prod"]   / days_in_month if row["oil_prod"]   else 0
    gas_daily   = row["gas_prod"]   / days_in_month if row["gas_prod"]   else 0
    water_daily = row["water_prod"] / days_in_month if row["water_prod"] else 0

    for day in range(1, days_in_month + 1):
        date_str = f"{YEAR}-{month:02d}-{day:02d}"

        downtime_hours = np.random.randint(0, 5)  # 0–4 hours
        # crude CO2 approximation: 0.43 tCO2 per barrel, scaled down
        co2_tonnes = oil_daily * 0.43 / 1000.0

        rows.append({
            "production_date": date_str,
            "api_wellno": row["api_wellno"],
            "county": row["county"],
            "company_name": row["company_name"],
            "hole": row["hole"],
            "sidetrack": row["sidetrack"],
            "completion": row["completion"],
            "well_type": row["well_type"],
            "field_name": row["field_name"],
            "well_status": row["well_status"],
            "well_name": row["well_name"],
            "town": row["town"],
            "prod_form": row["prod_form"],
            "oil_bbl": oil_daily,
            "gas_mcf": gas_daily,
            "water_bbl": water_daily,
            "downtime_hours": downtime_hours,
            "co2_tonnes": co2_tonnes,
        })

daily_df = pd.DataFrame(rows)

daily_df.to_csv(OUTPUT_CSV, index=False)
print(f"Written {len(daily_df):,} rows to {OUTPUT_CSV}")