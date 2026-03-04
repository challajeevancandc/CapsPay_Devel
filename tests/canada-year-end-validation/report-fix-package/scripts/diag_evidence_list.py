"""Evidence List: Compare Excel report vs T4/T4A/RL-1 scripts.

Reads an Excel report, runs our scripts with @P_Raw_Data=1,
and produces an evidence list of:
  - Employees/corps in Excel but NOT in our scripts
  - Employees/corps in our scripts but NOT in Excel
  - Employees/corps with different gross or tax amounts

Comparison basis (all values in USD):
  T4:   Excel total gross vs Script Wages; Excel total tax vs Script incomeTax
  T4A:  Excel corp gross vs Script Wages; Excel FWT tax vs Script incomeTax
  RL-1: Excel QC gross vs Script Wages; Excel QC tax vs Script incomeTax

If the Excel has a Tax_Type_Id column, T4 tax excludes 13330 (QC provincial).

Usage:
  python diag_evidence_list.py [T4|T4A|RL-1] [CAPS|PAI]           # UAT report
  python diag_evidence_list.py --excel <file> [T4|T4A|RL-1] [CAPS|PAI]
"""
import sys
import re
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pandas as pd
import pyodbc
from config import DBConfig, SCRIPTS_DIR, T4_SCRIPT, T4A_SCRIPT, RL1_SCRIPT
from sql_runner import read_script, ensure_eor_id, replace_schema_prefix

DEFAULT_EXCEL = Path(__file__).parent.parent / "UAT canada report_1.xlsx"  # place Excel in package root
RATE = 1.3978
TOL = 0.01  # USD tolerance for rounding
EOR_MAP = {"CAPS": 1, "PAI": 3}
QC_TAX_TYPE_ID = 13330


def raw_on(sql):
    """Set @P_Raw_Data=1 to get tabular output instead of .dat."""
    return re.sub(r"(@P_Raw_Data\s+BIT\s*=\s*)\d+", r"\g<1>1", sql)


def run_raw(script_name, eor_id):
    """Run script with raw_data=1, return DataFrame with column names."""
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


def fcol(df, *pats):
    """Find first column containing any pattern (case-insensitive)."""
    for p in pats:
        for c in df.columns:
            if p.lower() in c.lower():
                return c
    return None


def read_excel(excel_path):
    """Read Excel and build per-employee aggregated data (USD)."""
    s1 = pd.read_excel(excel_path, sheet_name='Sheet1',
                       keep_default_na=False, na_values=[''])
    s2 = pd.read_excel(excel_path, sheet_name='Sheet2',
                       keep_default_na=False, na_values=[''])
    flags = s2.groupby('eor_employee_id').agg(
        is_t4a=('T4A', lambda x: 'X' in x.values),
        is_t4=('T4', lambda x: 'X' in x.values),
        is_rl1=('RL1', lambda x: 'X' in x.values),
    ).reset_index()
    gr = s1[s1['Type'] == 'Canadian gross']
    tx_auto = s1[s1['Type'] == 'AUTO Symmetry Deductions']
    tx_manual = s1[s1['Type'] == 'Manual Deductions']
    tx = pd.concat([tx_auto, tx_manual], ignore_index=True)
    # If Tax_Type_Id column exists, use it to exclude QC tax from T4
    has_tax_type_id = 'Tax_Type_Id' in tx_auto.columns
    if has_tax_type_id:
        tx_t4 = tx[tx['Tax_Type_Id'] != QC_TAX_TYPE_ID]
        print(f"  Tax_Type_Id column found — excluding {QC_TAX_TYPE_ID} "
              f"from T4 tax ({len(tx)} -> {len(tx_t4)} tax rows)"
              f" [AUTO={len(tx_auto)}, Manual={len(tx_manual)}]")
    else:
        tx_t4 = tx
        print(f"  No Tax_Type_Id column — using all tax rows for T4")
    eg = gr.groupby('Eor_Employee_Id').agg(
        gross=('Canadian Gross', 'sum'), eor=('EOR', 'first'),
        last_name=('Last Name', 'first'), corp_name=('Corp_Name', 'first'),
    ).reset_index()
    # T4 tax: exclude QC provincial if Tax_Type_Id available
    et = (tx_t4.groupby('Eor_Employee_Id')['Canadian Gross']
          .sum().reset_index().rename(columns={'Canadian Gross': 'tax'}))
    ef = (tx[tx['tax_type_description'] == 'Canadian FWT']
          .groupby('Eor_Employee_Id')['Canadian Gross']
          .sum().reset_index().rename(columns={'Canadian Gross': 'fwt_tax'}))
    qcg = (gr[gr['Work_State'] == 'QC']
           .groupby('Eor_Employee_Id')['Canadian Gross']
           .sum().reset_index().rename(columns={'Canadian Gross': 'qc_gross'}))
    qct = (tx[tx['tax_type_description'] == 'CANADA- QUEBEC PROVINCIAL TAX']
           .groupby('Eor_Employee_Id')['Canadian Gross']
           .sum().reset_index().rename(columns={'Canadian Gross': 'qc_tax'}))
    e = eg.merge(et, on='Eor_Employee_Id', how='left')
    for d in [ef, qcg, qct]:
        e = e.merge(d, on='Eor_Employee_Id', how='left')
    e = e.merge(flags, left_on='Eor_Employee_Id',
                right_on='eor_employee_id', how='left')
    for c in ['tax', 'fwt_tax', 'qc_gross', 'qc_tax']:
        e[c] = e[c].fillna(0)
    for c in ['is_t4a', 'is_t4', 'is_rl1']:
        e[c] = e[c].fillna(False)
    return e


