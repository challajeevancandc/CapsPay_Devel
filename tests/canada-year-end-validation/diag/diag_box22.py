"""Diagnostic: compare 3 recalc approaches against .dat for Box 22."""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, ScriptParams, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from dat_parser import parse_dat_output
from recalc_queries import (
    _t4_box22_sql, _tax_joins, _TF, _pye, _proration_gross_src,
    get_employee_name_map, run_t4_recalc,
)
from sql_runner import run_script

db = DBConfig.from_env()
p = ScriptParams()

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

# --- Helper: build common CTEs for all approaches ---
tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
g_tcg = _proration_gross_src(p, "Tc_Timecard_Gross", "tcg.G_Gross")
g_exp = _proration_gross_src(p, "Tc_Expense", "tcg.Expense_Amount",
                              "AND tcg.Work_State = projloc.State")
g_oth = _proration_gross_src(p, "Tc_Other_Pay", "tcg.Other_Pay_Total_Gross",
                              "AND tcg.Work_State = projloc.State")
COMMON = f"""
WITH pit_by_province AS (
    SELECT emp.Eor_Employee_Id, pt.State,
        SUM(CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']} THEN 0.0
                 ELSE tax.Amount * {p.exchange_rate} End) AS pit_amount
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
    GROUP BY emp.Eor_Employee_Id, pt.State
),
gross_details AS ({g_tcg} UNION ALL {g_exp} UNION ALL {g_oth}),
gross_by_ps AS (
    SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        SUM(G_Gross) AS province_gross
    FROM gross_details GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State
),
gross_ps_total AS (
    SELECT Pay_Sheet_Id, SUM(G_Gross) AS total_gross
    FROM gross_details GROUP BY Pay_Sheet_Id
),
fit_per_ps AS (
    SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {p.exchange_rate}) AS fit_amount
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type_Id = {TAX_TYPE_IDS['FIT']} {pye}
    GROUP BY ps.Pay_Sheet_Id
),"""

FINAL = """
SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
       COALESCE(a.State, p.Work_State),
       CAST(ROUND((COALESCE(a.pit_amount,0)+COALESCE(p.prorated_fit,0))*100,0) AS INT)
FROM pit_by_province a
FULL OUTER JOIN prorated_fit p
    ON a.Eor_Employee_Id = p.Eor_Employee_Id AND a.State = p.Work_State"""


def run_query(sql, label):
    print(f"Running {label}...")
    cur.execute(sql)
    return {(row[0], row[1]): int(row[2]) for row in cur.fetchall()}


# --- A: Current (DECIMAL(20,6)/DECIMAL(20,2), no correction) ---
sql_A = COMMON + """
prorated_fit AS (
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.total_gross,0)=0, 0.0,
            CONVERT(DECIMAL(20,6), g.province_gross)
            / CONVERT(DECIMAL(20,2), t.total_gross) * f.fit_amount
        )) AS prorated_fit
    FROM gross_by_ps g
    JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State
)""" + FINAL
box22_A = run_query(sql_A, "A: Current D(20,6)/D(20,2)")

# --- B: Minimal (DECIMAL(20,2)/DECIMAL(20,2), no correction) ---
sql_B = COMMON + """
prorated_fit AS (
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.total_gross,0)=0, 0.0,
            CONVERT(DECIMAL(20,2), g.province_gross)
            / CONVERT(DECIMAL(20,2), t.total_gross) * f.fit_amount
        )) AS prorated_fit
    FROM gross_by_ps g
    JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State
)""" + FINAL
box22_B = run_query(sql_B, "B: Minimal D(20,2)/D(20,2)")

# --- C: Full script-equiv (D(20,2)/D(20,2), D(20,6) ratio+fit, D(20,2) prorated,
#         correction, CONVERT(D(20,2)) on corrected value) ---
sql_C = COMMON + """
prorated_fit_raw AS (
    SELECT g.Pay_Sheet_Id, g.Eor_Employee_Id, g.Work_State,
        ROW_NUMBER() OVER (PARTITION BY g.Pay_Sheet_Id ORDER BY g.Work_State) AS rn,
        IIF(ISNULL(t.total_gross,0)=0, 0.0,
            CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2), g.province_gross)
                    / CONVERT(DECIMAL(20,2), t.total_gross))
                * CONVERT(DECIMAL(20,6), f.fit_amount))
        ) AS prorated_fit,
        CONVERT(DECIMAL(20,6), f.fit_amount) AS pay_sheet_fit
    FROM gross_by_ps g
    JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
),
fit_correction AS (
    SELECT Pay_Sheet_Id, SUM(prorated_fit) - MAX(pay_sheet_fit) AS corr
    FROM prorated_fit_raw GROUP BY Pay_Sheet_Id
),
prorated_fit AS (
    SELECT r.Eor_Employee_Id, r.Work_State,
        SUM(CONVERT(DECIMAL(20,2),
            r.prorated_fit - IIF(r.rn=1, ISNULL(c.corr,0), 0)
        )) AS prorated_fit
    FROM prorated_fit_raw r
    LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
    GROUP BY r.Eor_Employee_Id, r.Work_State
)""" + FINAL
box22_C = run_query(sql_C, "C: Full script-equiv + CONVERT(D(20,2)) on corrected")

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

# --- Compare all three ---
all_keys = set(dat_by_id) | set(box22_A) | set(box22_B) | set(box22_C)
diffs = {"A": [], "B": [], "C": []}
boxes = {"A": box22_A, "B": box22_B, "C": box22_C}
for key in sorted(all_keys):
    dat = dat_by_id.get(key)
    if dat is not None:
        for tag, bx in boxes.items():
            v = bx.get(key, 0)
            if dat != v:
                diffs[tag].append((*key, dat, v))

print(f"\n=== RESULTS ===")
labels = {
    "A": "Current  D(20,6)/D(20,2), no correction",
    "B": "Minimal  D(20,2)/D(20,2), no correction",
    "C": "Full     D(20,2)/D(20,2) + D(20,6) + D(20,2) + correction + re-round",
}
for tag in ["A", "B", "C"]:
    n = len(diffs[tag])
    net = sum(d[2] - d[3] for d in diffs[tag]) if diffs[tag] else 0
    print(f"{tag}: {n:>2} mismatches (net {net:>+3})  — {labels[tag]}")

for tag in ["A", "B", "C"]:
    if diffs[tag]:
        net = sum(d[2] - d[3] for d in diffs[tag])
        print(f"\n{tag} mismatches (net={net:+d}):")
        for eid, prov, dat, val in diffs[tag]:
            nm = name_map.get(eid, ("?", "?"))
            print(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} {tag}={val:>10} diff={dat-val:>+3}")

for tag in ["A", "B", "C"]:
    if not diffs[tag]:
        print(f"\n*** {tag} ({labels[tag]}) MATCHES .dat PERFECTLY! ***")

cur.close()
conn.close()
