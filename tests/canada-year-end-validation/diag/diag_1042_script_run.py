"""Diagnostic: Run the 1042 script and show what happens at each stage."""
import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import pyodbc
from config import DBConfig
from conftest_1042 import _read_and_prepare_script

cfg = DBConfig.from_env()
eor_id = 1

print(f"=== Running 1042 script for EOR {eor_id} ===")
sql_text = _read_and_prepare_script(eor_id)

# Show first 500 chars to verify EOR substitution
print(f"\nFirst 500 chars of prepared SQL:")
print(sql_text[:500])
print("...")

conn = pyodbc.connect(cfg.connection_string)
cursor = conn.cursor()

try:
    print("\nExecuting SQL...")
    cursor.execute(sql_text)
    print("Execute succeeded.")

    # RS0
    rs_index = 0
    while True:
        print(f"\n--- Result Set {rs_index} ---")
        if cursor.description:
            cols = [desc[0] for desc in cursor.description]
            print(f"Columns ({len(cols)}): {cols[:5]}{'...' if len(cols) > 5 else ''}")
            rows = cursor.fetchall()
            print(f"Row count: {len(rows)}")
            if rows and len(rows) <= 3:
                for r in rows:
                    print(f"  {list(r[:5])}")
            elif rows:
                print(f"  First row: {list(rows[0][:5])}")
        else:
            print("No description (no result set)")

        rs_index += 1
        if not cursor.nextset():
            print(f"\nNo more result sets after RS{rs_index - 1}")
            break

except Exception as e:
    print(f"\nERROR: {type(e).__name__}: {e}")

finally:
    cursor.close()
    conn.close()

print("\nDone.")