def compare(ex, sc, id_col, gcol, tcol):
    """Compare Excel vs script data, print evidence."""
    wc, tc = fcol(sc, 'wages'), fcol(sc, 'incometax')
    if not wc or not tc:
        print(f"  WARN: Can't find Wages/IncomeTax. Cols: {list(sc.columns)}")
        return
    # Filter out zero-amount rows from Excel (no data = not a real discrepancy)
    ex = ex[(ex[gcol].abs() > 0.001) | (ex[tcol].abs() > 0.001)]
    # Aggregate script per ID (sum across provinces for T4/RL-1)
    sa = sc.groupby(id_col).agg(w=(wc, 'sum'), t=(tc, 'sum')).reset_index()
    sa['w_usd'] = sa['w'].astype(float) / RATE
    sa['t_usd'] = sa['t'].astype(float) / RATE
    m = ex.merge(sa, on=id_col, how='outer', indicator=True)
    m[['w_usd', 't_usd']] = m[['w_usd', 't_usd']].fillna(0)
    m[[gcol, tcol]] = m[[gcol, tcol]].fillna(0)

    oe = m[m['_merge'] == 'left_only']
    os_ = m[m['_merge'] == 'right_only']
    b = m[m['_merge'] == 'both'].copy()
    b['gd'] = b[gcol] - b['w_usd']
    b['td'] = b[tcol] - b['t_usd']
    bad = b[(b['gd'].abs() > TOL) | (b['td'].abs() > TOL)]

    print(f"\n  EXCEL ONLY: {len(oe)}")
    for _, r in oe.head(10).iterrows():
        ln = r.get('last_name', '')
        print(f"    {id_col}={r[id_col]}  {ln}  "
              f"gross={r[gcol]:.2f}  tax={r[tcol]:.2f}")
    if len(oe) > 10:
        print(f"    ... +{len(oe) - 10} more")

    print(f"  SCRIPT ONLY: {len(os_)}")
    for _, r in os_.head(10).iterrows():
        print(f"    {id_col}={r[id_col]}  "
              f"wages_usd={r['w_usd']:.2f}  tax_usd={r['t_usd']:.2f}")
    if len(os_) > 10:
        print(f"    ... +{len(os_) - 10} more")

    print(f"  MATCHED: {len(b)}, MISMATCHED (>{TOL}): {len(bad)}")
    if len(b) > 0:
        ag, at = b['gd'].abs(), b['td'].abs()
        print(f"  VARIANCE STATS (all {len(b)} matched):")
        print(f"    Gross: max=${ag.max():.4f}  mean=${ag.mean():.4f}  "
              f">$0.01={int((ag > 0.01).sum())}  >$0.10={int((ag > 0.10).sum())}  "
              f">$1.00={int((ag > 1.00).sum())}")
        print(f"    Tax:   max=${at.max():.4f}  mean=${at.mean():.4f}  "
              f">$0.01={int((at > 0.01).sum())}  >$0.10={int((at > 0.10).sum())}  "
              f">$1.00={int((at > 1.00).sum())}")
    if len(bad) > 0:
        print(f"  Sum |gross_delta|=${bad['gd'].abs().sum():.2f}  "
              f"Sum |tax_delta|=${bad['td'].abs().sum():.2f}")
    for _, r in bad.sort_values('gd', key=abs, ascending=False).head(20).iterrows():
        rid = int(r[id_col]) if isinstance(r[id_col], (int, float)) else r[id_col]
        print(f"    {id_col}={rid}: "
              f"gross E={r[gcol]:.2f} S={r['w_usd']:.2f} d={r['gd']:.2f} | "
              f"tax E={r[tcol]:.2f} S={r['t_usd']:.2f} d={r['td']:.2f}")
    if len(bad) > 20:
        print(f"    ... +{len(bad) - 20} more")


