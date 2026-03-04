"""Diagnostic: per-Timecard_Header FIT proration (matching script granularity).

The script prorates FIT at Timecard_Header level, not Pay_Sheet level.
This diagnostic tests whether matching that granularity eliminates the
12 mismatches from approach A.

Script chain (CPY-4473 lines 256-408):
  1. gross per (Timecard_Header, Employee, Work_State) = SUM(raw) * rate
  2. proration = D(20,2)(province_gross) / D(20,2)(timecard_gross) → D(20,6)
  3. prorated_fit = D(20,2)(proration * timecard_fit)
  4. correction: SUM(prorated_fit) - timecard_fit → subtracted from rownum=1
  5. stored in #taxes_by_type.Amount D(20,2) before final SUM
"""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, ScriptParams, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from dat_parser import parse_dat_output
from recalc_queries import _tax_joins, _TF, _pye, get_employee_name_map
from sql_runner import run_script

db = DBConfig.from_env()
s = db.schema

# --- Step 1: Execute T4 script, parse .dat output ---
print("Running T4 script...")
conn_script = pyodbc.connect(db.connection_string)
result = run_script(conn_script, SCRIPTS_DIR / T4_SCRIPT, override_eor_id=TEST_EOR_ID)
conn_script.close()
data_recs, _ = parse_dat_output(result["raw_rows"], result["form_type"])
p = result["params"]
print(f"  Got {len(data_recs)} .dat records")

conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()
name_map = get_employee_name_map(conn, p.p_eor_id)

tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
FIT = TAX_TYPE_IDS["FIT"]
QC = TAX_TYPE_IDS["QC_PIT"]
rate = p.exchange_rate


def run_query(sql, label):
    print(f"Running {label}...")
    cur.execute(sql)
    return {(row[0], row[1]): int(row[2]) for row in cur.fetchall()}


# --- PIT CTE (same for all approaches — unchanged from recalc) ---
PIT = f"""
pit_by_province AS (
    SELECT emp.Eor_Employee_Id, pt.State,
        SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                 ELSE tax.Amount * {rate} End) AS pit_amount
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
    GROUP BY emp.Eor_Employee_Id, pt.State
),"""

# --- Gross CTEs at Timecard_Header granularity ---
# Raw gross (no exchange rate yet) — mirrors script's #gross_details
TCH_GROSS = f"""
gross_details_raw AS (
    SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
        tcg.Work_State, tcg.G_Gross
    FROM {s}.Tc_Timecard_Gross tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcg.Is_Deleted = 0
      AND tcg.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND tcg.Work_State = projloc.State AND emp.Employee_Type_Id != 2 {pye}
    UNION ALL
    SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
        tcg.Work_State, tcg.Expense_Amount
    FROM {s}.Tc_Expense tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcg.Is_Deleted = 0
      AND tcg.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND tcg.Work_State = projloc.State AND emp.Employee_Type_Id != 2 {pye}
    UNION ALL
    SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
        tcg.Work_State, tcg.Other_Pay_Total_Gross
    FROM {s}.Tc_Other_Pay tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tch.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcg.Is_Deleted = 0
      AND tcg.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND tcg.Work_State = projloc.State AND emp.Employee_Type_Id != 2 {pye}
),
-- SUM raw gross * rate per (Timecard_Header, Employee, Work_State) — script line 266
gross_tch AS (
    SELECT Timecard_Header_Id, Eor_Employee_Id, Work_State,
        SUM(G_Gross) * {rate} AS province_gross,
        ROW_NUMBER() OVER (PARTITION BY Timecard_Header_Id
                           ORDER BY Work_State) AS rn
    FROM gross_details_raw
    GROUP BY Timecard_Header_Id, Eor_Employee_Id, Work_State
),
tch_total AS (
    SELECT Timecard_Header_Id, SUM(province_gross) AS total_gross
    FROM gross_tch GROUP BY Timecard_Header_Id
),"""

# FIT per Timecard_Header — script lines 321-330
FIT_TCH = f"""
fit_per_tch AS (
    SELECT tax.Timecard_Header_Id, SUM(tax.Amount * {rate}) AS fit
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND ps.Is_Deleted = 0
      AND tch.Is_Deleted = 0 AND ig.Is_Deleted = 0 AND tax.Is_Deleted = 0
      AND pt.Country = 'CA' AND emp.Employee_Type_Id != 2
      AND pt.Tax_Type_Id = {FIT} {pye}
    GROUP BY tax.Timecard_Header_Id
),"""

FINAL = """
SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
       COALESCE(a.State, p.Work_State),
       CAST(ROUND((COALESCE(a.pit_amount,0)+COALESCE(p.prorated_fit,0))*100,0) AS INT)
FROM pit_by_province a
FULL OUTER JOIN prorated_fit p
    ON a.Eor_Employee_Id = p.Eor_Employee_Id AND a.State = p.Work_State"""

