"""Verify T4 tax delta root cause: is it exactly the QC provincial tax (13330)?

For each mismatched T4 employee, compare:
  - tax_delta = Excel total tax - Script incomeTax (in USD)
  - qc_tax    = Excel QC provincial tax for that employee (in USD)

If tax_delta == qc_tax for ALL mismatched employees, the root cause is proven:
our T4 script zeros out Tax_Type_Id=13330 (line 413 of CPY-4473).
"""
import sys
import re
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pandas as pd
import pyodbc
from config import DBConfig, SCRIPTS_DIR, T4_SCRIPT
from sql_runner import read_script, ensure_eor_id, replace_schema_prefix

EXCEL = Path(__file__).parent.parent / "UAT canada report_1.xlsx"  # place Excel in package root
RATE = 1.3978
TOL = 1.00
EOR_MAP = {"CAPS": 1, "PAI": 3}


def raw_on(sql):
    return re.sub(r"(@P_Raw_Data\s+BIT\s*=\s*)\d+", r"\g<1>1", sql)


def run_raw(script_name, eor_id):
    sql = raw_on(read_script(SCRIPTS_DIR / script_name))
    sql = replace_schema_prefix(ensure_eor_id(sql, eor_id))
    conn = pyodbc.connect(DBConfig.from_env().connection_string)
    cur = conn.cursor()
    cur.execute(sql)
    df = pd.DataFrame()
    while True:
        try:
            if cur.description:
                cols = [d[0] for d in cur.description]
                rows = cur.fetchall()
                c = pd.DataFrame([tuple(r) for r in rows], columns=cols)
                if len(c) > len(df):
                    df = c
        except Exception:
            pass
        if not cur.nextset():
            break
    cur.close()
    conn.close()
    return df


