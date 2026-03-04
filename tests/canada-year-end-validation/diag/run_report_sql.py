"""Run a Canadian Wages report SQL and save output as Excel.

Usage:
  python run_report_sql.py              # runs V02 (original)
  python run_report_sql.py V03          # runs V03 (with Tax_Type_Id fix)
  python run_report_sql.py <filename>   # runs any SQL file by name
"""
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))

import pandas as pd
import pyodbc
from config import DBConfig

SCRIPTS_DIR = (
    Path(__file__).parent.parent.parent.parent
    / "Scripts" / "Year_End_Scripts" / "2025" / "Claude"
)
OUTPUT_DIR = Path(__file__).parent.parent

VERSIONS = {
    "V02": "Canadian Wages report ALL DEDUCTIONS ProjectLocations V02.sql",
    "V03": "Canadian Wages report ALL DEDUCTIONS ProjectLocations V03.sql",
}


def replace_schema(sql, schema):
    """Replace both 'capspay.' and 'CapsPay.' with the target schema."""
    sql = sql.replace("capspay.", f"{schema}.")
    sql = sql.replace("CapsPay.", f"{schema}.")
    return sql


def run_report(sql_path, output_path):
    t0 = time.time()
    print("=" * 80)
    print("RUN REPORT SQL -> Excel")
    print("=" * 80)

    if not sql_path.exists():
        print(f"ERROR: SQL not found: {sql_path}")
        sys.exit(1)

    print(f"  SQL: {sql_path.name}")
    print(f"  OUT: {output_path.name}")
    sql = sql_path.read_text(encoding="utf-8")

    cfg = DBConfig.from_env()
    sql = replace_schema(sql, cfg.schema)

    print(f"  Connecting to {cfg.server}/{cfg.database}...")
    conn = pyodbc.connect(cfg.connection_string)
    cur = conn.cursor()

    print(f"  Executing report SQL...")
    cur.execute(sql)

    result_sets = []
    rs_idx = 0
    while True:
        try:
            if cur.description:
                cols = [d[0] for d in cur.description]
                rows = cur.fetchall()
                df = pd.DataFrame([tuple(r) for r in rows], columns=cols)
                result_sets.append(df)
                print(f"  Result set {rs_idx}: {len(df)} rows, "
                      f"{len(cols)} cols  [{time.time()-t0:.0f}s]")
                rs_idx += 1
        except Exception:
            pass
        if not cur.nextset():
            break

    cur.close()
    conn.close()

    if len(result_sets) < 2:
        print(f"  WARNING: Expected 2 result sets, got {len(result_sets)}")
        if len(result_sets) == 0:
            print("  No data returned. Exiting.")
            sys.exit(1)

    sheet1 = result_sets[0]
    sheet2 = result_sets[1] if len(result_sets) > 1 else pd.DataFrame()

    print(f"\n  Sheet1: {sheet1.shape[0]} rows x {sheet1.shape[1]} cols")
    print(f"  Sheet1 columns: {list(sheet1.columns)}")
    if not sheet2.empty:
        print(f"  Sheet2: {sheet2.shape[0]} rows x {sheet2.shape[1]} cols")
        print(f"  Sheet2 columns: {list(sheet2.columns)}")

    print(f"\n  Writing {output_path.name}...")
    with pd.ExcelWriter(output_path, engine="openpyxl") as writer:
        sheet1.to_excel(writer, sheet_name="Sheet1", index=False)
        if not sheet2.empty:
            sheet2.to_excel(writer, sheet_name="Sheet2", index=False)

    print(f"  Saved: {output_path}")
    print(f"\n{'=' * 80}")
    print(f"DONE  [{time.time()-t0:.0f}s]")
    print("=" * 80)


def main():
    arg = sys.argv[1].upper() if len(sys.argv) > 1 else "V02"

    if arg in VERSIONS:
        sql_file = VERSIONS[arg]
        tag = arg.lower()
    else:
        sql_file = sys.argv[1]
        tag = Path(sql_file).stem

    sql_path = SCRIPTS_DIR / sql_file
    output_path = OUTPUT_DIR / f"generated_canada_report_{tag}.xlsx"

    run_report(sql_path, output_path)


if __name__ == "__main__":
    main()
