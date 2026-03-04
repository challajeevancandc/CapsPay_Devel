"""Run T4, T4A, and RL-1 discrepancy finder SQLs and display results."""
import sys
from pathlib import Path

# Add parent dir so we can import config
sys.path.insert(0, str(Path(__file__).parent.parent))

import pyodbc
import pandas as pd
from config import DBConfig

pd.set_option('display.max_columns', None)
pd.set_option('display.width', 250)
pd.set_option('display.max_colwidth', 50)
pd.set_option('display.float_format', '{:.2f}'.format)

DIAG_DIR = Path(__file__).parent

SQL_FILES = {
    "T4": {
        "file": DIAG_DIR / "diag_t4_discrepancy_finder.sql",
        "diags": [
            "DIAG 1: tc_other_pay (in report, not in our T4)",
            "DIAG 2: Pay_Year vs Date Range mismatch",
            "DIAG 3: T4/T4A classification mismatch",
            "DIAG 4: Employer taxes (in our T4, not in report)",
            "DIAG 5: Expenses excluded by Work_State filter",
            "DIAG 6: Error invoice expenses (in our T4, not in report)",
            "DIAG 7: NULL ig.Eor_Id with client EOR fallback",
        ],
    },
    "T4A": {
        "file": DIAG_DIR / "diag_t4a_discrepancy_finder.sql",
        "diags": [
            "DIAG T4A-1: tc_other_pay (in report, not in our T4A)",
            "DIAG T4A-2: CA taxes excluded by our T4A (not 9074)",
            "DIAG T4A-3: T4A classification mismatch",
            "DIAG T4A-4: Employer taxes on 9074 for T4A employees",
            "DIAG T4A-5: Pay_Year vs Date Range mismatch (T4A)",
        ],
    },
    "RL-1": {
        "file": DIAG_DIR / "diag_rl1_discrepancy_finder.sql",
        "diags": [
            "DIAG RL1-1: tc_other_pay (in report, not in our RL-1)",
            "DIAG RL1-2: QC identification mismatch",
            "DIAG RL1-3: QC employee taxes excluded (not 13330)",
            "DIAG RL1-4: Pay_Year vs Date Range mismatch (RL-1)",
            "DIAG RL1-5: Employer taxes on 13330 for QC employees",
        ],
    },
}


def connect():
    cfg = DBConfig.from_env()
    return pyodbc.connect(cfg.connection_string)


def run_sql_file(conn, sql_path, diag_names):
    """Execute a SQL file and collect result sets into DataFrames."""
    sql_text = sql_path.read_text(encoding="utf-8")
    cursor = conn.cursor()
    cursor.execute(sql_text)

    results = {}
    diag_idx = 0

    while True:
        try:
            if cursor.description:
                columns = [desc[0] for desc in cursor.description]
                rows = cursor.fetchall()
                name = (diag_names[diag_idx]
                        if diag_idx < len(diag_names)
                        else f"Result Set {diag_idx}")
                df = pd.DataFrame.from_records(
                    [tuple(r) for r in rows], columns=columns
                )
                results[name] = df
                diag_idx += 1
        except Exception:
            pass

        if not cursor.nextset():
            break

    cursor.close()
    return results


def main():
    # Parse optional form filter from command line
    form_filter = None
    if len(sys.argv) > 1:
        form_filter = sys.argv[1].upper()
        if form_filter not in SQL_FILES:
            print(f"Usage: python {Path(__file__).name} [T4|T4A|RL-1]")
            print("  No argument = run all three forms")
            sys.exit(1)

    conn = connect()
    grand_total = 0

    forms_to_run = (
        {form_filter: SQL_FILES[form_filter]}
        if form_filter
        else SQL_FILES
    )

    for form_name, info in forms_to_run.items():
        sql_file = info["file"]
        diag_names = info["diags"]

        print(f"\n{'#'*100}")
        print(f"#  {form_name} DISCREPANCY DIAGNOSTICS")
        print(f"#  SQL: {sql_file.name}")
        print(f"{'#'*100}")

        results = run_sql_file(conn, sql_file, diag_names)

        form_affected = 0
        for name, df in results.items():
            print(f"\n{'='*100}")
            print(f"  {name}")
            print(f"{'='*100}")
            if len(df) == 0:
                print("  >> NO ROWS — this difference does NOT affect"
                      " any real data.")
            else:
                form_affected += len(df)
                print(f"  >> {len(df)} rows affected")
                print()
                print(df.to_string(index=False))
            print()

        grand_total += form_affected
        status = "CLEAN" if form_affected == 0 else f"{form_affected} ROWS"
        print(f"--- {form_name} SUMMARY: {status} ---\n")

    conn.close()

    print("=" * 100)
    if grand_total == 0:
        print("ALL DIAGNOSTICS CLEAN — no structural differences"
              " found across T4, T4A, RL-1.")
    else:
        print(f"TOTAL ROWS WITH DISCREPANCIES: {grand_total}")
    print("=" * 100)


if __name__ == "__main__":
    main()
