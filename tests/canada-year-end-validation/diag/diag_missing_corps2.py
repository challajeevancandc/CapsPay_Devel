"""Trace WHERE 2 missing corps get dropped in T4A script pipeline.

Checks each filter condition from CPY-4471 for EIDs 1699835 and 1754772.
"""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

EIDS = [1699835, 1754772]
EID_CSV = ",".join(str(e) for e in EIDS)
YEAR = 2025
EOR = 1

print("=== CHECK 1: Do these employees have Tc_Timecard_Gross with CA? ===")
cur.execute(f"""
    SELECT ps.Eor_Employee_Id, COUNT(*) AS cnt
    FROM {s}.Tc_Timecard_Gross tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id IN ({EID_CSV})
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND ig.Is_Sent_To_Accounting = 1
      AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
      AND projloc.Country = 'CA'
    GROUP BY ps.Eor_Employee_Id""")
rows = cur.fetchall()
if rows:
    for r in rows:
        print(f"  EID {r[0]}: {r[1]} CA gross records")
else:
    print("  NONE — no Tc_Timecard_Gross with CA for these employees")

print("\n=== CHECK 2: Do they have Tc_Expense with CA? ===")
cur.execute(f"""
    SELECT ps.Eor_Employee_Id, COUNT(*) AS cnt
    FROM {s}.Tc_Expense tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id IN ({EID_CSV})
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND ig.Is_Sent_To_Accounting = 1
      AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
      AND projloc.Country = 'CA'
    GROUP BY ps.Eor_Employee_Id""")
rows = cur.fetchall()
if rows:
    for r in rows:
        print(f"  EID {r[0]}: {r[1]} CA expense records")
else:
    print("  NONE — no Tc_Expense with CA for these employees")

print("\n=== CHECK 3: Do they have Tc_Other_Pay with CA? ===")
cur.execute(f"""
    SELECT ps.Eor_Employee_Id, COUNT(*) AS cnt
    FROM {s}.Tc_Other_Pay tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tch.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id IN ({EID_CSV})
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND ig.Is_Sent_To_Accounting = 1
      AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
      AND projloc.Country = 'CA'
    GROUP BY ps.Eor_Employee_Id""")
rows = cur.fetchall()
if rows:
    for r in rows:
        print(f"  EID {r[0]}: {r[1]} CA other_pay records")
else:
    print("  NONE — no Tc_Other_Pay with CA for these employees")

print("\n=== CHECK 4: What Eor_Loan_Out_Corp_Id do their pay sheets have? ===")
cur.execute(f"""
    SELECT DISTINCT ps.Eor_Employee_Id, ps.Eor_Loan_Out_Corp_Id,
           emp.Eor_Loan_Out_Corp_Id AS emp_corp_id
    FROM {s}.Ps_Pay_Sheet ps
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id IN ({EID_CSV})
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND ps.Is_Deleted = 0""")
for r in cur.fetchall():
    match = "MATCH" if r[1] == r[2] else "MISMATCH"
    print(f"  EID {r[0]}: ps.CorpId={r[1]} emp.CorpId={r[2]} [{match}]")

print("\n=== CHECK 5: Employee_Type_Id for these employees ===")
cur.execute(f"""
    SELECT Eor_Employee_Id, Employee_Type_Id
    FROM {s}.Eo_Eor_Employee
    WHERE Eor_Employee_Id IN ({EID_CSV})""")
for r in cur.fetchall():
    print(f"  EID {r[0]}: Employee_Type_Id={r[1]}")

print("\n=== CHECK 6: Last_Name != 'Test' filter ===")
cur.execute(f"""
    SELECT emp.Eor_Employee_Id, empm.Last_Name
    FROM {s}.Eo_Eor_Employee emp
    JOIN {s}.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    WHERE emp.Eor_Employee_Id IN ({EID_CSV})""")
for r in cur.fetchall():
    print(f"  EID {r[0]}: Last_Name='{r[1]}'")

print("\n=== CHECK 7: Prior-year exclusion check ===")
cur.execute(f"""
    SELECT ps.Eor_Employee_Id, COUNT(*) AS excluded_count
    FROM {s}.Tc_Timecard_Header tch
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id IN ({EID_CSV})
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND tch.Is_Deleted = 0
      AND EXISTS (
          SELECT 1 FROM {s}.Tc_Timecard_Header tcho
          JOIN {s}.Ps_Pay_Sheet pso
              ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tcho.Is_Deleted = 0
            AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
            AND pso.Pay_Year < {YEAR})
    GROUP BY ps.Eor_Employee_Id""")
rows = cur.fetchall()
if rows:
    for r in rows:
        print(f"  EID {r[0]}: {r[1]} timecards excluded by prior-year filter")
else:
    print("  NONE excluded by prior-year filter")

print("\n=== CHECK 8: Total timecards breakdown by detail table ===")
for table, col in [("Tc_Timecard_Gross", "tcg"), ("Tc_Expense", "tcg"),
                    ("Tc_Other_Pay", "tcg")]:
    loc_col = "tch" if table == "Tc_Other_Pay" else "tcg"
    cur.execute(f"""
        SELECT ps.Eor_Employee_Id,
               COUNT(*) AS total,
               SUM(CASE WHEN projloc.Country = 'CA' THEN 1 ELSE 0 END) AS ca_count,
               SUM(CASE WHEN projloc.Country != 'CA' THEN 1 ELSE 0 END) AS non_ca
        FROM {s}.{table} tcg
        JOIN {s}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
        JOIN {s}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
        JOIN {s}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        JOIN {s}.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = {loc_col}.Project_Location_Id
            AND projloc.Is_Deleted = 0
        WHERE ps.Eor_Employee_Id IN ({EID_CSV})
          AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
          AND tcg.Is_Deleted = 0
        GROUP BY ps.Eor_Employee_Id""")
    rows = cur.fetchall()
    print(f"  {table}:")
    if rows:
        for r in rows:
            print(f"    EID {r[0]}: total={r[1]} CA={r[2]} non-CA={r[3]}")
    else:
        print(f"    NONE for these employees")

cur.close()
conn.close()
print("\nDone.")
