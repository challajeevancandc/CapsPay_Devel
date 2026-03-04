"""Read and display the UAT Canada Report Excel structure and data."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pandas as pd

pd.set_option('display.max_columns', None)
pd.set_option('display.width', 300)
pd.set_option('display.max_colwidth', 50)
pd.set_option('display.float_format', '{:.2f}'.format)

EXCEL = Path(__file__).parent.parent / "UAT canada report_1.xlsx"  # place Excel in package root

xls = pd.ExcelFile(EXCEL)
print(f"Sheets: {xls.sheet_names}\n")

for sheet in xls.sheet_names:
    df = pd.read_excel(EXCEL, sheet_name=sheet,
                       keep_default_na=False, na_values=[''])
    print(f"=== Sheet: '{sheet}' ===")
    print(f"Shape: {df.shape}")
    print(f"Columns: {list(df.columns)}")
    print(f"Dtypes:\n{df.dtypes}")
    print(f"\nFirst 10 rows:")
    print(df.head(10).to_string(index=False))
    print(f"\nUnique values per column:")
    for col in df.columns:
        nuniq = df[col].nunique()
        if nuniq <= 20:
            print(f"  {col} ({nuniq}): {sorted(df[col].dropna().unique().tolist())}")
        else:
            print(f"  {col} ({nuniq} unique)")
    print("\n" + "=" * 120 + "\n")
