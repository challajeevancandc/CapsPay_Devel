"""Diagnostic: Does D(20,6) ratio truncation eliminate the pf diff?

Evidence: Script stores ratio in DECIMAL(20,6) column, truncating D(38,18)
to 6 decimal places. CTE keeps full D(38,18). The ~0.0000004 ratio diff
times ~928 fit = ~0.003 pf diff. This tests adding CONVERT(D(20,6), ratio).

Tests:
  V2:  D(20,2)/D(20,2) without ratio truncation (baseline: 9 mismatches)
  V2a: D(20,2)/D(20,2) WITH D(20,6) ratio truncation
  V2b: Same as V2a + per-row D(20,2) rounding (matching script line 332)
  V2c: Same as V2b + correction step (matching script lines 335-350)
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

# === Recalc PIT ===
print("Running recalc PIT...")
cur.execute(f"""
    SELECT emp.Eor_Employee_Id, pt.State,
        SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                 ELSE tax.Amount * {R} END) AS pit
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
    GROUP BY emp.Eor_Employee_Id, pt.State""")
rc_pit = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}


# === Gross source ===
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

GROSS_CTES = f"""gd AS ({g1} UNION ALL {g2}),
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
        GROUP BY ps.Pay_Sheet_Id)"""

# === V2: D(20,2)/D(20,2) no truncation (baseline) ===
V2_PF = f"""CONVERT(DECIMAL(20,2),g.pg)
            / CONVERT(DECIMAL(20,2),t.tg) * f.fit"""

# === V2a: D(20,6) ratio truncation ===
V2A_PF = f"""CONVERT(DECIMAL(20,6),
                CONVERT(DECIMAL(20,2),g.pg)
                / CONVERT(DECIMAL(20,2),t.tg)
            ) * f.fit"""

# === V2b: D(20,6) ratio + D(20,2) per-row rounding ===
V2B_PF = f"""CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2),g.pg)
                    / CONVERT(DECIMAL(20,2),t.tg)
                ) * f.fit
            )"""


def run_simple(label, pf_expr):
    """Run pf variant without correction, count mismatches."""
    sql = f"""WITH {GROSS_CTES}
        SELECT g.Eor_Employee_Id, g.Work_State,
            SUM(IIF(ISNULL(t.tg,0)=0, 0.0, {pf_expr})) AS pf
        FROM gps g
        JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State"""
    print(f"Running {label}...")
    cur.execute(sql)
    pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}
    mm = 0
    for key in dat_by_id:
        dat = dat_by_id[key]
        pit = rc_pit.get(key, 0.0)
        val = int(round((pit + pf.get(key, 0.0)) * 100))
        if dat != val:
            mm += 1
    return mm, pf


# === V2c: D(20,6) ratio + D(20,2) rounding + correction step ===
def run_corrected(label):
    """Full script chain: D(20,6) ratio, D(20,2) per-row, correction."""
    sql = f"""WITH {GROSS_CTES},
        prorated_raw AS (
            SELECT g.Pay_Sheet_Id, g.Eor_Employee_Id, g.Work_State,
                ROW_NUMBER() OVER (
                    PARTITION BY g.Pay_Sheet_Id ORDER BY g.Work_State) AS rn,
                IIF(ISNULL(t.tg,0)=0, 0.0,
                    CONVERT(DECIMAL(20,2),
                        CONVERT(DECIMAL(20,6),
                            CONVERT(DECIMAL(20,2),g.pg)
                            / CONVERT(DECIMAL(20,2),t.tg)
                        ) * f.fit
                    )
                ) AS prorated_fit,
                f.fit AS ps_fit
            FROM gps g
            JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
            JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id),
        fit_correction AS (
            SELECT Pay_Sheet_Id,
                SUM(prorated_fit) - MAX(ps_fit) AS diff
            FROM prorated_raw GROUP BY Pay_Sheet_Id)
        SELECT r.Eor_Employee_Id, r.Work_State,
            SUM(r.prorated_fit
                - IIF(r.rn = 1, ISNULL(c.diff, 0), 0)
            ) AS pf
        FROM prorated_raw r
        LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
        GROUP BY r.Eor_Employee_Id, r.Work_State"""
    print(f"Running {label}...")
    cur.execute(sql)
    pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}
    mm = 0
    for key in dat_by_id:
        dat = dat_by_id[key]
        pit = rc_pit.get(key, 0.0)
        val = int(round((pit + pf.get(key, 0.0)) * 100))
        if dat != val:
            mm += 1
    return mm, pf


# === Run all variants ===
mm2, pf2 = run_simple("V2 (no truncation)", V2_PF)
mm2a, pf2a = run_simple("V2a (D20,6 ratio)", V2A_PF)
mm2b, pf2b = run_simple("V2b (D20,6 ratio + D20,2 row)", V2B_PF)
mm2c, pf2c = run_corrected("V2c (D20,6 + D20,2 + correction)")

# Script pf
cur.execute("""SELECT Eor_Employee_Id, Work_State,
    SUM(ISNULL(prorated_fit, 0)) AS pf
    FROM #gross_ps_T4 GROUP BY Eor_Employee_Id, Work_State""")
sc_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

say("=== RATIO TRUNCATION TEST ===")
say(f"  V2  (D22/D22, no trunc):               {mm2} mismatches")
say(f"  V2a (D22/D22, D(20,6) ratio trunc):     {mm2a} mismatches")
say(f"  V2b (+ D(20,2) per-row rounding):        {mm2b} mismatches")
say(f"  V2c (+ correction step):                  {mm2c} mismatches")

# Show per-employee detail for V2c
say(f"\n=== V2c PER-EMPLOYEE (mismatchers only) ===")
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    pit = rc_pit.get(key, 0.0)
    pf_c = pf2c.get(key, 0.0)
    pf_s = sc_pf.get(key, 0.0)
    val = int(round((pit + pf_c) * 100))
    if dat != val:
        eid, prov = key
        nm = name_map.get(eid, ("?", "?"))
        say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} calc={val:>10}"
            f" diff={dat-val:+d} pf_c={pf_c:.6f} sc_pf={pf_s:.6f}"
            f" pf_err={pf_c-pf_s:+.6f}")

# Show V2c pf vs script pf for all previous mismatchers
say(f"\n=== V2c vs SCRIPT pf (previous 12 mismatchers) ===")
prev_mm = ["TKNUD", "OXFUND", "QQGTBL", "MFG", "XELQHD", "CFDQQHQERO",
           "MOMBYTLG", "LNFDBCUCVN", "RUEEXGTDGB", "SSPBMNX", "WHDROM", "YVFR"]
nm_to_keys = {}
for eid, (last, first) in name_map.items():
    nm_to_keys.setdefault(last, []).append(eid)
for nm_str in prev_mm:
    for eid in nm_to_keys.get(nm_str, []):
        for key in dat_by_id:
            if key[0] == eid:
                pf_c = pf2c.get(key, 0.0)
                pf_s = sc_pf.get(key, 0.0)
                prov = key[1]
                say(f"  {nm_str:<14} {prov:>2} v2c={pf_c:>12.6f}"
                    f" script={pf_s:>12.6f} diff={pf_c-pf_s:>+.6f}")

with open("diag_ratio_trunc_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output -> diag_ratio_trunc_output.txt")
cur.close()
conn.close()
