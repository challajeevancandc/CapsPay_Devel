"""Get concise totals from UAT Canada Report."""
import pandas as pd

pd.set_option('display.float_format', '{:.2f}'.format)

EXCEL = "../UAT canada report_1.xlsx"

df2 = pd.read_excel(EXCEL, sheet_name='Sheet2',
                    keep_default_na=False, na_values=[''])

print('=== Sheet2 Form Classification Summary ===')
for eor in sorted(df2['EOR'].unique()):
    sub = df2[df2['EOR'] == eor]
    t4a = len(sub[sub['T4A'] == 'X'])
    t4 = len(sub[sub['T4'] == 'X'])
    rl1 = len(sub[sub['RL1'] == 'X'])
    print(f'{eor}: Total={len(sub)}, T4A={t4a}, T4={t4}, RL1={rl1}')

df1 = pd.read_excel(EXCEL, sheet_name='Sheet1',
                    keep_default_na=False, na_values=[''])

print('\n=== Sheet1 Grand Totals (USD) ===')
for eor in sorted(df1['EOR'].unique()):
    sub = df1[df1['EOR'] == eor]
    gross = sub[sub['Type'] == 'Canadian gross']['Canadian Gross'].sum()
    auto_tax = sub[sub['Type'] == 'AUTO Symmetry Deductions']['Canadian Gross'].sum()
    manual_ded = sub[sub['Type'] == 'Manual Deductions']['Canadian Gross'].sum()
    print(f'{eor}: Gross={gross:.2f}, Auto Tax={auto_tax:.2f}, Manual Ded={manual_ded:.2f}')

print('\n=== Unique Employees in Sheet1 by EOR ===')
for eor in sorted(df1['EOR'].unique()):
    sub = df1[df1['EOR'] == eor]
    emps = sub['Eor_Employee_Id'].nunique()
    corp_mask = sub['Corp_Name'].notna() & (sub['Corp_Name'].astype(str) != '')
    has_corp = sub[corp_mask]['Eor_Employee_Id'].nunique()
    no_corp = sub[~corp_mask]['Eor_Employee_Id'].nunique()
    print(f'{eor}: Total unique emp_ids={emps}, with Corp(T4A)={has_corp}, without Corp(T4)={no_corp}')

# T4 totals by EOR (no corp, exclude QC prov tax from taxes)
print('\n=== T4 Totals by EOR (no Corp, USD) ===')
no_corp_mask = df1['Corp_Name'].isna() | (df1['Corp_Name'].astype(str) == '')
for eor in sorted(df1['EOR'].unique()):
    sub = df1[(df1['EOR'] == eor) & no_corp_mask]
    gross = sub[sub['Type'] == 'Canadian gross']['Canadian Gross'].sum()
    tax_excl_qc = sub[
        (sub['Type'] == 'AUTO Symmetry Deductions') &
        (sub['tax_type_description'] != 'CANADA- QUEBEC PROVINCIAL TAX')
    ]['Canadian Gross'].sum()
    emp_count = sub[sub['Type'] == 'Canadian gross']['Eor_Employee_Id'].nunique()
    print(f'{eor}: Employees={emp_count}, Gross(USD)={gross:.2f}, Tax excl QC(USD)={tax_excl_qc:.2f}')
    print(f'  -> CAD (x1.3978): Gross={gross*1.3978:.2f}, Tax={tax_excl_qc*1.3978:.2f}')

# T4A totals by EOR (has corp)
print('\n=== T4A Totals by EOR (has Corp, USD) ===')
corp_mask = df1['Corp_Name'].notna() & (df1['Corp_Name'].astype(str) != '')
for eor in sorted(df1['EOR'].unique()):
    sub = df1[(df1['EOR'] == eor) & corp_mask]
    gross = sub[sub['Type'] == 'Canadian gross']['Canadian Gross'].sum()
    tax = sub[sub['Type'] == 'AUTO Symmetry Deductions']['Canadian Gross'].sum()
    corp_count = sub[sub['Type'] == 'Canadian gross']['Corp_Name'].nunique()
    print(f'{eor}: Corps={corp_count}, Gross(USD)={gross:.2f}, Tax(USD)={tax:.2f}')
    print(f'  -> CAD (x1.3978): Gross={gross*1.3978:.2f}, Tax={tax*1.3978:.2f}')

# RL-1 totals (QC, no corp)
print('\n=== RL-1 Totals by EOR (QC, no Corp, USD) ===')
for eor in sorted(df1['EOR'].unique()):
    sub = df1[(df1['EOR'] == eor) & no_corp_mask]
    qc_mask = (sub['Work_State'] == 'QC') | sub['Loc_Code'].astype(str).str.contains('qc|quebec', case=False, na=False)
    qc_sub = sub[qc_mask]
    gross = qc_sub[qc_sub['Type'] == 'Canadian gross']['Canadian Gross'].sum()
    tax = qc_sub[qc_sub['Type'] == 'AUTO Symmetry Deductions']['Canadian Gross'].sum()
    emp_count = qc_sub[qc_sub['Type'] == 'Canadian gross']['Eor_Employee_Id'].nunique()
    print(f'{eor}: Employees={emp_count}, QC_Gross(USD)={gross:.2f}, QC_Tax(USD)={tax:.2f}')
    print(f'  -> CAD (x1.3978): Gross={gross*1.3978:.2f}, Tax={tax*1.3978:.2f}')