def main():
    t0 = time.time()
    print("=" * 100)
    print("T4 TAX DELTA VERIFICATION: Is delta == QC provincial tax (13330)?")
    print("=" * 100)

    # Read Excel
    s1 = pd.read_excel(EXCEL, sheet_name='Sheet1',
                       keep_default_na=False, na_values=[''])
    s2 = pd.read_excel(EXCEL, sheet_name='Sheet2',
                       keep_default_na=False, na_values=[''])
    flags = s2.groupby('eor_employee_id').agg(
        is_t4=('T4', lambda x: 'X' in x.values),
        is_rl1=('RL1', lambda x: 'X' in x.values),
    ).reset_index()

    gr = s1[s1['Type'] == 'Canadian gross']
    tx = s1[s1['Type'] == 'AUTO Symmetry Deductions']

    # Per-employee total gross
    eg = gr.groupby('Eor_Employee_Id').agg(
        gross=('Canadian Gross', 'sum'), eor=('EOR', 'first'),
    ).reset_index()
    # Per-employee total tax (ALL tax types)
    et = (tx.groupby('Eor_Employee_Id')['Canadian Gross']
          .sum().reset_index().rename(columns={'Canadian Gross': 'tax'}))
    # Per-employee QC provincial tax ONLY
    qct = (tx[tx['tax_type_description'] == 'CANADA- QUEBEC PROVINCIAL TAX']
           .groupby('Eor_Employee_Id')['Canadian Gross']
           .sum().reset_index().rename(columns={'Canadian Gross': 'qc_tax'}))
    # Per-employee tax breakdown by type
    tax_by_type = (tx.groupby(['Eor_Employee_Id', 'tax_type_description'])
                   ['Canadian Gross'].sum().reset_index())

    emp = eg.merge(et, on='Eor_Employee_Id', how='left')
    emp = emp.merge(qct, on='Eor_Employee_Id', how='left')
    emp = emp.merge(flags, left_on='Eor_Employee_Id',
                    right_on='eor_employee_id', how='left')
    emp['tax'] = emp['tax'].fillna(0)
    emp['qc_tax'] = emp['qc_tax'].fillna(0)
    emp['is_t4'] = emp['is_t4'].fillna(False)
    emp['is_rl1'] = emp['is_rl1'].fillna(False)

    for eor, eid in EOR_MAP.items():
        print(f"\n{'#' * 100}")
        print(f"# {eor} (Eor_Id={eid})")
        print(f"{'#' * 100}")

        t4e = emp[(emp['eor'] == eor) & (emp['is_t4'])]
        t4e = t4e[(t4e['gross'].abs() > 0.001) | (t4e['tax'].abs() > 0.001)]

        print(f"\n  Running T4 script...")
        t4s = run_raw(T4_SCRIPT, eid)
        wc = [c for c in t4s.columns if 'wages' in c.lower()][0]
        tc = [c for c in t4s.columns if 'incometax' in c.lower()][0]

        sa = t4s.groupby('Eor_Employee_Id').agg(
            w=(wc, 'sum'), t=(tc, 'sum')).reset_index()
        sa['w_usd'] = sa['w'].astype(float) / RATE
        sa['t_usd'] = sa['t'].astype(float) / RATE

        m = t4e.merge(sa, on='Eor_Employee_Id', how='inner')
        m['tax_delta'] = m['tax'] - m['t_usd']
        bad = m[m['tax_delta'].abs() > TOL].copy()

        print(f"  T4 employees: {len(t4e)}, Matched: {len(m)}, "
              f"Mismatched: {len(bad)}")

        # KEY TEST: Does tax_delta == qc_tax for each mismatched employee?
        bad['residual'] = bad['tax_delta'] - bad['qc_tax']

        # Check 1: Are ALL mismatched employees also RL-1?
        n_rl1 = bad['is_rl1'].sum()
        n_not_rl1 = len(bad) - n_rl1
        print(f"\n  CHECK 1: Are all mismatched T4 employees also RL-1?")
        print(f"    Mismatched AND RL-1: {n_rl1}")
        print(f"    Mismatched NOT RL-1: {n_not_rl1}")
        if n_not_rl1 > 0:
            not_rl1 = bad[~bad['is_rl1']]
            for _, r in not_rl1.head(5).iterrows():
                print(f"      Eor_Employee_Id={int(r['Eor_Employee_Id'])}: "
                      f"tax_delta={r['tax_delta']:.2f}, qc_tax={r['qc_tax']:.2f}")

        # Check 2: tax_delta == qc_tax within tolerance?
        exact_match = (bad['residual'].abs() <= 0.01).sum()
        close_match = (bad['residual'].abs() <= TOL).sum()
        no_match = (bad['residual'].abs() > TOL).sum()
        print(f"\n  CHECK 2: tax_delta == qc_tax?")
        print(f"    Exact match (<=0.01): {exact_match}/{len(bad)}")
        print(f"    Close match (<=1.00): {close_match}/{len(bad)}")
        print(f"    NO match (>1.00): {no_match}/{len(bad)}")

        if no_match > 0:
            print(f"\n  EMPLOYEES WHERE tax_delta != qc_tax:")
            outliers = bad[bad['residual'].abs() > TOL].sort_values(
                'residual', key=abs, ascending=False)
            for _, r in outliers.head(20).iterrows():
                eid_val = int(r['Eor_Employee_Id'])
                # Get tax breakdown for this employee
                emp_taxes = tax_by_type[
                    tax_by_type['Eor_Employee_Id'] == eid_val]
                tax_str = "; ".join(
                    f"{row['tax_type_description']}={row['Canadian Gross']:.2f}"
                    for _, row in emp_taxes.iterrows())
                print(f"    Emp={eid_val}: delta={r['tax_delta']:.2f} "
                      f"qc_tax={r['qc_tax']:.2f} "
                      f"residual={r['residual']:.2f} "
                      f"RL1={r['is_rl1']}")
                print(f"      Tax breakdown: {tax_str}")
            if len(outliers) > 20:
                print(f"    ... +{len(outliers) - 20} more")

        # Summary
        print(f"\n  SUMMARY:")
        print(f"    Total tax_delta: ${bad['tax_delta'].sum():.2f}")
        print(f"    Total qc_tax:    ${bad['qc_tax'].sum():.2f}")
        print(f"    Total residual:  ${bad['residual'].sum():.2f}")

    print(f"\n{'=' * 100}")
    print(f"VERIFICATION COMPLETE  [{time.time()-t0:.0f}s]")
    print("=" * 100)


if __name__ == "__main__":
    main()
