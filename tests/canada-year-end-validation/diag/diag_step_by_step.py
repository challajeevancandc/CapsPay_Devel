"""Step-by-step comparison: script temp tables vs recalc at every level.

Runs T4 script, keeps connection for temp table access.
Builds approach A recalc (NO Tc_Other_Pay, matching script) with both
FLOAT and DECIMAL(8,4) rate. Compares at every intermediate step.

Key hypothesis: Python float rate → SQL FLOAT arithmetic causes mismatches.
Script uses @Us_To_CA_exchange_rate DECIMAL(8,4) — exact arithmetic.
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


# === Setup: run script WITHOUT final DROP TABLE cleanup ===
print("Running T4 script (keeping temp tables)...")
sql_path = SCRIPTS_DIR / T4_SCRIPT
sql_text = read_script(sql_path)
p = parse_declare_block(sql_text)
form_type = detect_form_type(sql_path, p)
sql_text = ensure_raw_data_off(sql_text)
sql_text = ensure_eor_id(sql_text, TEST_EOR_ID)
p.p_eor_id = TEST_EOR_ID
sql_text = replace_schema_prefix(sql_text)
# Strip final DROP TABLE cleanup so temp tables survive
sql_text = re.sub(r'(?:\s*DROP TABLE IF EXISTS #\w+\s*;?\s*)+\s*$', '', sql_text)

conn = pyodbc.connect(db.connection_string)
result_sets = execute_sql(conn, sql_text)
# Parse .dat output from result sets (same logic as run_script)
raw_rows = []
if len(result_sets) > 1:
    raw_rows = [str(row[0]) for row in result_sets[1]]
data_recs, _ = parse_dat_output(raw_rows, form_type)
cur = conn.cursor()

cur.execute("SELECT COUNT(*) FROM #gross_ps_T4")
say(f"Temp tables alive: #gross_ps_T4 has {cur.fetchone()[0]} rows")
say(f"Exchange rate: {p.exchange_rate} (Python float)")

name_map = get_employee_name_map(conn, p.p_eor_id)
tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
FIT, QC = TAX_TYPE_IDS["FIT"], TAX_TYPE_IDS["QC_PIT"]
R = p.exchange_rate
RD = f"CONVERT(DECIMAL(8,4), {R})"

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


# === Helper: build approach A box22 SQL (NO Tc_Other_Pay) ===
def gsrc(tbl, amt, re, sflt=""):
    loc = "tch" if tbl == "Tc_Other_Pay" else "tcg"
    return f"""SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        tcg.Work_State, {amt} * {re} AS G_Gross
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


def b22sql(re):
    """Approach A box22 SQL. Tc_Other_Pay excluded (commented out in script)."""
    g1 = gsrc("Tc_Timecard_Gross", "tcg.G_Gross", re)
    g2 = gsrc("Tc_Expense", "tcg.Expense_Amount", re,
              "AND tcg.Work_State = projloc.State")
    return f"""
    WITH pit AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                     ELSE tax.Amount * {re} END) AS pit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State),
    gd AS ({g1} UNION ALL {g2}),
    gps AS (SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        SUM(G_Gross) AS pg FROM gd
        GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State),
    gt AS (SELECT Pay_Sheet_Id, SUM(G_Gross) AS tg
        FROM gd GROUP BY Pay_Sheet_Id),
    fps AS (
        SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {re}) AS fit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type_Id = {FIT} {pye}
        GROUP BY ps.Pay_Sheet_Id),
    pf AS (
        SELECT g.Eor_Employee_Id, g.Work_State,
            SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
                CONVERT(DECIMAL(20,6),g.pg)
                / CONVERT(DECIMAL(20,2),t.tg) * f.fit
            )) AS pf
        FROM gps g
        JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State)
    SELECT COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id),
        COALESCE(a.State, p.Work_State),
        CAST(ROUND((COALESCE(a.pit,0)+COALESCE(p.pf,0))*100,0) AS INT)
    FROM pit a
    FULL OUTER JOIN pf p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State"""


