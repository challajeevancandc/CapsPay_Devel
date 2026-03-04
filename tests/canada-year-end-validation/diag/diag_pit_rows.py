"""Find EXACTLY where PIT differs: compare tax rows script vs CTE row-by-row."""
import re
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from recalc_queries import _tax_joins, _TF, _pye, get_employee_name_map
from sql_runner import (
    read_script, parse_declare_block, ensure_raw_data_off,
    ensure_eor_id, replace_schema_prefix, execute_sql,
)

db = DBConfig.from_env()
s = db.schema
out = []


def say(msg=""):
    print(msg)
    out.append(msg)


# Run script, keep temp tables
print("Running T4 script (keeping temp tables)...")
sql_path = SCRIPTS_DIR / T4_SCRIPT
sql_text = read_script(sql_path)
p = parse_declare_block(sql_text)
sql_text = ensure_raw_data_off(sql_text)
sql_text = ensure_eor_id(sql_text, TEST_EOR_ID)
p.p_eor_id = TEST_EOR_ID
sql_text = replace_schema_prefix(sql_text)
sql_text = re.sub(r'(?:\s*DROP TABLE IF EXISTS #\w+\s*;?\s*)+\s*$', '', sql_text)
conn = pyodbc.connect(db.connection_string)
execute_sql(conn, sql_text)
cur = conn.cursor()

name_map = get_employee_name_map(conn, p.p_eor_id)
tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
FIT = TAX_TYPE_IDS["FIT"]
QC = TAX_TYPE_IDS["QC_PIT"]
R = p.exchange_rate

# === STEP 1: Global comparison — row counts and sums ===
say("=== STEP 1: GLOBAL — script #tax_pay_sheets_T4 vs CTE ===")

# Script side: per (employee, state) from temp table
cur.execute(f"""
    SELECT t.Eor_Employee_Id, pt.State,
        COUNT(*) AS cnt,
        SUM(CASE WHEN t.Tax_Type_Id = {QC} THEN 0.0 ELSE t.Amount END) AS pit
    FROM #tax_pay_sheets_T4 t
    JOIN {s}.Pr_Tax_Type pt ON pt.Tax_Type_Id = t.Tax_Type_Id
        AND pt.Is_Deleted = 0
    WHERE t.Tax_Type_Id != {FIT} AND t.Employee_Type_Id != 2
    GROUP BY t.Eor_Employee_Id, pt.State""")
script_pit = {}
for r in cur.fetchall():
    script_pit[(r[0], r[1])] = (int(r[2]), float(r[3]))

# CTE side: same computation from source tables
cur.execute(f"""
    SELECT emp.Eor_Employee_Id, pt.State,
        COUNT(*) AS cnt,
        SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                 ELSE tax.Amount * {R} END) AS pit
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
    GROUP BY emp.Eor_Employee_Id, pt.State""")
cte_pit = {}
for r in cur.fetchall():
    cte_pit[(r[0], r[1])] = (int(r[2]), float(r[3]))

# Compare
cnt_diff = 0
sum_diff = 0
only_script = 0
only_cte = 0
all_keys = set(script_pit) | set(cte_pit)
for k in sorted(all_keys):
    sc = script_pit.get(k)
    ct = cte_pit.get(k)
    if sc and not ct:
        only_script += 1
    elif ct and not sc:
        only_cte += 1
    elif sc and ct:
        if sc[0] != ct[0]:
            cnt_diff += 1
        if abs(sc[1] - ct[1]) > 0.0001:
            sum_diff += 1

say(f"  Total keys: {len(all_keys)}")
say(f"  Script-only: {only_script}, CTE-only: {only_cte}")
say(f"  Row count diffs: {cnt_diff}")
say(f"  Sum diffs (>0.0001): {sum_diff}")

