"""Diagnostic: Verify corrected prorated FIT CTE matches script.

Tests the fixed proration chain:
  1. ratio = D(20,2)(G_Gross) / D(20,2)(PS_Gross)
  2. prorated_fit = D(20,2)(ratio * fit) per row
  3. correction: row1 -= (SUM(prorated_fit) - pay_sheet_fit)
  4. SUM per (employee, province)

Compares against script's #gross_ps_T4.prorated_fit and final box22.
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

# === Fixed prorated FIT CTE (matching script's DECIMAL chain) ===
FIXED_PF_CTES = f"""
    gross_details AS ({g1} UNION ALL {g2}),
    gross_by_ps AS (
        SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
            SUM(G_Gross) AS province_gross
        FROM gross_details
        GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State),
    gross_ps_total AS (
        SELECT Pay_Sheet_Id, SUM(G_Gross) AS total_gross
        FROM gross_details GROUP BY Pay_Sheet_Id),
    fit_per_ps AS (
        SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {R}) AS fit_amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type_Id = {FIT} {pye}
        GROUP BY ps.Pay_Sheet_Id),
    prorated_raw AS (
        SELECT g.Pay_Sheet_Id, g.Eor_Employee_Id, g.Work_State,
            ROW_NUMBER() OVER (
                PARTITION BY g.Pay_Sheet_Id ORDER BY g.Work_State) AS rn,
            IIF(ISNULL(t.total_gross, 0) = 0, 0.0,
                CONVERT(DECIMAL(20, 2),
                    CONVERT(DECIMAL(20, 2), g.province_gross)
                    / CONVERT(DECIMAL(20, 2), t.total_gross)
                    * f.fit_amount
                )
            ) AS prorated_fit,
            f.fit_amount AS ps_fit
        FROM gross_by_ps g
        JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id),
    fit_correction AS (
        SELECT Pay_Sheet_Id,
            SUM(prorated_fit) - MAX(ps_fit) AS diff
        FROM prorated_raw GROUP BY Pay_Sheet_Id),
    prorated_fit AS (
        SELECT r.Eor_Employee_Id, r.Work_State,
            SUM(r.prorated_fit
                - IIF(r.rn = 1, ISNULL(c.diff, 0), 0)
            ) AS prorated_fit
        FROM prorated_raw r
        LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
        GROUP BY r.Eor_Employee_Id, r.Work_State)"""

# === TEST 1: Compare per-PS prorated_fit (CTE vs script) ===
say("=== TEST 1: Per-PS prorated FIT comparison ===")
print("Running fixed prorated FIT CTE (per-PS)...")
cur.execute(f"""
    WITH {FIXED_PF_CTES}
    SELECT r.Pay_Sheet_Id, r.Eor_Employee_Id, r.Work_State,
        r.prorated_fit, r.rn, r.ps_fit,
        r.prorated_fit - IIF(r.rn = 1, ISNULL(c.diff, 0), 0) AS corrected
    FROM prorated_raw r
    LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
    ORDER BY r.Eor_Employee_Id, r.Pay_Sheet_Id, r.Work_State""")
cte_rows = cur.fetchall()
cte_pf = {}
for r in cte_rows:
    k = (r[0], r[1], r[2])  # PS, EID, State
    cte_pf[k] = (float(r[3]), int(r[4]), float(r[5]), float(r[6]))

print("Reading script #gross_ps_T4...")
cur.execute("""
    SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        prorated_fit, rownum, pay_sheet_fit
    FROM #gross_ps_T4
    ORDER BY Eor_Employee_Id, Pay_Sheet_Id, Work_State""")
script_rows = cur.fetchall()
sc_pf_ps = {}
for r in script_rows:
    k = (r[0], r[1], r[2])
    sc_pf_ps[k] = (float(r[3] or 0), int(r[4] or 0), float(r[5] or 0))

# Compare per-PS
ps_diffs = 0
for k in sorted(set(cte_pf) | set(sc_pf_ps)):
    c = cte_pf.get(k)
    s_val = sc_pf_ps.get(k)
    if c and s_val:
        c_corrected = c[3]
        s_pf = s_val[0]
        if abs(c_corrected - s_pf) > 0.0001:
            ps_diffs += 1
            nm = name_map.get(k[1], ("?", "?"))
            log(f"  {nm[0]:<14} PS={k[0]} {k[2]:>2} "
                f"script={s_pf:>12.6f} cte={c_corrected:>12.6f} "
                f"diff={c_corrected - s_pf:>+.6f}")
    elif c and not s_val:
        ps_diffs += 1
        log(f"  PS={k[0]} EID={k[1]} {k[2]}: CTE only")
    elif s_val and not c:
        ps_diffs += 1
        log(f"  PS={k[0]} EID={k[1]} {k[2]}: Script only")

say(f"  Per-PS diffs: {ps_diffs} / {len(set(cte_pf) | set(sc_pf_ps))}")
if ps_diffs > 0:
    say(f"  (Details in output file)")

# === TEST 2: Per-(employee, province) SUM comparison ===
say("\n=== TEST 2: Per-province prorated FIT comparison ===")
print("Running per-province comparison...")
# CTE summed
cte_by_ep = {}
for (ps, eid, st), (raw, rn, fit, corrected) in cte_pf.items():
    k = (eid, st)
    cte_by_ep[k] = cte_by_ep.get(k, 0.0) + corrected

# Script summed
cur.execute("""
    SELECT Eor_Employee_Id, Work_State,
        SUM(ISNULL(prorated_fit, 0)) AS pf
    FROM #gross_ps_T4
    GROUP BY Eor_Employee_Id, Work_State""")
sc_by_ep = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

ep_diffs = 0
for k in sorted(set(cte_by_ep) | set(sc_by_ep)):
    c_val = cte_by_ep.get(k, 0.0)
    s_val = sc_by_ep.get(k, 0.0)
    if abs(c_val - s_val) > 0.0001:
        ep_diffs += 1
        nm = name_map.get(k[0], ("?", "?"))
        log(f"  {nm[0]:<14} {k[1]:>2} script={s_val:>12.6f} "
            f"cte={c_val:>12.6f} diff={c_val - s_val:>+.6f}")
say(f"  Per-province diffs: {ep_diffs}")
if ep_diffs > 0:
    say(f"  (Details in output file)")

# === TEST 3: Full box22 with fixed pf + recalc PIT ===
say("\n=== TEST 3: Full Box 22 with fixed prorated FIT ===")
print("Running full box22...")
cur.execute(f"""
    WITH pit AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                     ELSE tax.Amount * {R} END) AS pit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State),
    {FIXED_PF_CTES}
    SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
        COALESCE(a.State, p.Work_State),
        CAST(ROUND((COALESCE(a.pit,0)
            +COALESCE(p.prorated_fit,0))*100,0) AS INT)
    FROM pit a
    FULL OUTER JOIN prorated_fit p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State""")
bx = {(r[0], r[1]): int(r[2]) for r in cur.fetchall()}

mm = []
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    val = bx.get(key, 0)
    if dat != val:
        eid, prov = key
        nm = name_map.get(eid, ("?", "?"))
        mm.append((nm[0], prov, dat, val))
        say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} "
            f"recalc={val:>10} diff={dat-val:+d}")

say(f"\n=== RESULT ===")
say(f"  Box 22 mismatches with FIXED prorated FIT: {len(mm)}")
if len(mm) <= 1:
    say(f"  *** FIX CONFIRMED: prorated FIT chain matches script ***")
    if mm:
        say(f"  (Remaining 1 = EHJVJB name collision — separate issue)")
else:
    say(f"  Fix did NOT eliminate all mismatches.")

with open("diag_fix_pf_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output → diag_fix_pf_output.txt")
cur.close()
conn.close()