# === Run FLOAT box22 to find mismatches ===
print("Running Box22 FLOAT...")
cur.execute(b22sql(str(R)))
bx_f = {(r[0], r[1]): int(r[2]) for r in cur.fetchall()}

print("Running Box22 DECIMAL(8,4)...")
cur.execute(b22sql(RD))
bx_d = {(r[0], r[1]): int(r[2]) for r in cur.fetchall()}

f_mm, d_mm = [], []
mm_eids = set()
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    vf = bx_f.get(key, 0)
    vd = bx_d.get(key, 0)
    if dat != vf:
        f_mm.append((*key, dat, vf, vd))
        mm_eids.add(key[0])
    if dat != vd:
        d_mm.append((*key, dat, vd))

say(f"\n=== RESULTS: FLOAT vs DECIMAL(8,4) Box22 ===")
say(f"  FLOAT rate:       {len(f_mm)} mismatches")
say(f"  DECIMAL(8,4) rate: {len(d_mm)} mismatches")
for eid, prov, dat, vf, vd in f_mm:
    nm = name_map.get(eid, ("?", "?"))
    dt = "MATCH" if dat == vd else f"diff={dat-vd:+d}"
    say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} float={vf:>10}"
        f" dec={vd:>10} f_diff={dat-vf:>+3} d={dt}")

if not d_mm:
    say(f"\n*** DECIMAL(8,4) ELIMINATES ALL MISMATCHES ***")
    say(f"ROOT CAUSE: Python float → SQL FLOAT arithmetic")
elif d_mm:
    say(f"\nDECIMAL-only mismatches:")
    for eid, prov, dat, vd in d_mm:
        nm = name_map.get(eid, ("?", "?"))
        say(f"  {nm[0]:<14} {prov:>2} dat={dat:>10} dec={vd:>10} diff={dat-vd:>+3}")

if not mm_eids:
    say("No FLOAT mismatches to investigate!")
    cur.close(); conn.close(); exit()
eid_csv = ",".join(str(e) for e in mm_eids)

# === LEVEL 0: SQL type proof ===
say(f"\n=== LEVEL 0: SQL Type Proof ===")
cur.execute(f"""SELECT
    SQL_VARIANT_PROPERTY(CAST(CAST(1.0 AS DECIMAL(20,2)) * {R}
        AS SQL_VARIANT), 'BaseType'),
    SQL_VARIANT_PROPERTY(CAST(CAST(1.0 AS DECIMAL(20,2)) * {RD}
        AS SQL_VARIANT), 'BaseType')""")
row = cur.fetchone()
say(f"  DECIMAL(20,2) * {R} → {row[0]}")
say(f"  DECIMAL(20,2) * {RD} → {row[1]}")

# === LEVEL 1: FIT per Pay_Sheet — script vs FLOAT vs DECIMAL ===
say(f"\n=== LEVEL 1: FIT per Pay_Sheet ===")
cur.execute(f"""
    SELECT f.Pay_Sheet_Id, g.Eor_Employee_Id, f.fit
    FROM #fit_ps_T4 f
    JOIN (SELECT DISTINCT Pay_Sheet_Id, Eor_Employee_Id
          FROM #gross_ps_T4) g ON g.Pay_Sheet_Id = f.Pay_Sheet_Id
    WHERE g.Eor_Employee_Id IN ({eid_csv})""")
script_fit = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

cur.execute(f"""
    SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        SUM(tax.Amount * {R}) AS fit_f,
        SUM(tax.Amount * {RD}) AS fit_d
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type_Id = {FIT}
        AND emp.Eor_Employee_Id IN ({eid_csv}) {pye}
    GROUP BY ps.Pay_Sheet_Id, emp.Eor_Employee_Id""")
