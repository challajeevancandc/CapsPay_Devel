"""CAMPBELL (EID 1955418) T4 Box 22 — ALL provinces breakdown."""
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
EOR = 3
RATE = 1.3978

# Province code mapping: Tax_Type_Id → province
PROV_MAP = {
    13320: "AB", 13321: "BC", 13322: "MB", 13323: "NB",
    13324: "NS", 13326: "ON", 13328: "PE", 13330: "QC",
    13331: "SK",
}

print(f"CAMPBELL (EID={EID}) T4 Box 22 — ALL provinces")
print("=" * 70)

# 1. PIT per province
cur.execute(f"""
    SELECT tax.Tax_Type_Id, SUM(tax.Amount) AS total_usd
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND tax.Tax_Type_Id BETWEEN 13320 AND 13331
    GROUP BY tax.Tax_Type_Id
    ORDER BY tax.Tax_Type_Id""")
pit_by_prov = {}
for r in cur.fetchall():
    prov = PROV_MAP.get(r[0], f"?{r[0]}")
    pit_by_prov[prov] = float(r[1])

# 2. FIT total
cur.execute(f"""
    SELECT SUM(tax.Amount) AS total_fit
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = {EID}
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND tax.Is_Deleted = 0 AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND tax.Tax_Type_Id = 13319""")
fit_total = float(cur.fetchone()[0])

# 3. Gross wages per province
cur.execute(f"""
    SELECT tcg.Work_State, SUM(tcg.G_Gross) AS gross_usd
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
      AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR}
      AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND projloc.Country = 'CA'
    GROUP BY tcg.Work_State
    ORDER BY tcg.Work_State""")
gross_by_prov = {}
total_gross = 0
for r in cur.fetchall():
    gross_by_prov[r[0]] = float(r[1])
    total_gross += float(r[1])

# 4. PM Excel values (from diagnostic output — only BC had tax)
pm_tax_usd = {"BC": 46.92}

# 5. Print full breakdown
print(f"\n  FIT total = ${fit_total:.2f} USD")
print(f"  Total CA gross = ${total_gross:.2f} USD")
print(f"  Exchange rate = {RATE}")
print()

all_provs = sorted(set(list(pit_by_prov.keys()) + list(gross_by_prov.keys())))

print(f"  {'Prov':<6} {'PIT USD':<12} {'Gross USD':<12} {'Share':<8} "
      f"{'Pror FIT':<12} {'Box22 USD':<12} {'Box22 cents':<12} {'PM USD':<10} {'PM cents':<10}")
print(f"  {'-'*6} {'-'*12} {'-'*12} {'-'*8} {'-'*12} {'-'*12} {'-'*12} {'-'*10} {'-'*10}")

total_box22_cents = 0
for prov in all_provs:
    pit = pit_by_prov.get(prov, 0)
    gross = gross_by_prov.get(prov, 0)
    share = gross / total_gross if total_gross > 0 else 0
    prorated_fit = fit_total * share
    box22_usd = pit + prorated_fit
    box22_cents = round(box22_usd * RATE * 100)
    total_box22_cents += box22_cents
    pm_usd = pm_tax_usd.get(prov, None)
    pm_cents = round(pm_usd * RATE * 100) if pm_usd else "N/A"
    pm_str = f"${pm_usd:.2f}" if pm_usd else "N/A"
    print(f"  {prov:<6} ${pit:<11.2f} ${gross:<11.2f} {share:<8.4f} "
          f"${prorated_fit:<11.2f} ${box22_usd:<11.2f} {box22_cents:<12} "
          f"{pm_str:<10} {pm_cents:<10}")

print(f"\n  Total Box 22 all provinces (global proration) = {total_box22_cents} cents")
print(f"  NOTE: Script does per-pay-sheet proration, so .dat values will differ slightly")

cur.close()
conn.close()
print("\nDone.")