# --- D: per-TCH, D(20,2)/D(20,2) ratio → D(20,6), D(20,2) result, correction ---
# Matches script lines 309-357 exactly
sql_D = f"WITH {PIT}{TCH_GROSS}{FIT_TCH}" + """
prorated_raw AS (
    SELECT g.Timecard_Header_Id, g.Eor_Employee_Id, g.Work_State, g.rn,
        IIF(ISNULL(t.total_gross, 0) = 0, 0.0,
            CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2), g.province_gross)
                    / CONVERT(DECIMAL(20,2), t.total_gross))
                * CONVERT(DECIMAL(20,6), f.fit)
            )
        ) AS prorated_fit,
        f.fit AS tch_fit
    FROM gross_tch g
    JOIN tch_total t ON t.Timecard_Header_Id = g.Timecard_Header_Id
    LEFT JOIN fit_per_tch f ON f.Timecard_Header_Id = g.Timecard_Header_Id
),
fit_correction AS (
    SELECT Timecard_Header_Id,
        SUM(prorated_fit) - MAX(tch_fit) AS diff
    FROM prorated_raw GROUP BY Timecard_Header_Id
),
prorated_fit AS (
    SELECT r.Eor_Employee_Id, r.Work_State,
        SUM(CONVERT(DECIMAL(20,2),
            r.prorated_fit - IIF(r.rn = 1, ISNULL(c.diff, 0), 0)
        )) AS prorated_fit
    FROM prorated_raw r
    LEFT JOIN fit_correction c ON c.Timecard_Header_Id = r.Timecard_Header_Id
    GROUP BY r.Eor_Employee_Id, r.Work_State
)""" + FINAL
box22_D = run_query(sql_D, "D: per-TCH, D(20,2)/D(20,2)+D(20,6)+correction")

# --- E: per-TCH, same but WITHOUT correction (isolate correction effect) ---
sql_E = f"WITH {PIT}{TCH_GROSS}{FIT_TCH}" + """
prorated_fit AS (
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.total_gross, 0) = 0, 0.0,
            CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2), g.province_gross)
                    / CONVERT(DECIMAL(20,2), t.total_gross))
                * CONVERT(DECIMAL(20,6), f.fit)
            )
        )) AS prorated_fit
    FROM gross_tch g
    JOIN tch_total t ON t.Timecard_Header_Id = g.Timecard_Header_Id
    LEFT JOIN fit_per_tch f ON f.Timecard_Header_Id = g.Timecard_Header_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State
)""" + FINAL
box22_E = run_query(sql_E, "E: per-TCH, D(20,2)/D(20,2)+D(20,6), NO correction")

# --- F: per-TCH, D(20,6)/D(20,2) like current recalc A but at TCH level ---
sql_F = f"WITH {PIT}{TCH_GROSS}{FIT_TCH}" + """
prorated_fit AS (
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.total_gross, 0) = 0, 0.0,
            CONVERT(DECIMAL(20,6), g.province_gross)
            / CONVERT(DECIMAL(20,2), t.total_gross)
            * f.fit
        )) AS prorated_fit
    FROM gross_tch g
    JOIN tch_total t ON t.Timecard_Header_Id = g.Timecard_Header_Id
    LEFT JOIN fit_per_tch f ON f.Timecard_Header_Id = g.Timecard_Header_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State
)""" + FINAL
box22_F = run_query(sql_F, "F: per-TCH, D(20,6)/D(20,2) (like A but at TCH)")

# --- Build .dat lookup ---
id_by_name = {}
for eid, (last, first) in name_map.items():
    id_by_name[(last, first)] = eid

dat_by_id = {}
for rec in data_recs:
    last = rec.get_text("recipient_last_name")
    first = rec.get_text("recipient_first_name")
    prov = rec.get_text("province_of_employment")
    eid = id_by_name.get((last, first))
    if eid:
        dat_by_id[(eid, prov)] = int(rec.get_raw("income_tax_deducted"))

# --- Compare D, E, F ---
tags = ["D", "E", "F"]
boxes = {"D": box22_D, "E": box22_E, "F": box22_F}
labels = {
    "D": "per-TCH, D(20,2)/D(20,2)+D(20,6)+correction (full script match)",
    "E": "per-TCH, D(20,2)/D(20,2)+D(20,6), NO correction",
    "F": "per-TCH, D(20,6)/D(20,2) (like recalc A but at TCH level)",
}
all_keys = set(dat_by_id)
for bx in boxes.values():
    all_keys |= set(bx)

diffs = {t: [] for t in tags}
for key in sorted(all_keys):
    dat = dat_by_id.get(key)
    if dat is not None:
        for tag in tags:
            v = boxes[tag].get(key, 0)
            if dat != v:
                diffs[tag].append((*key, dat, v))

print(f"\n=== RESULTS (Timecard_Header granularity) ===")
for tag in tags:
    n = len(diffs[tag])
    net = sum(d[2] - d[3] for d in diffs[tag]) if diffs[tag] else 0
    print(f"{tag}: {n:>2} mismatches (net {net:>+3})  — {labels[tag]}")

for tag in tags:
    if diffs[tag]:
        net = sum(d[2] - d[3] for d in diffs[tag])
        print(f"\n{tag} mismatches (net={net:+d}):")
        for eid, prov, dat, val in diffs[tag]:
            nm = name_map.get(eid, ("?", "?"))
            print(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} {tag}={val:>10} diff={dat-val:>+3}")

for tag in tags:
    if not diffs[tag]:
        print(f"\n*** {tag} ({labels[tag]}) MATCHES .dat PERFECTLY! ***")

cur.close()
conn.close()