rc_ff, rc_fd = {}, {}
for r in cur.fetchall():
    k = (r[0], r[1])
    rc_ff[k] = float(r[2])
    rc_fd[k] = float(r[3])

fd, dd = 0, 0
for key in sorted(set(script_fit) | set(rc_ff)):
    sf = script_fit.get(key, 0.0)
    rf = rc_ff.get(key, 0.0)
    rd = rc_fd.get(key, 0.0)
    if abs(rf - sf) > 1e-7:
        fd += 1
        log(f"  PS={key[0]} EID={key[1]} script={sf:.6f} float={rf:.6f}"
            f" dec={rd:.6f} f_diff={rf-sf:+.10f} d_diff={rd-sf:+.10f}")
    if abs(rd - sf) > 1e-7:
        dd += 1
total_ps = len(set(script_fit) | set(rc_ff))
say(f"  Script vs FLOAT:       {fd} diffs / {total_ps}")
say(f"  Script vs DECIMAL(8,4): {dd} diffs / {total_ps}")

# === LEVEL 2: Script proration chain for first mismatcher ===
say(f"\n=== LEVEL 2: Script #gross_ps_T4 (mismatchers) ===")
cur.execute(f"""
    SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        G_Gross, Pay_Sheet_Gross, proration, pay_sheet_fit,
        prorated_fit, rownum
    FROM #gross_ps_T4
    WHERE Eor_Employee_Id IN ({eid_csv})
    ORDER BY Eor_Employee_Id, Pay_Sheet_Id, Work_State""")
for r in cur.fetchall():
    log(f"  PS={r[0]} EID={r[1]} st={r[2]:>2} gross={float(r[3]):>14.6f}"
        f" ps_gross={float(r[4] or 0):>14.6f}"
        f" ratio={float(r[5] or 0):>12.6f}"
        f" ps_fit={float(r[6] or 0):>14.6f}"
        f" prorated={float(r[7] or 0):>12.6f} rn={r[8]}")
say(f"  (Full chain in output file)")

# === LEVEL 3: Script final vs .dat ===
say(f"\n=== LEVEL 3: Script #taxes_province_T4 vs .dat ===")
cur.execute(f"""
    SELECT Eor_Employee_Id, State, incomeTax,
        CAST(ROUND(incomeTax * 100, 0) AS INT) AS cents
    FROM #taxes_province_T4
    WHERE Eor_Employee_Id IN ({eid_csv})
    ORDER BY Eor_Employee_Id, State""")
for r in cur.fetchall():
    dat = dat_by_id.get((r[0], r[1]))
    nm = name_map.get(r[0], ("?", "?"))
    tag = "MATCH" if dat == r[3] else f"DIFF(dat={dat})"
    say(f"  {nm[0]:<14} {r[1]:>2} tax={float(r[2]):>14.2f}"
        f" cents={r[3]:>10} {tag}")

# === CONCLUSION ===
say(f"\n=== CONCLUSION ===")
say(f"FLOAT mismatches:       {len(f_mm)}")
say(f"DECIMAL(8,4) mismatches: {len(d_mm)}")
say(f"FIT per PS diffs (script vs FLOAT): {fd}")
say(f"FIT per PS diffs (script vs DECIMAL): {dd}")
if not d_mm and fd > 0 and dd == 0:
    say(f"ROOT CAUSE: Python float {R} → SQL FLOAT arithmetic")
    say(f"  Script uses DECIMAL(8,4) → exact")
    say(f"  Recalc uses float literal → approximate")
    say(f"FIX: CONVERT(DECIMAL(8,4), {R}) in all recalc SQL")
elif not d_mm:
    say(f"ROOT CAUSE: FLOAT arithmetic (DECIMAL eliminates all mismatches)")
else:
    say(f"FLOAT alone doesn't explain all mismatches — deeper investigation needed")

with open("diag_step_by_step_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output → diag_step_by_step_output.txt")
cur.close()
conn.close()
