"""Per-employee detail: V1 (D62) vs V2 (D22) vs script pf, with per-PS diffs."""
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

# === V1: D(20,6)/D(20,2) per (employee, province) ===
print("Running V1 (D62/D22)...")
cur.execute(f"""
    WITH {GROSS_CTES}
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
            CONVERT(DECIMAL(20,6),g.pg)
            / CONVERT(DECIMAL(20,2),t.tg) * f.fit
        )) AS pf
    FROM gps g
    JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State""")
v1_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

# === V2: D(20,2)/D(20,2) per (employee, province) ===
print("Running V2 (D22/D22)...")
cur.execute(f"""
    WITH {GROSS_CTES}
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
            CONVERT(DECIMAL(20,2),g.pg)
            / CONVERT(DECIMAL(20,2),t.tg) * f.fit
        )) AS pf
    FROM gps g
    JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State""")
v2_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

# === Script pf from temp tables ===
print("Reading script pf...")
cur.execute("""
    SELECT Eor_Employee_Id, Work_State,
        SUM(ISNULL(prorated_fit, 0)) AS pf
    FROM #gross_ps_T4
    GROUP BY Eor_Employee_Id, Work_State""")
sc_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

# === Per-employee comparison ===
say("=== PER-EMPLOYEE DETAIL: V1 (D62) vs V2 (D22) vs Script pf ===")
say(f"{'Name':<14} {'Pv':>2} | {'dat':>10} | {'pit':>12} | "
    f"{'v1_pf':>12} {'v2_pf':>12} {'sc_pf':>12} | "
    f"{'b22_v1':>10} {'b22_v2':>10} {'b22_sc':>10} | "
    f"{'v1':>4} {'v2':>4} {'sc':>4}")
say("-" * 145)

v1_mm_set, v2_mm_set = set(), set()
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    pit = rc_pit.get(key, 0.0)
    pf1 = v1_pf.get(key, 0.0)
    pf2 = v2_pf.get(key, 0.0)
    pfs = sc_pf.get(key, 0.0)
    b22_v1 = int(round((pit + pf1) * 100))
    b22_v2 = int(round((pit + pf2) * 100))
    b22_sc = int(round((pit + pfs) * 100))
    ok1 = dat == b22_v1
    ok2 = dat == b22_v2
    ok_s = dat == b22_sc
    if not ok1:
        v1_mm_set.add(key)
    if not ok2:
        v2_mm_set.add(key)
    # Show rows that mismatch under V1 or V2
    if not ok1 or not ok2:
        eid, prov = key
        nm = name_map.get(eid, ("?", "?"))
        t1 = "ok" if ok1 else f"{dat-b22_v1:+d}"
        t2 = "ok" if ok2 else f"{dat-b22_v2:+d}"
        ts = "ok" if ok_s else f"{dat-b22_sc:+d}"
        say(f"  {nm[0]:<14} {prov:>2} | {dat:>10} | {pit:>12.6f} | "
            f"{pf1:>12.6f} {pf2:>12.6f} {pfs:>12.6f} | "
            f"{b22_v1:>10} {b22_v2:>10} {b22_sc:>10} | "
            f"{t1:>4} {t2:>4} {ts:>4}")

say(f"\nV1 mismatches: {len(v1_mm_set)}")
say(f"V2 mismatches: {len(v2_mm_set)}")

# === Which 3 employees fixed by D22? ===
fixed_by_d22 = v1_mm_set - v2_mm_set
still_mm = v2_mm_set
say(f"\nFixed by D22 (in V1 but not V2): {len(fixed_by_d22)}")
for key in sorted(fixed_by_d22):
    eid, prov = key
    nm = name_map.get(eid, ("?", "?"))
    pf1 = v1_pf.get(key, 0.0)
    pf2 = v2_pf.get(key, 0.0)
    pfs = sc_pf.get(key, 0.0)
    say(f"  {nm[0]:<14} {prov:>2}  v1_pf={pf1:.6f}  v2_pf={pf2:.6f}"
        f"  sc_pf={pfs:.6f}  v1-sc={pf1-pfs:+.6f}  v2-sc={pf2-pfs:+.6f}")

# === Remaining 9: pf diff from script ===
say(f"\nStill mismatching under V2: {len(still_mm)}")
say(f"  {'Name':<14} {'Pv':>2}  {'v2_pf':>12} {'sc_pf':>12}"
    f"  {'v2-sc':>12}  {'pit':>12}  {'combined_err':>12}")
