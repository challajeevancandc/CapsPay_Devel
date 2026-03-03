"""Diagnostic v3: test effect of excluding Tc_Other_Pay from FIT proration gross.

The Claude version of CPY-4473 has Tc_Other_Pay COMMENTED OUT in
#gross_details_T4 (lines 224-247). Our recalc includes it.
This diagnostic tests whether excluding it eliminates mismatches.
"""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, ScriptParams, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from dat_parser import parse_dat_output
from recalc_queries import (
    _tax_joins, _TF, _pye, _proration_gross_src,
    get_employee_name_map,
)
from sql_runner import run_script

db = DBConfig.from_env()
s = db.schema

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
rate = p.exchange_rate
FIT = TAX_TYPE_IDS["FIT"]
QC = TAX_TYPE_IDS["QC_PIT"]

# Reusable gross sources
g_tcg = _proration_gross_src(p, "Tc_Timecard_Gross", "tcg.G_Gross")
g_exp = _proration_gross_src(p, "Tc_Expense", "tcg.Expense_Amount",
                              "AND tcg.Work_State = projloc.State")
g_oth = _proration_gross_src(p, "Tc_Other_Pay", "tcg.Other_Pay_Total_Gross",
                              "AND tcg.Work_State = projloc.State")


def build_sql(gross_union, proration_expr, label, correction=False):
    """Build Box 22 SQL with configurable gross and proration."""
    sql = f"""
    WITH pit_by_province AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                     ELSE tax.Amount * {rate} End) AS pit_amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State
    ),
    gross_details AS ({gross_union}),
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
        SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {rate}) AS fit_amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type_Id = {FIT} {pye}
        GROUP BY ps.Pay_Sheet_Id
    ),"""
    if not correction:
        sql += f"""
    prorated_fit AS (
        SELECT g.Eor_Employee_Id, g.Work_State,
            SUM(IIF(ISNULL(t.total_gross,0)=0, 0.0,
                {proration_expr}
            )) AS prorated_fit
        FROM gross_by_ps g
        JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State
    )"""
    else:
        sql += f"""
    prorated_raw AS (
        SELECT g.Pay_Sheet_Id, g.Eor_Employee_Id, g.Work_State,
            ROW_NUMBER() OVER (PARTITION BY g.Pay_Sheet_Id
                               ORDER BY g.Work_State) AS rn,
            IIF(ISNULL(t.total_gross,0)=0, 0.0,
                {proration_expr}
            ) AS prorated_fit,
            f.fit_amount AS ps_fit
        FROM gross_by_ps g
        JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    ),
    fit_correction AS (
        SELECT Pay_Sheet_Id, SUM(prorated_fit) - MAX(ps_fit) AS diff
        FROM prorated_raw GROUP BY Pay_Sheet_Id
    ),
    prorated_fit AS (
        SELECT r.Eor_Employee_Id, r.Work_State,
            SUM(CONVERT(DECIMAL(20,2),
                r.prorated_fit - IIF(r.rn=1, ISNULL(c.diff,0), 0)
            )) AS prorated_fit
        FROM prorated_raw r
        LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
        GROUP BY r.Eor_Employee_Id, r.Work_State
    )"""
    sql += """
    SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
           COALESCE(a.State, p.Work_State),
           CAST(ROUND((COALESCE(a.pit_amount,0)
                       +COALESCE(p.prorated_fit,0))*100,0) AS INT)
    FROM pit_by_province a
    FULL OUTER JOIN prorated_fit p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id AND a.State = p.Work_State"""
    return sql


def run_query(sql, label):
    print(f"Running {label}...")
    cur.execute(sql)
    return {(row[0], row[1]): int(row[2]) for row in cur.fetchall()}


# Proration expressions
EXPR_A = """CONVERT(DECIMAL(20,6), g.province_gross)
                / CONVERT(DECIMAL(20,2), t.total_gross) * f.fit_amount"""
EXPR_SCRIPT = """CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2), g.province_gross)
                    / CONVERT(DECIMAL(20,2), t.total_gross))
                * CONVERT(DECIMAL(20,6), f.fit_amount))"""

GROSS_ALL = f"{g_tcg} UNION ALL {g_exp} UNION ALL {g_oth}"
GROSS_NO_OTH = f"{g_tcg} UNION ALL {g_exp}"

# --- Run approaches ---
results = {}

# A: Current recalc (all 3 gross sources, D(20,6)/D(20,2), no correction)
results["A"] = run_query(
    build_sql(GROSS_ALL, EXPR_A, "A"),
    "A: all gross, D(20,6)/D(20,2), no corr")

# G: Like A but WITHOUT Tc_Other_Pay
results["G"] = run_query(
    build_sql(GROSS_NO_OTH, EXPR_A, "G"),
    "G: no Other_Pay, D(20,6)/D(20,2), no corr")

# H: No Other_Pay + script DECIMAL chain + correction
results["H"] = run_query(
    build_sql(GROSS_NO_OTH, EXPR_SCRIPT, "H", correction=True),
    "H: no Other_Pay, script DECIMAL, correction")

# I: No Other_Pay + script DECIMAL, NO correction
results["I"] = run_query(
    build_sql(GROSS_NO_OTH, EXPR_SCRIPT, "I"),
    "I: no Other_Pay, script DECIMAL, no corr")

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

# --- Compare ---
tags = ["A", "G", "H", "I"]
labels = {
    "A": "all gross, D(20,6)/D(20,2), no correction (current recalc)",
    "G": "no Other_Pay, D(20,6)/D(20,2), no correction",
    "H": "no Other_Pay, script DECIMAL chain, WITH correction",
    "I": "no Other_Pay, script DECIMAL chain, no correction",
}
all_keys = set(dat_by_id)
for bx in results.values():
    all_keys |= set(bx)

diffs = {t: [] for t in tags}
for key in sorted(all_keys):
    dat = dat_by_id.get(key)
    if dat is not None:
        for tag in tags:
            v = results[tag].get(key, 0)
            if dat != v:
                diffs[tag].append((*key, dat, v))

print(f"\n=== RESULTS ===")
for tag in tags:
    n = len(diffs[tag])
    net = sum(d[2] - d[3] for d in diffs[tag]) if diffs[tag] else 0
    print(f"{tag}: {n:>2} mismatches (net {net:>+5})  — {labels[tag]}")

for tag in tags:
    if diffs[tag]:
        net = sum(d[2] - d[3] for d in diffs[tag])
        print(f"\n{tag} mismatches (net={net:+d}):")
        for eid, prov, dat, val in diffs[tag]:
            nm = name_map.get(eid, ("?", "?"))
            print(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} {tag}={val:>10}"
                  f" diff={dat-val:>+3}")

for tag in tags:
    if not diffs[tag]:
        print(f"\n*** {tag} ({labels[tag]}) MATCHES .dat PERFECTLY! ***")

cur.close()
conn.close()