def parse_args():
    """Parse CLI: [--excel file] [T4|T4A|RL-1] [CAPS|PAI]."""
    args = sys.argv[1:]
    excel_path = DEFAULT_EXCEL
    if '--excel' in args:
        idx = args.index('--excel')
        p = Path(args[idx + 1])
        excel_path = p if p.is_absolute() else DEFAULT_EXCEL.parent / p
        args = args[:idx] + args[idx + 2:]
    ff = args[0].upper() if len(args) > 0 else None
    ef = args[1].upper() if len(args) > 1 else None
    return excel_path, ff, ef


def main():
    excel_path, ff, ef = parse_args()
    t0 = time.time()

    print("=" * 100)
    print("EVIDENCE LIST: Excel Report vs T4/T4A/RL-1 Scripts")
    print(f"Excel: {excel_path.name}")
    print(f"Tolerance: +/-${TOL:.2f} USD | Rate: {RATE} | All values in USD")
    print("=" * 100)

    print("\nReading Excel...")
    ex = read_excel(excel_path)
    print(f"  {len(ex)} employees | "
          f"T4={ex['is_t4'].sum()} T4A={ex['is_t4a'].sum()} "
          f"RL-1={ex['is_rl1'].sum()}")

    eors = {ef: EOR_MAP[ef]} if ef else EOR_MAP

    for eor, eid in eors.items():
        print(f"\n{'#' * 100}")
        print(f"# {eor} (Eor_Id={eid})")
        print(f"{'#' * 100}")
        ee = ex[ex['eor'] == eor]

        # --- T4 ---
        if ff is None or ff == 'T4':
            t4e = ee[ee['is_t4']]
            print(f"\n--- T4 {eor}: {len(t4e)} employees in Excel ---")
            print(f"  Running T4 script...")
            t4s = run_raw(T4_SCRIPT, eid)
            print(f"  Script: {len(t4s)} rows  [{time.time()-t0:.0f}s]")
            if not t4s.empty:
                compare(t4e, t4s, 'Eor_Employee_Id', 'gross', 'tax')

        # --- T4A ---
        if ff is None or ff == 'T4A':
            t4ae = ee[ee['is_t4a']]
            print(f"\n--- T4A {eor}: {len(t4ae)} employees in Excel ---")
            print(f"  Running T4A script...")
            t4as = run_raw(T4A_SCRIPT, eid)
            print(f"  Script: {len(t4as)} rows (per-corp)  [{time.time()-t0:.0f}s]")
            if not t4as.empty:
                # T4A: aggregate Excel by corp_name, match by recipientLastName
                # Normalize corp_name to UPPER on both sides for matching
                t4ae_copy = t4ae.copy()
                t4ae_copy['corp_name_upper'] = t4ae_copy['corp_name'].str.upper()
                t4a_ex = t4ae_copy.groupby('corp_name_upper').agg(
                    gross=('gross', 'sum'), tax=('fwt_tax', 'sum'),
                    n_emp=('Eor_Employee_Id', 'nunique'),
                ).reset_index().rename(columns={'corp_name_upper': 'corp_name'})
                rlc = fcol(t4as, 'recipientlastname')
                if rlc:
                    t4as = t4as.copy()
                    t4as['corp_name'] = t4as[rlc].str.upper()
                    compare(t4a_ex, t4as, 'corp_name', 'gross', 'tax')
                else:
                    print(f"  WARN: No recipientLastName col: {list(t4as.columns)}")

        # --- RL-1 ---
        if ff is None or ff in ('RL-1', 'RL1'):
            rl1e = ee[ee['is_rl1']]
            print(f"\n--- RL-1 {eor}: {len(rl1e)} employees in Excel ---")
            print(f"  Running RL-1 script...")
            rl1s = run_raw(RL1_SCRIPT, eid)
            print(f"  Script: {len(rl1s)} rows  [{time.time()-t0:.0f}s]")
            if not rl1s.empty:
                compare(rl1e, rl1s, 'Eor_Employee_Id', 'qc_gross', 'qc_tax')

    print(f"\n{'=' * 100}")
    print(f"EVIDENCE LIST COMPLETE  [{time.time()-t0:.0f}s]")
    print("=" * 100)


if __name__ == "__main__":
    main()