for key in sorted(still_mm):
    eid, prov = key
    nm = name_map.get(eid, ("?", "?"))
    pf2 = v2_pf.get(key, 0.0)
    pfs = sc_pf.get(key, 0.0)
    pit = rc_pit.get(key, 0.0)
    # Script PIT = script_total - script_pf
    cur.execute(f"""
        SELECT incomeTax FROM #taxes_province_T4
        WHERE Eor_Employee_Id = {eid} AND State = '{prov}'""")
    row = cur.fetchone()
    sc_total = float(row[0]) if row else 0.0
    sc_pit = sc_total - pfs
    pit_err = pit - sc_pit
    pf_err = pf2 - pfs
    combined = pit_err + pf_err
    say(f"  {nm[0]:<14} {prov:>2}  {pf2:>12.6f} {pfs:>12.6f}"
        f"  {pf_err:>+12.6f}  {pit_err:>+12.6f}  {combined:>+12.6f}")

# === Per-PS detail for remaining mismatchers ===
say(f"\n=== PER-PS DETAIL: V2 pf vs script pf (remaining {len(still_mm)}) ===")
mm_eids = {eid for eid, _ in still_mm}
if mm_eids:
    eid_csv = ",".join(str(e) for e in mm_eids)
    # V2 per-PS
    print("Running V2 per-PS...")
    cur.execute(f"""
        WITH {GROSS_CTES}
        SELECT g.Eor_Employee_Id, g.Work_State, g.Pay_Sheet_Id,
            g.pg AS province_gross, t.tg AS total_gross,
            CONVERT(DECIMAL(20,2),g.pg) / CONVERT(DECIMAL(20,2),t.tg) AS ratio,
            f.fit,
            IIF(ISNULL(t.tg,0)=0, 0.0,
                CONVERT(DECIMAL(20,2),g.pg)
                / CONVERT(DECIMAL(20,2),t.tg) * f.fit
            ) AS pf
        FROM gps g
        JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
        JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
        WHERE g.Eor_Employee_Id IN ({eid_csv})
        ORDER BY g.Eor_Employee_Id, g.Pay_Sheet_Id, g.Work_State""")
    v2_ps_rows = cur.fetchall()

    # Script per-PS
    cur.execute(f"""
        SELECT Eor_Employee_Id, Work_State, Pay_Sheet_Id,
            G_Gross, Pay_Sheet_Gross, proration,
            pay_sheet_fit, prorated_fit, rownum
        FROM #gross_ps_T4
        WHERE Eor_Employee_Id IN ({eid_csv})
        ORDER BY Eor_Employee_Id, Pay_Sheet_Id, Work_State""")
    sc_ps_rows = cur.fetchall()

    say(f"\n  --- Side-by-side per-PS diff ---")
    v2_map = {}
    for r in v2_ps_rows:
        k = (r[0], r[1], r[2])  # eid, state, ps
        v2_map[k] = (float(r[3]), float(r[4]), float(r[5]),
                      float(r[6]), float(r[7]))
    sc_map = {}
    for r in sc_ps_rows:
        k = (r[0], r[1], r[2])
        sc_map[k] = (float(r[3]), float(r[4] or 0), float(r[5] or 0),
                      float(r[6] or 0), float(r[7] or 0), int(r[8]))
    for k in sorted(set(v2_map) | set(sc_map)):
        eid, st, ps = k
        nm = name_map.get(eid, ("?", "?"))
        v = v2_map.get(k)
        sc = sc_map.get(k)
        if v and sc:
            pf_diff = v[4] - sc[4]
            g_diff = v[0] - sc[0]
            fit_diff = v[3] - sc[3]
            ratio_diff = v[2] - sc[2]
            say(f"  {nm[0]:<14} {st:>2} PS={ps}"
                f"  pf_diff={pf_diff:>+.6f}"
                f"  g_diff={g_diff:>+.6f}"
                f"  ratio_diff={ratio_diff:>+.10f}"
                f"  fit_diff={fit_diff:>+.6f}"
                f"  sc_rn={sc[5]}")

with open("diag_pf_detail_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output -> diag_pf_detail_output.txt")
cur.close()
conn.close()
