"""Trace CARTELLONE (EID 2005788) RL-1 Box E value through the script pipeline."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import pyodbc
from config import DBConfig

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

EID = 2005788
YEAR = 2025
EOR = 3
RATE = 1.3978

print(f"CARTELLONE (EID={EID}) RL-1 Box E trace")
print("=" * 60)

# 1. Raw tax.Amount AND Amount_Calculated_On from Ps_Eor_Tax (Tax_Type_Id=13330 = QC PIT)
cur.execute(f"""
    SELECT tax.Amount, tax.Amount_Calculated_On,
           tax.Amount * {RATE} AS Amount_CAD,
           tax.Amount / {RATE} AS Amount_div_rate,
           tch.Timecard_Header_Id, tch.Pay_Sheet_Id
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
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND pt.Tax_Type_Id = 13330
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
    ORDER BY tax.Amount DESC""")
rows = cur.fetchall()
total_amt = 0
total_aco = 0
print(f"\n  Raw Ps_Eor_Tax records (Tax_Type_Id=13330):")
print(f"  {'Amount':<12} {'Amt_Calc_On':<14} {'Amt*Rate':<14} {'Amt/Rate':<14} {'TCH_Id':<12} {'PS_Id':<12}")
for r in rows:
    total_amt += float(r[0])
    total_aco += float(r[1]) if r[1] else 0
    print(f"  {r[0]:<12} {r[1]:<14} {r[2]:<14.4f} {r[3]:<14.4f} {r[4]:<12} {r[5]:<12}")

print(f"\n  SUM(Amount) = {total_amt:.2f}")
print(f"  SUM(Amount_Calculated_On) = {total_aco:.2f}")
print(f"  SUM(Amount) * {RATE} = {total_amt * RATE:.4f}")
print(f"  SUM(Amount) / {RATE} = {total_amt / RATE:.4f}")
print(f"  ROUND(SUM(Amount) * {RATE} * 100, 0) = {round(total_amt * RATE * 100)}")
print(f"  ROUND(SUM(Amount) / {RATE} * 100, 0) = {round(total_amt / RATE * 100)}")
print(f"\n  .dat value  = 62960 cents")
print(f"  PM expected = 45009 cents = ${45009/100:.2f}")
print(f"  PM 'last check' = $322.00")

# 2. Check if prior-year exclusion removes any records
cur.execute(f"""
    SELECT COUNT(*)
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
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND pt.Tax_Type_Id = 13330
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND EXISTS (
          SELECT 1 FROM {s}.Tc_Timecard_Header adj
          JOIN {s}.Ps_Pay_Sheet pso
              ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE adj.Is_Deleted = 0
            AND adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
            AND pso.Pay_Year < {YEAR})""")
pye_count = cur.fetchone()[0]
print(f"\n  Prior-year excluded tax records: {pye_count}")

cur.close()
conn.close()
print("\nDone.")
