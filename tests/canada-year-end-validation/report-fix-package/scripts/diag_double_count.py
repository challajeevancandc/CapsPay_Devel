"""Diagnostic: Check if V03 Manual Deductions double-counts Ps_Eor_Tax.

For a few sample employees, checks:
1. Does Ps_Eor_Tax have CA employee tax records for them?
2. Does Tc_Timecard_Deduction have Deduction_Class_Id=13 records?
3. Is there overlap (same timecard_header)?

If Ps_Eor_Tax already has records AND Tc_Timecard_Deduction also has records
for the same timecard, then V03 is double-counting.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pyodbc
from config import DBConfig

QUERY = """
SET NOCOUNT ON;
DECLARE @payyear INT = 2025;

-- Q1: Find employees with BOTH Ps_Eor_Tax CA records AND Tc_Timecard_Deduction
-- manual deductions for the same timecard. If rows appear, V03 double-counts.
;WITH auto_tax AS (
    SELECT hed.Timecard_Header_Id, ps.Eor_Employee_Id,
           SUM(pet.Amount) AS auto_amt, COUNT(*) AS auto_rows
    FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
    JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax pet ON pet.Timecard_Header_Id = hed.Timecard_Header_Id
        AND pet.Is_Deleted = 0 AND pet.Is_Employee_Tax = 1
    JOIN CapsPay.Pr_Tax_Type ptt ON ptt.Tax_Type_Id = pet.Tax_Type_Id AND ptt.Country = 'CA'
    WHERE ps.Pay_Year = @payyear AND ps.Is_Deleted = 0
    GROUP BY hed.Timecard_Header_Id, ps.Eor_Employee_Id
),
manual_ded AS (
    SELECT hed.Timecard_Header_Id, ps.Eor_Employee_Id,
           SUM(tcd.Amount) AS manual_amt, COUNT(*) AS manual_rows
    FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
    JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Deduction tcd ON tcd.Timecard_Header_Id = hed.Timecard_Header_Id
        AND tcd.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Type dty ON dty.Deduction_Type_Id = tcd.Deduction_Type_Id
        AND dty.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
    JOIN CapsPay.Pr_Tax_Type pt2 ON pt2.Country = 'CA'
        AND pt2.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
                            ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
    WHERE ps.Pay_Year = @payyear AND ps.Is_Deleted = 0
    GROUP BY hed.Timecard_Header_Id, ps.Eor_Employee_Id
)
SELECT TOP 20
    a.Eor_Employee_Id, empm.Last_Name,
    a.Timecard_Header_Id,
    a.auto_amt, a.auto_rows,
    m.manual_amt, m.manual_rows
FROM auto_tax a
JOIN manual_ded m ON m.Timecard_Header_Id = a.Timecard_Header_Id
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = a.Eor_Employee_Id
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
ORDER BY m.manual_amt DESC;
"""

QUERY_16_EMPLOYEES = """
SET NOCOUNT ON;
-- Q2: For the 16 manual-deduction-only employees, check if Ps_Eor_Tax has ANY CA records
;WITH emp_auto AS (
    SELECT ps.Eor_Employee_Id,
           SUM(pet.Amount) AS auto_total, COUNT(*) AS auto_recs
    FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
    JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax pet ON pet.Timecard_Header_Id = hed.Timecard_Header_Id
        AND pet.Is_Deleted = 0 AND pet.Is_Employee_Tax = 1
    JOIN CapsPay.Pr_Tax_Type ptt ON ptt.Tax_Type_Id = pet.Tax_Type_Id AND ptt.Country = 'CA'
    WHERE ps.Pay_Year = 2025 AND ps.Is_Deleted = 0
        AND ps.Eor_Employee_Id IN (
            1319696,1493276,1563856,1617242,1633789,1738492,1740881,1751225,
            1806272,1832839,1858994,1942241,1961842,1990540,1992583,1997611)
    GROUP BY ps.Eor_Employee_Id
),
emp_manual AS (
    SELECT ps.Eor_Employee_Id,
           SUM(tcd.Amount) AS manual_total, COUNT(*) AS manual_recs
    FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
    JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Deduction tcd ON tcd.Timecard_Header_Id = hed.Timecard_Header_Id
        AND tcd.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Type dty ON dty.Deduction_Type_Id = tcd.Deduction_Type_Id
        AND dty.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
    JOIN CapsPay.Pr_Tax_Type pt2 ON pt2.Country = 'CA'
        AND pt2.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
                            ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
    WHERE ps.Pay_Year = 2025 AND ps.Is_Deleted = 0
        AND ps.Eor_Employee_Id IN (
            1319696,1493276,1563856,1617242,1633789,1738492,1740881,1751225,
            1806272,1832839,1858994,1942241,1961842,1990540,1992583,1997611)
    GROUP BY ps.Eor_Employee_Id
)
SELECT e.Eor_Employee_Id, empm.Last_Name,
       ISNULL(a.auto_recs, 0) AS auto_recs,
       ISNULL(a.auto_total, 0) AS auto_total_usd,
       ISNULL(m.manual_recs, 0) AS manual_recs,
       ISNULL(m.manual_total, 0) AS manual_total_usd
