"""Read and display the UAT Canada Report Excel file structure and data."""
import sys
import pandas as pd

EXCEL_PATH = sys.argv[1] if len(sys.argv) > 1 else (
    "../UAT canada report_1.xlsx"
)

# Read all sheets
xls = pd.ExcelFile(EXCEL_PATH)
print(f"Sheets: {xls.sheet_names}\n")

for sheet in xls.sheet_names:
    df = pd.read_excel(EXCEL_PATH, sheet_name=sheet, keep_default_na=False, na_values=[''])
    print(f"=== Sheet: '{sheet}' ===")
    print(f"Shape: {df.shape}")
    print(f"Columns: {list(df.columns)}")
    print(f"\nFirst 5 rows:")
    pd.set_option('display.max_columns', None)
    pd.set_option('display.width', 200)
    pd.set_option('display.max_colwidth', 40)
    print(df.head(5).to_string(index=False))
    print(f"\nAll data ({len(df)} rows):")
    print(df.to_string(index=False))
    print("\n" + "="*120 + "\n")