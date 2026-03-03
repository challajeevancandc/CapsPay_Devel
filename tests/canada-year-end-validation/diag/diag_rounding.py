"""Diagnostic: per-tax-type D(20,2) rounding — the suspected root cause.

Script stores each (employee, tax_type) amount in #taxes_by_type_T4.Amount
DECIMAL(20,2), which rounds to 2 decimal places BEFORE summing per province.
The recalc sums all taxes in full precision without intermediate rounding.

This diagnostic compares:
  A. Current recalc: no per-type rounding (12 mismatches)
  B. Per-type rounding: round each tax type to D(20,2) then sum (should be 0)
  C. Also reads script's #taxes_by_type_T4 to verify the fix matches script
"""
import re
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from dat_parser import parse_dat_output
from recalc_queries import _tax_joins, _TF, _pye, get_employee_name_map
from sql_runner import (
    read_script, parse_declare_block, detect_form_type,
    ensure_raw_data_off, ensure_eor_id, replace_schema_prefix, execute_sql,
)

db = DBConfig.from_env()
s = db.schema
out = []


def say(msg=""):
    print(msg)
    out.append(msg)


def log(msg=""):
    out.append(msg)


# === Run script, keep temp tables ===
print("Running T4 script (keeping temp tables)...")
sql_path = SCRIPTS_DIR / T4_SCRIPT
sql_text = read_script(sql_path)
p = parse_declare_block(sql_text)
form_type = detect_form_type(sql_path, p)
sql_text = ensure_raw_data_off(sql_text)
sql_text = ensure_eor_id(sql_text, TEST_EOR_ID)
p.p_eor_id = TEST_EOR_ID
sql_text = replace_schema_prefix(sql_text)
sql_text = re.sub(r'(?:\s*DROP TABLE IF EXISTS #\w+\s*;?\s*)+\s*$', '', sql_text)

conn = pyodbc.connect(db.connection_string)
result_sets = execute_sql(conn, sql_text)
raw_rows = [str(row[0]) for row in result_sets[1]] if len(result_sets) > 1 else []
data_recs, _ = parse_dat_output(raw_rows, form_type)
cur = conn.cursor()

name_map = get_employee_name_map(conn, p.p_eor_id)
tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
FIT, QC = TAX_TYPE_IDS["FIT"], TAX_TYPE_IDS["QC_PIT"]
R = p.exchange_rate

# .dat lookup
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

# === Gross source (NO Tc_Other_Pay) ===
def gsrc(tbl, amt, sflt=""):
    loc = "tch" if tbl == "Tc_Other_Pay" else "tcg"
    return f"""SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        tcg.Work_State, {amt} * {R} AS G_Gross
    FROM {s}.{tbl} tcg
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = {loc}.Project_Location_Id
        AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcg.Is_Deleted = 0
      AND tcg.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND emp.Employee_Type_Id != 2 {sflt} {pye}"""

g1 = gsrc("Tc_Timecard_Gross", "tcg.G_Gross")
g2 = gsrc("Tc_Expense", "tcg.Expense_Amount", "AND tcg.Work_State = projloc.State")

GROSS_CTES = f"""
    gd AS ({g1} UNION ALL {g2}),
    gps AS (SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        SUM(G_Gross) AS pg FROM gd
        GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State),
    gt AS (SELECT Pay_Sheet_Id, SUM(G_Gross) AS tg
        FROM gd GROUP BY Pay_Sheet_Id),
    fps AS (
        SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {R}) AS fit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type_Id = {FIT} {pye}
        GROUP BY ps.Pay_Sheet_Id),
    pf AS (
        SELECT g.Eor_Employee_Id, g.Work_State,
            CONVERT(DECIMAL(20,2), SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
                CONVERT(DECIMAL(20,6),g.pg)
                / CONVERT(DECIMAL(20,2),t.tg) * f.fit
            ))) AS pf
        FROM gps g
        JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State)"""

# === Approach A: current recalc (no per-type rounding) ===
sql_A = f"""
    WITH pit AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                     ELSE tax.Amount * {R} END) AS pit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State),
    {GROSS_CTES}
    SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
        COALESCE(a.State, p.Work_State),
        CAST(ROUND((COALESCE(a.pit,0)+COALESCE(p.pf,0))*100,0) AS INT)
    FROM pit a
    FULL OUTER JOIN pf p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State"""

