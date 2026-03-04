"""Get real names from dev DB for all PM test failure cases."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import pyodbc
from config import DBConfig

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

print("PM Failure Cases — Employee/Corp Names in Dev DB")
print("=" * 70)

# T4 failures (employees)
print("\n--- T4 ---")
for label, eid in [("CAMPBELL", 1955418)]:
    cur.execute(f"""
        SELECT UPPER(em.Last_Name), UPPER(em.First_Name)
        FROM {s}.Eo_Eor_Employee emp
        JOIN {s}.Eo_Eor_Employee_Master em
            ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        WHERE emp.Eor_Employee_Id = {eid}""")
    row = cur.fetchone()
    if row:
        print(f"  {label} (EID={eid}): {row[0].strip()}, {row[1].strip()}")
    else:
        print(f"  {label} (EID={eid}): NOT FOUND")

# T4A failures (corporations — need Eor_Loan_Out_Corp via employee)
print("\n--- T4A ---")
for label, eid in [("9TWENTYFOUR", 1748567), ("ARIKA FILMS", 1247509)]:
    cur.execute(f"""
        SELECT emp.Eor_Loan_Out_Corp_Id,
               UPPER(loc.Corp_Name), loc.Fed_Id
        FROM {s}.Eo_Eor_Employee emp
        JOIN {s}.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
        WHERE emp.Eor_Employee_Id = {eid}""")
    row = cur.fetchone()
    if row:
        print(f"  {label} (EID={eid}): CorpId={row[0]}, Name={row[1].strip()}, BN={row[2]}")
    else:
        print(f"  {label} (EID={eid}): NOT FOUND")

# RL-1 failures (employees)
print("\n--- RL-1 ---")
for label, eid in [("BAKER", 2005444), ("CARTELLONE", 2005788)]:
    cur.execute(f"""
        SELECT UPPER(em.Last_Name), UPPER(em.First_Name)
        FROM {s}.Eo_Eor_Employee emp
        JOIN {s}.Eo_Eor_Employee_Master em
            ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        WHERE emp.Eor_Employee_Id = {eid}""")
    row = cur.fetchone()
    if row:
        print(f"  {label} (EID={eid}): {row[0].strip()}, {row[1].strip()}")
    else:
        print(f"  {label} (EID={eid}): NOT FOUND")

cur.close()
conn.close()
print("\nDone.")
