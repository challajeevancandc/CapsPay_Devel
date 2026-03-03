"""Diagnostic: Isolate which component (PIT or prorated FIT) causes Box 22 diffs.

Tests:
  MIX-A: recalc PIT + SCRIPT prorated FIT → how many mismatches?
  MIX-B: SCRIPT PIT (total - pf) + recalc prorated FIT → how many mismatches?
  FULL:  recalc PIT + recalc prorated FIT → baseline (expect 12)

If MIX-A = 0: diff is entirely in prorated FIT.
If MIX-B = 0: diff is entirely in PIT.
Also compares prorated FIT values directly (script vs recalc).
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

# === CHECK 0: How many CA tax types per province? ===
say("=== CHECK 0: CA tax types per province (Pr_Tax_Type) ===")
cur.execute(f"""
    SELECT pt.State, COUNT(*) AS cnt,
        SUM(CASE WHEN pt.Tax_Type = '80-000-0000-FIT-000' THEN 1 ELSE 0 END) AS fit
    FROM {s}.Pr_Tax_Type pt
    WHERE pt.Country = 'CA' AND pt.State != '' AND pt.Is_Deleted = 0
    GROUP BY pt.State ORDER BY pt.State""")
for r in cur.fetchall():
    say(f"  {r[0]}: {r[1]} types ({r[2]} FIT)")

# === Script components ===
print("Reading script prorated FIT from #gross_ps_T4...")
cur.execute("""
    SELECT Eor_Employee_Id, Work_State,
        SUM(ISNULL(prorated_fit, 0)) AS pf
    FROM #gross_ps_T4
    GROUP BY Eor_Employee_Id, Work_State""")
sc_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

print("Reading script total from #taxes_province_T4...")
cur.execute("""
    SELECT Eor_Employee_Id, State, incomeTax
    FROM #taxes_province_T4""")
sc_total = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

# === Recalc PIT (approach A, no per-type rounding) ===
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

# === Recalc prorated FIT (approach A — NO D(20,2) wrapper, matches diag_step_by_step) ===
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
print("Running recalc prorated FIT...")
cur.execute(f"""
    WITH gd AS ({g1} UNION ALL {g2}),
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
        GROUP BY ps.Pay_Sheet_Id)
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
            CONVERT(DECIMAL(20,6),g.pg)
            / CONVERT(DECIMAL(20,2),t.tg) * f.fit
        )) AS pf
    FROM gps g
    JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State""")
rc_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}

# === Compare ===
say("\n=== COMPONENT COMPARISON ===")
hdr = (f"  {'Name':<14} {'Pv':>2} | {'dat':>10} | "
       f"{'sc_pf':>10} {'rc_pf':>10} {'pf_diff':>10} | "
       f"{'sc_pit':>10} {'rc_pit':>10} {'pit_diff':>10} | "
       f"{'FULL':>7} {'MIX-A':>7} {'MIX-B':>7}")
say(hdr)
say("-" * len(hdr))

full_mm, mix_a_mm, mix_b_mm = 0, 0, 0
details = []
for key in sorted(dat_by_id):
    dat = dat_by_id[key]
    pit = rc_pit.get(key, 0.0)
    pf = rc_pf.get(key, 0.0)
    s_pf = sc_pf.get(key, 0.0)
    s_total = sc_total.get(key, 0.0)
    s_pit = s_total - s_pf  # script PIT = total minus prorated FIT

    full = int(round((pit + pf) * 100))
    mix_a = int(round((pit + s_pf) * 100))    # recalc PIT + script pf
    mix_b = int(round((s_pit + pf) * 100))    # script PIT + recalc pf

    f_ok = (dat == full)
    a_ok = (dat == mix_a)
    b_ok = (dat == mix_b)
    if not f_ok:
        full_mm += 1
    if not a_ok:
        mix_a_mm += 1
    if not b_ok:
        mix_b_mm += 1

    if not f_ok:
        eid, prov = key
        nm = name_map.get(eid, ("?", "?"))
        pf_d = pf - s_pf
        pit_d = pit - s_pit
        f_tag = "ok" if f_ok else f"{dat-full:+d}"
        a_tag = "ok" if a_ok else f"{dat-mix_a:+d}"
        b_tag = "ok" if b_ok else f"{dat-mix_b:+d}"
        say(f"  {nm[0]:<14} {prov:>2} | {dat:>10} | "
            f"{s_pf:>10.4f} {pf:>10.4f} {pf_d:>+10.6f} | "
            f"{s_pit:>10.4f} {pit:>10.4f} {pit_d:>+10.6f} | "
            f"{f_tag:>7} {a_tag:>7} {b_tag:>7}")
        details.append((key, pf_d, pit_d))

say(f"\n=== SUMMARY ===")
say(f"  FULL  (recalc PIT + recalc pf):  {full_mm} mismatches")
say(f"  MIX-A (recalc PIT + SCRIPT pf):  {mix_a_mm} mismatches")
say(f"  MIX-B (SCRIPT PIT + recalc pf):  {mix_b_mm} mismatches")
say(f"")
if mix_a_mm == 0 and full_mm > 0:
    say(f"*** DIFF IS ENTIRELY IN PRORATED FIT ***")
    say(f"  Recalc PIT is correct.")
    say(f"  Fix prorated FIT to match script's proration chain.")
elif mix_b_mm == 0 and full_mm > 0:
    say(f"*** DIFF IS ENTIRELY IN PIT ***")
    say(f"  Recalc prorated FIT is correct.")
    say(f"  Fix PIT calculation.")
elif mix_a_mm < full_mm or mix_b_mm < full_mm:
    say(f"  Diff is in BOTH components.")
    say(f"  MIX-A reduces: {full_mm} → {mix_a_mm} (pf accounts for "
        f"{full_mm - mix_a_mm})")
    say(f"  MIX-B reduces: {full_mm} → {mix_b_mm} (pit accounts for "
        f"{full_mm - mix_b_mm})")

# === Prorated FIT detail for mismatchers ===
if details:
    say(f"\n=== PRORATED FIT: per-PS comparison (top mismatchers) ===")
    sample_eids = set()
    for (eid, _), pf_d, pit_d in details[:5]:
        sample_eids.add(eid)
    if sample_eids:
        eid_csv = ",".join(str(e) for e in sample_eids)
        cur.execute(f"""
            SELECT Eor_Employee_Id, Work_State, Pay_Sheet_Id,
                G_Gross, Pay_Sheet_Gross, proration,
                pay_sheet_fit, prorated_fit, rownum
            FROM #gross_ps_T4
            WHERE Eor_Employee_Id IN ({eid_csv})
            ORDER BY Eor_Employee_Id, Pay_Sheet_Id, Work_State""")
        say(f"  Script #gross_ps_T4:")
        for r in cur.fetchall():
            nm = name_map.get(r[0], ("?", "?"))
            log(f"    {nm[0]:<14} {r[1]:>2} PS={r[2]} "
                f"G={float(r[3]):>12.6f} PSG={float(r[4] or 0):>12.6f} "
                f"ratio={float(r[5] or 0):>10.6f} "
                f"fit={float(r[6] or 0):>12.6f} "
                f"pf={float(r[7] or 0):>10.6f} rn={r[8]}")
        say(f"  (Details in output file)")

with open("diag_components_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output → diag_components_output.txt")
cur.close()
conn.close()