FROM (SELECT DISTINCT Eor_Employee_Id FROM CapsPay.Ps_Pay_Sheet
      WHERE Eor_Employee_Id IN (
          1319696,1493276,1563856,1617242,1633789,1738492,1740881,1751225,
          1806272,1832839,1858994,1942241,1961842,1990540,1992583,1997611)
     ) e
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = e.Eor_Employee_Id
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
LEFT JOIN emp_auto a ON a.Eor_Employee_Id = e.Eor_Employee_Id
LEFT JOIN emp_manual m ON m.Eor_Employee_Id = e.Eor_Employee_Id
WHERE ISNULL(a.auto_recs, 0) > 0 OR ISNULL(m.manual_recs, 0) > 0
ORDER BY e.Eor_Employee_Id;
"""


def main():
    conn = pyodbc.connect(DBConfig.from_env().connection_string)
    cur = conn.cursor()

    print("=" * 100)
    print("DIAGNOSTIC: Double-counting check for V03 Manual Deductions")
    print("=" * 100)

    # Query 1: Employees with BOTH auto tax and manual deductions on same timecard
    print("\n--- Q1: Timecards with BOTH Ps_Eor_Tax AND Tc_Timecard_Deduction ---")
    print("(If any rows appear, V03 is double-counting for these timecards)\n")
    cur.execute(QUERY)
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    print(f"{'EmpId':<10} {'LastName':<20} {'TcHdrId':<12} "
          f"{'Auto$':<12} {'AutoRows':<10} {'Manual$':<12} {'ManRows':<10}")
    print("-" * 90)
    for r in rows:
        print(f"{r[0]:<10} {str(r[1]):<20} {r[2]:<12} "
              f"{float(r[3]):<12.2f} {r[4]:<10} {float(r[5]):<12.2f} {r[6]:<10}")
    if not rows:
        print("  (no rows — no overlap found)")
    else:
        print(f"\n  FOUND {len(rows)} timecards with BOTH sources → V03 IS double-counting!")

    # Query 2: The 16 employees — do they have Ps_Eor_Tax records?
    print(f"\n--- Q2: The 16 manual-deduction-only employees ---")
    print("(Expect auto_tax_records=0 for these employees)\n")
    cur.execute(QUERY_16_EMPLOYEES)
    cols2 = [d[0] for d in cur.description]
    rows2 = cur.fetchall()
    print(f"{'EmpId':<10} {'LastName':<20} {'AutoRecs':<10} "
          f"{'Auto$':<12} {'ManRecs':<10} {'Manual$':<12}")
    print("-" * 80)
    for r in rows2:
        flag = " *** HAS AUTO TAX!" if r[2] > 0 else ""
        print(f"{r[0]:<10} {str(r[1]):<20} {r[2]:<10} "
              f"{float(r[3]):<12.2f} {r[4]:<10} {float(r[5]):<12.2f}{flag}")
    if not rows2:
        print("  (no rows found)")

    cur.close()
    conn.close()
    print(f"\n{'=' * 100}")
    print("DIAGNOSTIC COMPLETE")
    print("=" * 100)


if __name__ == "__main__":
    main()
