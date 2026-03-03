"""Trace CAMPBELL (EID 1955418) T4 Box 22 BC value through the script pipeline."""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

EID = 1955418
YEAR = 2025
RATE = 1.3978

print(f"CAMPBELL (EID={EID}) T4 Box 22 BC trace")
print("=" * 60)

# 1. What EOR(s) does CAMPBELL have pay sheets under?
cur.execute(f"""
    SELECT ig.Eor_Id, COUNT(*) AS ps_count,
           SUM(CASE WHEN ig.Is_Sent_To_Accounting = 1 THEN 1 ELSE 0 END) AS sent_count
    FROM {s}.Ps_Pay_Sheet ps
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ps.Is_Deleted = 0
    GROUP BY ig.Eor_Id
    ORDER BY ig.Eor_Id""")
print(f"\n  Pay sheets by EOR:")
for r in cur.fetchall():
    print(f"  EOR={r[0]}: {r[1]} pay sheets ({r[2]} sent to accounting)")

# 2. ALL Canadian tax records (Tax_Type_Id >= 13319) for ANY EOR
cur.execute(f"""
    SELECT ig.Eor_Id, pt.Tax_Type_Id, pt.Tax_Type,
           SUM(tax.Amount) AS total_usd, COUNT(*) AS cnt
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR}
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Tax_Type_Id >= 13319
    GROUP BY ig.Eor_Id, pt.Tax_Type_Id, pt.Tax_Type
    ORDER BY ig.Eor_Id, pt.Tax_Type_Id""")
rows = cur.fetchall()
print(f"\n  Canadian tax records (any EOR):")
print(f"  {'EOR':<6} {'Tax_Type_Id':<14} {'Tax_Type':<30} {'Total USD':<14} {'Count':<6}")
if rows:
    for r in rows:
        print(f"  {r[0]:<6} {r[1]:<14} {r[2]:<30} {r[3]:<14.2f} {r[4]:<6}")
else:
    print("  NONE — zero Canadian tax records for any EOR!")

# 3. ALL tax records for EOR=1 (any tax type, to see what exists)
cur.execute(f"""
    SELECT pt.Tax_Type_Id, pt.Tax_Type,
           SUM(tax.Amount) AS total_usd, COUNT(*) AS cnt
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = 3
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
    GROUP BY pt.Tax_Type_Id, pt.Tax_Type
    ORDER BY pt.Tax_Type_Id""")
rows = cur.fetchall()
print(f"\n  ALL tax records for EOR=1:")
print(f"  {'Tax_Type_Id':<14} {'Tax_Type':<30} {'Total USD':<14} {'Count':<6}")
fit_total = 0
bc_pit = 0
if rows:
    for r in rows:
        print(f"  {r[0]:<14} {r[1]:<30} {r[2]:<14.2f} {r[3]:<6}")
        if r[0] == 13319:
            fit_total = float(r[2])
        if r[0] == 13321:
            bc_pit = float(r[2])
else:
    print("  NONE — zero tax records for EOR=1!")

# 4. Gross wages by project location for EOR=1 (CA only)
cur.execute(f"""
    SELECT tcg.Work_State,
           SUM(tcg.G_Gross) AS gross_usd
    FROM {s}.Tc_Timecard_Gross tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = 3
      AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND projloc.Country = 'CA'
    GROUP BY tcg.Work_State
    ORDER BY tcg.Work_State""")
rows = cur.fetchall()
total_gross = 0
bc_gross = 0
print(f"\n  CA gross wages by province (EOR=1):")
print(f"  {'Province':<10} {'Gross USD':<14}")
if rows:
    for r in rows:
        g = float(r[1])
        total_gross += g
        if r[0] == 'BC':
            bc_gross = g
        print(f"  {r[0]:<10} {r[1]:<14.2f}")
    print(f"  TOTAL CA gross: ${total_gross:.2f}")
else:
    print("  NONE — zero CA gross records for EOR=1!")

# 5. Summary calculation
if fit_total > 0 and total_gross > 0 and bc_gross > 0:
    bc_ratio = bc_gross / total_gross
    prorated_fit = fit_total * bc_ratio
    box22_bc = bc_pit + prorated_fit
    box22_cents = round(box22_bc * RATE * 100)
    print(f"\n  CALCULATION:")
    print(f"  BC PIT = ${bc_pit:.2f}")
    print(f"  FIT total = ${fit_total:.2f}")
    print(f"  BC ratio = ${bc_gross:.2f} / ${total_gross:.2f} = {bc_ratio:.6f}")
    print(f"  Prorated FIT for BC = ${prorated_fit:.2f}")
    print(f"  Box 22 BC = ${bc_pit:.2f} + ${prorated_fit:.2f} = ${box22_bc:.2f} USD")
    print(f"  CAD cents = ROUND(${box22_bc:.2f} x {RATE} x 100) = {box22_cents}")
    print(f"  .dat value = 22159")
    print(f"  PM expected = 6558")

cur.close()
conn.close()
print("\nDone.")
