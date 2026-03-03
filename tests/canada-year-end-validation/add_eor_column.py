"""One-time migration: insert Eor_Id as column B in PM Excel test cases.

Reads all Eor_Employee_Ids from column A, queries the DB for their EOR,
inserts column B with the result, and saves the file.

Usage:
    python add_eor_column.py
"""
import sys
from pathlib import Path

import openpyxl
import pyodbc

from config import DBConfig

EXCEL_PATH = Path(__file__).parent / "Canada YE Test Cases.xlsx"
SHEET_NAME = "Test Cases Sent to Roman"


def lookup_eor_ids(conn, employee_ids):
    """Query DB for Eor_Id of each Eor_Employee_Id via Invoice_Group."""
    schema = DBConfig.from_env().schema
    eid_csv = ",".join(str(e) for e in employee_ids)
    cur = conn.cursor()
    cur.execute(f"""
        SELECT DISTINCT emp.Eor_Employee_Id, ig.Eor_Id
        FROM {schema}.Eo_Eor_Employee emp
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        WHERE emp.Eor_Employee_Id IN ({eid_csv})""")
    result = {}
    for row in cur.fetchall():
        result[row[0]] = row[1]
    cur.close()
    return result


def main():
    if not EXCEL_PATH.exists():
        print(f"ERROR: Excel file not found: {EXCEL_PATH}")
        sys.exit(1)

    wb = openpyxl.load_workbook(EXCEL_PATH)
    ws = wb[SHEET_NAME]

    # Collect employee IDs from column A (skip header row 1)
    employee_ids = set()
    for row_idx in range(2, ws.max_row + 1):
        val = ws.cell(row=row_idx, column=1).value
        if val is not None:
            employee_ids.add(int(val))

    if not employee_ids:
        print("No employee IDs found in column A.")
        sys.exit(1)

    print(f"Found {len(employee_ids)} unique employee IDs in Excel.")

    # Query DB for EOR mapping
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    eor_map = lookup_eor_ids(conn, employee_ids)
    conn.close()

    print(f"DB returned EOR for {len(eor_map)} employees:")
    for eid, eor in sorted(eor_map.items()):
        print(f"  EID {eid} -> EOR {eor}")

    missing = employee_ids - set(eor_map)
    if missing:
        print(f"WARNING: No EOR found for EIDs: {missing}")

    # Insert column B (shifts existing B+ right)
    ws.insert_cols(2)
    ws.cell(row=1, column=2, value="Eor_Id")

    # Populate column B from DB lookup
    for row_idx in range(2, ws.max_row + 1):
        eid = ws.cell(row=row_idx, column=1).value
        if eid is not None:
            eor = eor_map.get(int(eid))
            ws.cell(row=row_idx, column=2, value=eor)

    wb.save(EXCEL_PATH)
    print(f"\nSaved: {EXCEL_PATH}")
    print("Column B (Eor_Id) inserted successfully.")


if __name__ == "__main__":
    main()
