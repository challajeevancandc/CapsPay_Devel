"""Test multiple prorated FIT formula variants to find the best match.

Combines each pf variant with recalc PIT and counts Box 22 mismatches.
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
sql_text = re.sub(
    r'(?:\s*DROP TABLE IF EXISTS #\w+\s*;?\s*)+\s*$', '', sql_text)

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

# Recalc PIT (constant across all variants)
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


# === Gross source helpers ===
def gsrc_pre(tbl, amt, rate, sflt=""):
    """Pre-aggregation multiply: raw * rate per row, then SUM."""
    loc = "tch" if tbl == "Tc_Other_Pay" else "tcg"
    return f"""SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        tcg.Work_State, {amt} * {rate} AS G_Gross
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


def gsrc_post(tbl, amt, sflt=""):
    """Post-aggregation: raw value only (rate applied after SUM)."""
    loc = "tch" if tbl == "Tc_Other_Pay" else "tcg"
    return f"""SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        tcg.Work_State, {amt} AS raw_gross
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


def build_pf_sql(gross_mode, rate, num_prec, den_prec):
    """Build prorated FIT SQL with specified options.

    gross_mode: 'pre' or 'post'
    rate: rate expression for gross and FIT
    num_prec: 'D62' or 'D22' — precision for ratio numerator
    den_prec: 'D22' (always D(20,2) for denominator)
    """
    if gross_mode == "pre":
        g1 = gsrc_pre("Tc_Timecard_Gross", "tcg.G_Gross", rate)
        g2 = gsrc_pre("Tc_Expense", "tcg.Expense_Amount", rate,
                       "AND tcg.Work_State = projloc.State")
        gps_expr = "SUM(G_Gross)"
        gt_expr = "SUM(G_Gross)"
    else:  # post
        g1 = gsrc_post("Tc_Timecard_Gross", "tcg.G_Gross")
        g2 = gsrc_post("Tc_Expense", "tcg.Expense_Amount",
                        "AND tcg.Work_State = projloc.State")
        gps_expr = f"SUM(raw_gross) * {rate}"
        gt_expr = f"SUM(raw_gross) * {rate}"

    num_conv = ("CONVERT(DECIMAL(20,6),g.pg)" if num_prec == "D62"
                else "CONVERT(DECIMAL(20,2),g.pg)")

    gd_col = "G_Gross" if gross_mode == "pre" else "raw_gross"

    return f"""
    WITH gd AS ({g1} UNION ALL {g2}),
    gps AS (SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        {gps_expr} AS pg FROM gd
        GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State),
    gt AS (SELECT Pay_Sheet_Id, {gt_expr} AS tg
        FROM gd GROUP BY Pay_Sheet_Id),
    fps AS (
        SELECT ps.Pay_Sheet_Id, SUM(tax.Amount * {rate}) AS fit
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type_Id = {FIT} {pye}
        GROUP BY ps.Pay_Sheet_Id)
    SELECT g.Eor_Employee_Id, g.Work_State,
        SUM(IIF(ISNULL(t.tg,0)=0, 0.0,
            {num_conv}
            / CONVERT(DECIMAL(20,2),t.tg) * f.fit
        )) AS pf
    FROM gps g
    JOIN gt t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
    GROUP BY g.Eor_Employee_Id, g.Work_State"""


def run_variant(label, sql):
    """Run a pf variant, combine with PIT, count mismatches."""
    cur.execute(sql)
    pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}
    mm = 0
    for key in dat_by_id:
        dat = dat_by_id[key]
        pit = rc_pit.get(key, 0.0)
        p = pf.get(key, 0.0)
        val = int(round((pit + p) * 100))
        if dat != val:
            mm += 1
    return mm


# === Test variants ===
variants = [
    ("V1: pre-mult, float,  D62/D22 (current)",
     build_pf_sql("pre", str(R), "D62", "D22")),
    ("V2: pre-mult, float,  D22/D22",
     build_pf_sql("pre", str(R), "D22", "D22")),
    ("V3: pre-mult, DEC84,  D62/D22",
     build_pf_sql("pre", RD, "D62", "D22")),
    ("V4: pre-mult, DEC84,  D22/D22",
     build_pf_sql("pre", RD, "D22", "D22")),
    ("V5: post-mult, float, D62/D22",
     build_pf_sql("post", str(R), "D62", "D22")),
    ("V6: post-mult, float, D22/D22",
     build_pf_sql("post", str(R), "D22", "D22")),
    ("V7: post-mult, DEC84, D62/D22",
     build_pf_sql("post", RD, "D62", "D22")),
    ("V8: post-mult, DEC84, D22/D22",
     build_pf_sql("post", RD, "D22", "D22")),
]

say("=== PRORATED FIT VARIANTS ===")
say(f"  (All combined with recalc PIT, counting Box 22 mismatches)\n")

for label, sql in variants:
    print(f"Running {label}...")
    mm = run_variant(label, sql)
    say(f"  {label}: {mm} mismatches")

# Also test: script's exact pf (baseline)
cur.execute("""
    SELECT Eor_Employee_Id, Work_State,
        SUM(ISNULL(prorated_fit, 0)) AS pf
    FROM #gross_ps_T4
    GROUP BY Eor_Employee_Id, Work_State""")
sc_pf = {(r[0], r[1]): float(r[2]) for r in cur.fetchall()}
mm_sc = 0
for key in dat_by_id:
    dat = dat_by_id[key]
    pit = rc_pit.get(key, 0.0)
    p = sc_pf.get(key, 0.0)
    val = int(round((pit + p) * 100))
    if dat != val:
        mm_sc += 1
say(f"\n  BASELINE (script pf from temp tables): {mm_sc} mismatches")

with open("diag_pf_variants_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output → diag_pf_variants_output.txt")
cur.close()
conn.close()