# === Approach B: per-tax-type D(20,2) rounding (matching script) ===
sql_B = f"""
    WITH per_type AS (
        SELECT emp.Eor_Employee_Id, pt.Tax_Type_Id, pt.State,
            CONVERT(DECIMAL(20,2), SUM(
                CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                     ELSE tax.Amount * {R} END
            )) AS amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.Tax_Type_Id, pt.State),
    pit AS (
        SELECT Eor_Employee_Id, State, SUM(amount) AS pit
        FROM per_type GROUP BY Eor_Employee_Id, State),
    {GROSS_CTES}
    SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
        COALESCE(a.State, p.Work_State),
        CAST(ROUND((COALESCE(a.pit,0)+COALESCE(p.pf,0))*100,0) AS INT)
    FROM pit a
    FULL OUTER JOIN pf p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State"""


def run_q(sql, label):
    print(f"Running {label}...")
    cur.execute(sql)
    return {(r[0], r[1]): int(r[2]) for r in cur.fetchall()}


bx_a = run_q(sql_A, "A: no per-type rounding (current)")
bx_b = run_q(sql_B, "B: per-type D(20,2) rounding")

# Compare
a_mm, b_mm = [], []
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    va = bx_a.get(key, 0)
    vb = bx_b.get(key, 0)
    if dat != va:
        a_mm.append((*key, dat, va, vb))
    if dat != vb:
        b_mm.append((*key, dat, vb))

say(f"\n=== RESULTS ===")
say(f"  A (no per-type rounding): {len(a_mm)} mismatches")
say(f"  B (per-type D(20,2)):     {len(b_mm)} mismatches")
say("")
for eid, prov, dat, va, vb in a_mm:
    nm = name_map.get(eid, ("?", "?"))
    bt = "MATCH" if dat == vb else f"diff={dat-vb:+d}"
    say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} A={va:>10}"
        f" B={vb:>10} A_diff={dat-va:>+3} B={bt}")

if not b_mm:
    say(f"\n*** PER-TYPE D(20,2) ROUNDING ELIMINATES ALL MISMATCHES ***")
    say(f"ROOT CAUSE CONFIRMED:")
    say(f"  Script: rounds each (employee, tax_type) to D(20,2) in")
    say(f"  #taxes_by_type_T4.Amount, then sums per province.")
    say(f"  Recalc: sums all taxes per province without intermediate rounding.")
    say(f"FIX: Add per-type rounding to PIT CTE and D(20,2) to prorated FIT.")
elif b_mm:
    say(f"\nPer-type rounding does NOT eliminate all mismatches:")
    for eid, prov, dat, vb in b_mm:
        nm = name_map.get(eid, ("?", "?"))
        say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} B={vb:>10} diff={dat-vb:>+3}")

# === Verify approach B matches script's #taxes_by_type_T4 ===
say(f"\n=== VERIFICATION: Approach B vs script temp tables ===")
# Read script's #taxes_province_T4 for mismatching employees
mm_eids = {eid for eid, _, _, _, _ in a_mm}
if mm_eids:
    eid_csv = ",".join(str(e) for e in mm_eids)
    cur.execute(f"""
        SELECT Eor_Employee_Id, State,
            CAST(ROUND(incomeTax * 100, 0) AS INT) AS cents
        FROM #taxes_province_T4
        WHERE Eor_Employee_Id IN ({eid_csv})
        ORDER BY Eor_Employee_Id, State""")
    for r in cur.fetchall():
        k = (r[0], r[1])
        script_c = r[2]
        b_c = bx_b.get(k, 0)
        tag = "MATCH" if script_c == b_c else f"DIFF(script={script_c})"
        nm = name_map.get(r[0], ("?", "?"))
        say(f"  {nm[0]:<14} {r[1]:>2} script={script_c:>10} B={b_c:>10} {tag}")

with open("diag_rounding_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output → diag_rounding_output.txt")
cur.close()
conn.close()
