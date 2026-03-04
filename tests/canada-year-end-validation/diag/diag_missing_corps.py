"""Diagnose why T4A corporations are missing from .dat output.

Checks:
1. What corp names are in the .dat file
2. What corp names are in the DB for the EOR
3. Whether the PM Excel employee IDs have valid corp mappings
4. Whether those employees have timecards in the expected EOR
"""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig
from pm_cases import load_pm_cases

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

# 1. Get T4A PM cases
t4a_cases = [c for c in load_pm_cases() if c.form == "T4A"]
print("=== T4A PM Cases from Excel ===")
for c in t4a_cases:
    print(f"  EID={c.eor_employee_id} EOR={c.eor_id} {c.last_name}")

# 2. For each T4A employee, trace the full chain
print("\n=== Employee -> Corp -> Corp Name Chain ===")
for c in t4a_cases:
    eid = c.eor_employee_id
    cur.execute(f"""
        SELECT emp.Eor_Employee_Id,
               emp.Eor_Loan_Out_Corp_Id,
               emp.Employee_Type_Id,
               loc.Corp_Name,
               UPPER(loc.Corp_Name) AS upper_name,
               loc.Fed_Id
        FROM {s}.Eo_Eor_Employee emp
        LEFT JOIN {s}.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
        WHERE emp.Eor_Employee_Id = {eid}""")
    rows = cur.fetchall()
    if not rows:
        print(f"  EID {eid} ({c.last_name}): NOT FOUND IN DB!")
        continue
    for r in rows:
        print(f"  EID={r[0]} CorpId={r[1]} EmpType={r[2]} "
              f"Corp={r[3]} Upper={r[4]} FedId={r[5]}")

# 3. Check what corp names the corp_name_map would produce for EOR 1
print("\n=== Corp Name Map for EOR 1 (T4A employees with Employee_Type_Id=2) ===")
cur.execute(f"""
    SELECT DISTINCT loc.Eor_Loan_Out_Corp_Id,
           UPPER(loc.Corp_Name) AS corp_name,
           loc.Fed_Id
    FROM {s}.Eo_Eor_Loan_Out_Corp loc
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ig.Eor_Id = 1 AND emp.Employee_Type_Id = 2""")
for r in cur.fetchall():
    print(f"  CorpId={r[0]} Name={r[1]} FedId={r[2]}")

# 4. Check timecards for each T4A employee in their EOR
print("\n=== Timecard Count per T4A Employee ===")
for c in t4a_cases:
    eid = c.eor_employee_id
    cur.execute(f"""
        SELECT COUNT(*) AS tc_count,
               COUNT(DISTINCT ig.Eor_Id) AS eor_count,
               STRING_AGG(CAST(ig.Eor_Id AS VARCHAR), ',') AS eors
        FROM {s}.Tc_Timecard_Header tch
        JOIN {s}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
        JOIN {s}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        WHERE tch.Eor_Employee_Id = {eid}
            AND tch.Is_Deleted = 0
            AND ps.Pay_Year = 2025""")
    r = cur.fetchone()
    print(f"  EID={eid} ({c.last_name}): {r[0]} timecards, "
          f"{r[1]} distinct EORs, EORs=[{r[2]}]")

# 5. Check what's actually in the T4A .dat for EOR 1
print("\n=== T4A .dat recipient names (from latest EOR 1 run) ===")
from pathlib import Path
from dat_parser import parse_dat_output
output_dir = Path(__file__).parent / "output"
dat_files = sorted(output_dir.glob("*T4A*file1*.dat"))
if dat_files:
    latest = dat_files[-1]
    with open(latest) as f:
        raw_rows = [line.rstrip('\n') for line in f]
    data_recs, _ = parse_dat_output(raw_rows, "T4A")
    corps_in_dat = set()
    for rec in data_recs:
        corp = rec.get_text("recipient_last_name")
        corps_in_dat.add(corp)
    print(f"  File: {latest.name}")
    print(f"  {len(data_recs)} data records, {len(corps_in_dat)} unique corps:")
    for corp in sorted(corps_in_dat):
        print(f"    {corp}")

# 6. Check EOR 3 T4A if exists
dat_files2 = sorted(output_dir.glob("*T4A*file2*.dat"))
if dat_files2:
    latest2 = dat_files2[-1]
    with open(latest2) as f:
        raw_rows2 = [line.rstrip('\n') for line in f]
    data_recs2, _ = parse_dat_output(raw_rows2, "T4A")
    corps2 = set()
    for rec in data_recs2:
        corp = rec.get_text("recipient_last_name")
        corps2.add(corp)
    print(f"\n  EOR 3 file: {latest2.name}")
    print(f"  {len(data_recs2)} data records, {len(corps2)} unique corps:")
    for corp in sorted(corps2):
        print(f"    {corp}")

# 7. _eid_to_corp_name chain for missing corps
print("\n=== EID -> Corp ID -> Corp Name for T4A cases ===")
t4a_eids = [c.eor_employee_id for c in t4a_cases]
eid_csv = ",".join(str(e) for e in t4a_eids)
cur.execute(f"""
    SELECT ee.Eor_Employee_Id, ee.Eor_Loan_Out_Corp_Id
    FROM {s}.Eo_Eor_Employee ee
    WHERE ee.Eor_Employee_Id IN ({eid_csv})
      AND ee.Eor_Loan_Out_Corp_Id IS NOT NULL""")
eid_to_corp_id = {}
for r in cur.fetchall():
    eid_to_corp_id[r[0]] = r[1]
    print(f"  EID {r[0]} -> CorpId {r[1]}")

# Now check if those corp IDs are in the corp_name_map
corp_ids = set(eid_to_corp_id.values())
if corp_ids:
    cid_csv = ",".join(str(c) for c in corp_ids)
    cur.execute(f"""
        SELECT DISTINCT loc.Eor_Loan_Out_Corp_Id, UPPER(loc.Corp_Name)
        FROM {s}.Eo_Eor_Loan_Out_Corp loc
        JOIN {s}.Eo_Eor_Employee emp
            ON emp.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id
        JOIN {s}.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
        JOIN {s}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        WHERE loc.Eor_Loan_Out_Corp_Id IN ({cid_csv})
            AND emp.Employee_Type_Id = 2""")
    print("\n  Corp IDs in corp_name_map (with EOR filter removed):")
    for r in cur.fetchall():
        print(f"    CorpId={r[0]} -> {r[1]}")

    # Check with EOR filter
    for eor_id in [1, 3]:
        cur.execute(f"""
            SELECT DISTINCT loc.Eor_Loan_Out_Corp_Id, UPPER(loc.Corp_Name)
            FROM {s}.Eo_Eor_Loan_Out_Corp loc
            JOIN {s}.Eo_Eor_Employee emp
                ON emp.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id
            JOIN {s}.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
            JOIN {s}.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
            WHERE loc.Eor_Loan_Out_Corp_Id IN ({cid_csv})
                AND ig.Eor_Id = {eor_id}
                AND emp.Employee_Type_Id = 2""")
        rows = cur.fetchall()
        print(f"\n  With ig.Eor_Id = {eor_id}:")
        if rows:
            for r in rows:
                print(f"    CorpId={r[0]} -> {r[1]}")
        else:
            print(f"    (none)")

cur.close()
conn.close()
