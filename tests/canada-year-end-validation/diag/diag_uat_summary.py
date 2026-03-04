"""Summarize UAT Canada Report for comparison with T4/T4A/RL-1 scripts."""
import sys
import pandas as pd

pd.set_option('display.max_columns', None)
pd.set_option('display.width', 250)
pd.set_option('display.max_colwidth', 50)
pd.set_option('display.float_format', '{:.2f}'.format)

EXCEL_PATH = sys.argv[1] if len(sys.argv) > 1 else (
    "../UAT canada report_1.xlsx"
)

xls = pd.ExcelFile(EXCEL_PATH)
print(f"Sheets: {xls.sheet_names}\n")

# ── Sheet 1: Detail data ──
df = pd.read_excel(EXCEL_PATH, sheet_name='Sheet1',
                   keep_default_na=False, na_values=[''])

print("=== SHEET 1 OVERVIEW ===")
print(f"Rows: {len(df)}")
print(f"Unique Type values: {df['Type'].unique().tolist()}")
print(f"Unique EOR values: {df['EOR'].unique().tolist()}")
print(f"Unique tax_type_description: {df['tax_type_description'].unique().tolist()}")
print(f"Unique Work_State: {sorted(df['Work_State'].dropna().unique().tolist())}")

# Count by Type
print("\n--- Row counts by Type ---")
print(df.groupby('Type').size().to_string())

# Count by EOR
print("\n--- Row counts by EOR ---")
print(df.groupby('EOR').size().to_string())

# Count by Type x EOR
print("\n--- Row counts by Type x EOR ---")
print(df.groupby(['EOR', 'Type']).size().to_string())

# ── Employees with Corp_Name (T4A candidates) ──
has_corp = df[df['Corp_Name'].notna() & (df['Corp_Name'] != '')]
no_corp = df[df['Corp_Name'].isna() | (df['Corp_Name'] == '')]
print(f"\n--- Rows with Corp_Name (T4A): {len(has_corp)}, without (T4): {len(no_corp)} ---")

# ── T4 Employee-level gross summary (no Corp_Name) ──
t4_gross = no_corp[no_corp['Type'] == 'Canadian gross'].groupby(
    ['EOR', 'Eor_Employee_Id', 'Last Name', 'First Name']
)['Canadian Gross'].sum().reset_index()
t4_gross.columns = ['EOR', 'Eor_Employee_Id', 'Last_Name', 'First_Name', 'Total_Gross_USD']

# T4 tax summary (no Corp_Name, AUTO Symmetry Deductions, exclude QC prov tax)
t4_tax_rows = no_corp[
    (no_corp['Type'] == 'AUTO Symmetry Deductions') &
    (no_corp['tax_type_description'] != 'CANADA- QUEBEC PROVINCIAL TAX')
]
t4_tax = t4_tax_rows.groupby(
    ['EOR', 'Eor_Employee_Id']
)['Canadian Gross'].sum().reset_index()
t4_tax.columns = ['EOR', 'Eor_Employee_Id', 'Total_Tax_USD']

# Merge
t4_summary = t4_gross.merge(t4_tax, on=['EOR', 'Eor_Employee_Id'], how='left')
t4_summary['Total_Tax_USD'] = t4_summary['Total_Tax_USD'].fillna(0)

print(f"\n=== T4 EMPLOYEE SUMMARY (Report, USD, no exchange rate) ===")
print(f"Employee count: {len(t4_summary)}")
for eor in sorted(t4_summary['EOR'].unique()):
    sub = t4_summary[t4_summary['EOR'] == eor].sort_values('Last_Name')
    print(f"\n--- EOR={eor} ({len(sub)} employees) ---")
    print(sub.to_string(index=False))

# ── T4A Corp-level summary (has Corp_Name) ──
t4a_gross = has_corp[has_corp['Type'] == 'Canadian gross'].groupby(
    ['EOR', 'Corp_Name']
)['Canadian Gross'].sum().reset_index()
t4a_gross.columns = ['EOR', 'Corp_Name', 'Total_Gross_USD']

t4a_tax_rows = has_corp[has_corp['Type'] == 'AUTO Symmetry Deductions']
t4a_tax = t4a_tax_rows.groupby(
    ['EOR', 'Corp_Name']
)['Canadian Gross'].sum().reset_index()
t4a_tax.columns = ['EOR', 'Corp_Name', 'Total_Tax_USD']

t4a_summary = t4a_gross.merge(t4a_tax, on=['EOR', 'Corp_Name'], how='left')
t4a_summary['Total_Tax_USD'] = t4a_summary['Total_Tax_USD'].fillna(0)

print(f"\n=== T4A CORP SUMMARY (Report, USD, no exchange rate) ===")
print(f"Corp count: {len(t4a_summary)}")
for eor in sorted(t4a_summary['EOR'].unique()):
    sub = t4a_summary[t4a_summary['EOR'] == eor].sort_values('Corp_Name')
    print(f"\n--- EOR={eor} ({len(sub)} corps) ---")
    print(sub.to_string(index=False))

# ── RL-1 summary: QC province, no Corp_Name ──
rl1_rows = no_corp[
    (no_corp['Work_State'] == 'QC') |
    (no_corp['Loc_Code'].str.contains('qc|quebec', case=False, na=False))
]
rl1_gross = rl1_rows[rl1_rows['Type'] == 'Canadian gross'].groupby(
    ['EOR', 'Eor_Employee_Id', 'Last Name', 'First Name']
)['Canadian Gross'].sum().reset_index()
rl1_gross.columns = ['EOR', 'Eor_Employee_Id', 'Last_Name', 'First_Name', 'QC_Gross_USD']

rl1_tax_rows = rl1_rows[rl1_rows['Type'] == 'AUTO Symmetry Deductions']
rl1_tax = rl1_tax_rows.groupby(
    ['EOR', 'Eor_Employee_Id']
)['Canadian Gross'].sum().reset_index()
rl1_tax.columns = ['EOR', 'Eor_Employee_Id', 'QC_Tax_USD']

rl1_summary = rl1_gross.merge(rl1_tax, on=['EOR', 'Eor_Employee_Id'], how='left')
rl1_summary['QC_Tax_USD'] = rl1_summary['QC_Tax_USD'].fillna(0)

print(f"\n=== RL-1 EMPLOYEE SUMMARY (QC only, Report, USD) ===")
print(f"Employee count: {len(rl1_summary)}")
for eor in sorted(rl1_summary['EOR'].unique()):
    sub = rl1_summary[rl1_summary['EOR'] == eor].sort_values('Last_Name')
    print(f"\n--- EOR={eor} ({len(sub)} employees) ---")
    print(sub.to_string(index=False))

# ── Sheet 2: Likely summary/classification ──
if len(xls.sheet_names) > 1:
    df2 = pd.read_excel(EXCEL_PATH, sheet_name='Sheet2',
                        keep_default_na=False, na_values=[''])
    print(f"\n=== SHEET 2 ===")
    print(f"Shape: {df2.shape}")
    print(f"Columns: {list(df2.columns)}")
    print(df2.to_string(index=False))
