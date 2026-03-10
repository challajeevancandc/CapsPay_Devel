"""Diagnostic: Run RL-1 for both EORs with DEFAULT parameters and check slip numbers.

This verifies whether both EOR 1 and EOR 3 produce the same starting slip number
when called without explicitly passing @P_Starting_Slip_Number.
"""
import sys
from pathlib import Path

# Add parent dir for imports
sys.path.insert(0, str(Path(__file__).parent.parent))

import pyodbc
from config import DBConfig, SCRIPTS_DIR, RL1_SCRIPT
from dat_parser import parse_dat_output
from sql_runner import (
    read_script, ensure_raw_data_off, ensure_eor_id,
    replace_schema_prefix, execute_sql,
)


def run_rl1_default(eor_id: int):
    """Run RL-1 for given EOR with default @P_Starting_Slip_Number (no override)."""
    sql_path = SCRIPTS_DIR / RL1_SCRIPT
    sql_text = read_script(sql_path)
    sql_text = ensure_raw_data_off(sql_text)
    sql_text = ensure_eor_id(sql_text, eor_id)
    sql_text = replace_schema_prefix(sql_text)
    # NOT overriding @P_Starting_Slip_Number — using script default

    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    try:
        result_sets = execute_sql(conn, sql_text)
    finally:
        conn.close()

    raw_rows = []
    if len(result_sets) > 1:
        for row in result_sets[1]:
            raw_rows.append(str(row[0]))

    data_records, _ = parse_dat_output(raw_rows, "RL-1")

    next_slip = None
    if len(result_sets) > 2 and result_sets[2]:
        next_slip = int(result_sets[2][0][0])

    return data_records, next_slip


def main():
    print("=" * 60)
    print("DIAG: RL-1 Slip Numbers — Both EORs with DEFAULT params")
    print("=" * 60)

    for eor_id in [1, 3]:
        print(f"\n--- EOR {eor_id} ---")
        records, next_slip = run_rl1_default(eor_id)
        if not records:
            print(f"  No records for EOR {eor_id}")
            continue

        first_slip = records[0].get_raw("tax_slip_number_ppr")
        last_slip = records[-1].get_raw("tax_slip_number_ppr")
        print(f"  Record count: {len(records)}")
        print(f"  First slip:   {first_slip}")
        print(f"  Last slip:    {last_slip}")
        print(f"  Next slip:    {next_slip}")

    print("\n" + "=" * 60)
    print("If both EORs show the same first slip, the bug is CONFIRMED.")
    print("=" * 60)


if __name__ == "__main__":
    main()
