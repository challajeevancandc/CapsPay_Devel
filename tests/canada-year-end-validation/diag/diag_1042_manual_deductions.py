"""Diagnostic: Check if any NRA employees have manual deductions (Deduction_Class_Id=13).

If they do, the 1042-S script is missing those tax amounts from Box 7A.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))

import pyodbc
from config import DBConfig

def main():
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)

    sql = """
    SELECT
        ee.Eor_Employee_Id,
        ee.Employee_Type_Id,
        empm.First_Name,
        empm.Last_Name,
        COUNT(*) AS manual_ded_count,
        SUM(tcd.Amount) AS manual_ded_total
    FROM CapsPay.Eo_Eor_Employee ee
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = ee.Eor_Employee_Id
               AND ps.Is_Deleted = 0
               AND ps.Pay_Year = 2025
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
               AND ig.Is_Sent_To_Accounting = 1
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Deduction tcd
            ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        JOIN CapsPay.Pr_Deduction_Type dedtype
            ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id
               AND dedtype.Is_Deleted = 0
               AND dedtype.Deduction_Class_Id = 13
    WHERE ee.Is_Deleted = 0
          AND ee.Employee_Type_Id IN (3, 13)
    GROUP BY ee.Eor_Employee_Id, ee.Employee_Type_Id,
             empm.First_Name, empm.Last_Name
    ORDER BY manual_ded_total DESC;
    """

    cursor = conn.cursor()
    cursor.execute(sql)
    rows = cursor.fetchall()
    cursor.close()
    conn.close()

    print("=" * 70)
    print("NRA Employees (Type 3, 13) with Manual Deductions (Class 13)")
    print("=" * 70)

    if not rows:
        print("\nNONE FOUND — no manual deductions for NRA employees.")
        print("FIX-12 is NOT needed.")
        return

    print(f"\nFound {len(rows)} NRA employees with manual deductions:\n")
    print(f"{'EorEmpId':<12} {'Type':<6} {'Name':<30} {'Count':<8} {'Total':>12}")
    print("-" * 70)
    for row in rows:
        print(f"{row[0]:<12} {row[1]:<6} {row[2]} {row[3]:<20} {row[4]:<8} {row[5]:>12.2f}")

    print("\nFIX-12 IS NEEDED — these amounts are missing from 1042-S Box 7A!")


if __name__ == "__main__":
    main()
