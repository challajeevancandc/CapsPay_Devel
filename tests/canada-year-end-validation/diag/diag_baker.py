"""Trace BAKER (EID 2005444) RL-1 Box E value through the script pipeline."""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig

db = DBConfig.from_env()
s = db.schema
conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()

EID = 2005444
YEAR = 2025
EOR = 3
RATE = 1.3978

print(f"BAKER (EID={EID}) RL-1 Box E trace")
print("=" * 60)

# 1. Raw tax.Amount from Ps_Eor_Tax (Tax_Type_Id=13330 = QC PIT)
cur.execute(f"""
    SELECT tax.Amount, tax.Amount * {RATE} AS Amount_CAD,
           tch.Timecard_Header_Id, tch.Pay_Sheet_Id,
           ps.Pay_Year, ig.Invoice_Group_Id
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
total_usd = 0
total_cad = 0
print(f"\n  Raw Ps_Eor_Tax records (Tax_Type_Id=13330):")
print(f"  {'Amount USD':<14} {'Amount CAD':<14} {'TCH_Id':<12} {'PS_Id':<12} {'Year':<6} {'IG_Id':<10}")
for r in rows:
    total_usd += float(r[0])
    total_cad += float(r[1])
    print(f"  {r[0]:<14} {r[1]:<14.4f} {r[2]:<12} {r[3]:<12} {r[4]:<6} {r[5]:<10}")
print(f"  TOTAL: USD={total_usd:.2f}  CAD={total_cad:.4f}")
print(f"  ROUND(CAD * 100, 0) = {round(total_cad * 100)}")
print(f"  .dat value = 17291")
print(f"  PM expected = 16774")
print(f"  PM Excel USD = 120.00")

# 2. Check prior-year exclusions
cur.execute(f"""
    SELECT tax.Amount, tch.Timecard_Header_Id,
           tch.Timecard_Header_Adjusted_From_Id,
           pso.Pay_Year AS orig_pay_year
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    JOIN {s}.Tc_Timecard_Header adj
        ON adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id AND adj.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet pso
        ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id AND pso.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND pt.Tax_Type_Id = 13330
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pso.Pay_Year < {YEAR}""")
pye_rows = cur.fetchall()
print(f"\n  Prior-year adjustment records (original year < {YEAR}):")
if pye_rows:
    pye_total = 0
    for r in pye_rows:
        pye_total += float(r[0])
        print(f"  Amount={r[0]} TCH={r[1]} AdjFrom={r[2]} OrigYear={r[3]}")
    print(f"  TOTAL prior-year USD: {pye_total:.2f}")
    print(f"  If excluded: new total = {total_usd - pye_total:.2f} USD")
    new_cad = (total_usd - pye_total) * RATE
    print(f"  If excluded: new CAD cents = {round(new_cad * 100)}")
else:
    print("  NONE — no prior-year adjustments found")

# 3. Check if there are OTHER tax types for this employee (not just 13330)
cur.execute(f"""
    SELECT pt.Tax_Type_Id, pt.Tax_Type, SUM(tax.Amount) AS total_usd,
           COUNT(*) AS cnt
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
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
    GROUP BY pt.Tax_Type_Id, pt.Tax_Type
    ORDER BY pt.Tax_Type_Id""")
print(f"\n  ALL tax types for BAKER (EID={EID}):")
print(f"  {'Tax_Type_Id':<14} {'Tax_Type':<30} {'Total USD':<14} {'Count':<6}")
for r in cur.fetchall():
    print(f"  {r[0]:<14} {r[1]:<30} {r[2]:<14.2f} {r[3]:<6}")

# 4. Canadian tax types summary (13319+)
print(f"\n  Canadian tax types (Tax_Type_Id >= 13319):")
print(f"  13319 FIT = $1691.00 (Canada Federal Income Tax)")
print(f"  13330 QC PIT = $123.70 (Quebec Provincial - THIS is RL-1 Box E)")
print(f"  PM Excel = $120.00 USD")
print(f"  Difference = $3.70 USD")

cur.close()
conn.close()
print("\nDone.")