# === STEP 2: Show ALL diffs (count or sum) ===
say(f"\n=== STEP 2: ALL DIFFS ===")
for k in sorted(all_keys):
    sc = script_pit.get(k)
    ct = cte_pit.get(k)
    eid, prov = k
    nm = name_map.get(eid, ("?", "?"))
    if sc and not ct:
        say(f"  {nm[0]:<14} {prov:>2} SCRIPT-ONLY cnt={sc[0]} pit={sc[1]:.6f}")
    elif ct and not sc:
        say(f"  {nm[0]:<14} {prov:>2} CTE-ONLY cnt={ct[0]} pit={ct[1]:.6f}")
    elif sc and ct:
        cd = sc[0] - ct[0]
        sd = sc[1] - ct[1]
        if cd != 0 or abs(sd) > 0.0001:
            say(f"  {nm[0]:<14} {prov:>2} cnt: sc={sc[0]} cte={ct[0]}"
                f" diff={cd:+d} | pit: sc={sc[1]:.6f} cte={ct[1]:.6f}"
                f" diff={sd:+.6f}")

# === STEP 3: Per-row comparison for top mismatchers ===
say(f"\n=== STEP 3: PER-ROW for top mismatchers ===")
# Known mismatchers from diag_components
mm_names = ["TKNUD", "OXFUND", "QQGTBL", "MFG", "XELQHD"]
nm_to_eid = {}
for eid, (last, _) in name_map.items():
    nm_to_eid.setdefault(last, []).append(eid)

for nm_str in mm_names:
    for eid in nm_to_eid.get(nm_str, []):
        say(f"\n  --- {nm_str} (EID={eid}) ---")
        # Script rows
        cur.execute(f"""
            SELECT tch.Timecard_Header_Id, t.Tax_Type_Id, t.Amount
            FROM #tax_pay_sheets_T4 t
            JOIN {s}.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = t.Eor_Employee_Id  -- wrong join?
            WHERE t.Eor_Employee_Id = {eid} AND t.Tax_Type_Id != {FIT}
                AND t.Employee_Type_Id != 2
            ORDER BY t.Tax_Type_Id, t.Amount""")
        # Actually, #tax_pay_sheets_T4 doesn't have Timecard_Header_Id
        # Let me just compare per Tax_Type_Id
        cur.execute(f"""
            SELECT t.Tax_Type_Id, COUNT(*) AS cnt, SUM(t.Amount) AS total
            FROM #tax_pay_sheets_T4 t
            WHERE t.Eor_Employee_Id = {eid} AND t.Tax_Type_Id != {FIT}
                AND t.Employee_Type_Id != 2
            GROUP BY t.Tax_Type_Id
            ORDER BY t.Tax_Type_Id""")
        sc_types = {int(r[0]): (int(r[1]), float(r[2])) for r in cur.fetchall()}

        cur.execute(f"""
            SELECT pt.Tax_Type_Id, COUNT(*) AS cnt,
                SUM(tax.Amount * {R}) AS total
            {_tax_joins()}
            WHERE {tf} AND emp.Employee_Type_Id != 2
                AND pt.Tax_Type != '80-000-0000-FIT-000'
                AND emp.Eor_Employee_Id = {eid} {pye}
            GROUP BY pt.Tax_Type_Id
            ORDER BY pt.Tax_Type_Id""")
        cte_types = {int(r[0]): (int(r[1]), float(r[2])) for r in cur.fetchall()}

        all_types = set(sc_types) | set(cte_types)
        for tid in sorted(all_types):
            sc = sc_types.get(tid)
            ct = cte_types.get(tid)
            if sc and ct:
                cd = sc[0] - ct[0]
                sd = sc[1] - ct[1]
                marker = "" if (cd == 0 and abs(sd) < 0.0001) else " ***"
                say(f"    TT={tid:>6} sc_cnt={sc[0]:>3} cte_cnt={ct[0]:>3}"
                    f" diff={cd:+d} | sc_sum={sc[1]:>12.6f}"
                    f" cte_sum={ct[1]:>12.6f} diff={sd:>+.6f}{marker}")
            elif sc:
                say(f"    TT={tid:>6} SCRIPT-ONLY cnt={sc[0]} sum={sc[1]:.6f}")
            elif ct:
                say(f"    TT={tid:>6} CTE-ONLY cnt={ct[0]} sum={ct[1]:.6f}")

with open("diag_pit_rows_output.txt", "w") as f:
    f.write("\n".join(out) + "\n")
say(f"\nFull output -> diag_pit_rows_output.txt")
cur.close()
conn.close()
