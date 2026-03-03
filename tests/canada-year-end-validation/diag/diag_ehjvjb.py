"""Diagnostic v2: EHJVJB name collision investigation.

Full details → diag_ehjvjb_output.txt
Console → compact summary only
"""
import pyodbc
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from config import DBConfig, TAX_TYPE_IDS, SCRIPTS_DIR, T4_SCRIPT, TEST_EOR_ID
from dat_parser import parse_dat_output
from recalc_queries import (
    _tax_joins, _TF, _pye,
    get_employee_name_map, run_t4_recalc,
)
from sql_runner import run_script

db = DBConfig.from_env()
s = db.schema
log_lines = []


def log(msg=""):
    log_lines.append(msg)


def say(msg=""):
    """Print to console AND log to file."""
    print(msg)
    log_lines.append(msg)


print("Running T4 script...")
conn_script = pyodbc.connect(db.connection_string)
result = run_script(
    conn_script, SCRIPTS_DIR / T4_SCRIPT, override_eor_id=TEST_EOR_ID
)
conn_script.close()
data_recs, _ = parse_dat_output(result["raw_rows"], result["form_type"])
p = result["params"]
log(f"Got {len(data_recs)} .dat records")

conn = pyodbc.connect(db.connection_string)
cur = conn.cursor()
name_map = get_employee_name_map(conn, p.p_eor_id)

# --- CHECK 1: ALL employees named EHJVJB in name_map ---
log("=== CHECK 1: All EHJVJB entries in name_map ===")
ehjvjb_eids = []
for eid, (last, first) in name_map.items():
    if last == "EHJVJB":
        ehjvjb_eids.append(eid)
        log(f"  eid={eid} name=({last}, {first})")
log(f"  Total: {len(ehjvjb_eids)}")

# --- CHECK 2: id_by_name collision (diagnostic comparison) ---
log("=== CHECK 2: id_by_name collisions ===")
id_by_name = {}
collisions = {}
for eid, (last, first) in name_map.items():
    key = (last, first)
    if key in id_by_name:
        if key not in collisions:
            collisions[key] = [id_by_name[key]]
        collisions[key].append(eid)
    id_by_name[key] = eid

ehjvjb_collision = False
for (last, first), eids in sorted(collisions.items()):
    winner = id_by_name[(last, first)]
    tag = " *** EHJVJB ***" if last == "EHJVJB" else ""
    log(f"  ({last}, {first}): eids={eids} winner={winner}{tag}")
    if last == "EHJVJB":
        ehjvjb_collision = True
log(f"  Total collisions: {len(collisions)}")

# --- CHECK 3: Which EHJVJB eid has data? ---
log("=== CHECK 3: Tax data per EHJVJB eid ===")
tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
pye = _pye(p.p_year)
rate = p.exchange_rate
eid_has_data = {}

for eid in ehjvjb_eids:
    cur.execute(f"""
        SELECT COUNT(*), ISNULL(SUM(tax.Amount * {rate}), 0)
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND emp.Eor_Employee_Id = {eid} {pye}
    """)
    cnt, total = cur.fetchone()
    total = float(total)
    eid_has_data[eid] = cnt > 0
    log(f"  eid={eid}: {cnt} recs, total={total:.2f}"
        f" [{'HAS DATA' if cnt > 0 else 'NO DATA'}]")

    # Without PYE filter
    cur.execute(f"""
        SELECT COUNT(*), ISNULL(SUM(tax.Amount * {rate}), 0)
        {_tax_joins()}
        WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
            AND ig.Is_Sent_To_Accounting = 1 AND ps.Is_Deleted = 0
            AND tch.Is_Deleted = 0 AND ig.Is_Deleted = 0
            AND tax.Is_Deleted = 0 AND pt.Is_Deleted = 0
            AND pt.Country = 'CA' AND emp.Employee_Type_Id != 2
            AND emp.Eor_Employee_Id = {eid}
    """)
    cnt2, total2 = cur.fetchone()
    total2 = float(total2)
    if cnt2 != cnt:
        log(f"    (no PYE: {cnt2} recs, total={total2:.2f})")

# --- CHECK 4: Box 22 recalc per EHJVJB eid ---
log("=== CHECK 4: Box 22 recalc ===")
recalc = run_t4_recalc(conn, p)
box22 = recalc["box22"]
for eid in ehjvjb_eids:
    entries = {k: v for k, v in box22.items() if k[0] == eid}
    log(f"  eid={eid}: {entries if entries else 'NONE'}")

# --- CHECK 5: Test _recalc_to_name_keys simulation ---
log("=== CHECK 5: Test comparison simulation ===")
recalc_by_name = {}
overwrites = []
for (emp_id, province), value in box22.items():
    names = name_map.get(emp_id)
    if names:
        key = (names[0], names[1], province)
        if key in recalc_by_name:
            overwrites.append(
                f"  {key}: old={recalc_by_name[key]} new={value}"
            )
        recalc_by_name[key] = value

log(f"  Overwrites: {len(overwrites)}")
for line in overwrites:
    log(line)

ehjvjb_recalc = {
    k: v for k, v in recalc_by_name.items() if k[0] == "EHJVJB"
}
log(f"  EHJVJB recalc_by_name: {ehjvjb_recalc}")

# --- CHECK 6: .dat records ---
log("=== CHECK 6: .dat for EHJVJB ===")
dat_ehjvjb = []
for i, rec in enumerate(data_recs):
    if rec.get_text("recipient_last_name") == "EHJVJB":
        first = rec.get_text("recipient_first_name")
        prov = rec.get_text("province_of_employment")
        b14 = rec.get_raw("employment_income")
        b22 = rec.get_raw("income_tax_deducted")
        dat_ehjvjb.append((first, prov, b14, b22))
        log(f"  first={first} prov={prov} box14={b14} box22={b22}")

# --- CHECK 7: Test outcome for EHJVJB ---
log("=== CHECK 7: Test outcome ===")
test_results = []
for first, prov, b14, b22 in dat_ehjvjb:
    key = ("EHJVJB", first, prov)
    recalc_val = recalc_by_name.get(key, 0)
    dat_val = int(b22)
    diff = dat_val - recalc_val
    status = "PASS" if diff == 0 else f"FAIL (diff={diff:+d})"
    test_results.append(status)
    log(f"  {key}: dat={dat_val} recalc={recalc_val} -> {status}")

cur.close()
conn.close()

# --- Write full log to file ---
with open("diag_ehjvjb_output.txt", "w") as f:
    f.write("\n".join(log_lines) + "\n")

# --- Print COMPACT SUMMARY to console ---
say("\n========== EHJVJB DIAGNOSTIC SUMMARY ==========")
say(f"Employees named EHJVJB in name_map: {len(ehjvjb_eids)}")
say(f"  eids: {ehjvjb_eids}")
say(f"Name collisions (all names): {len(collisions)}")
say(f"EHJVJB is a collision: {ehjvjb_collision}")
if ehjvjb_collision:
    ehjvjb_name = name_map[ehjvjb_eids[0]]
    winner = id_by_name[ehjvjb_name]
    say(f"  id_by_name winner eid: {winner}")
    say(f"  eids with data: "
        f"{[e for e in ehjvjb_eids if eid_has_data.get(e)]}")
    say(f"  eids without data: "
        f"{[e for e in ehjvjb_eids if not eid_has_data.get(e)]}")
say(f".dat records for EHJVJB: {len(dat_ehjvjb)}")
for first, prov, b14, b22 in dat_ehjvjb:
    say(f"  prov={prov} box14={b14} box22={b22}")
say(f"recalc_by_name (test-style): {ehjvjb_recalc}")
say(f"Test overwrites from name collision: {len(overwrites)}")
say(f"Test outcome for EHJVJB: {test_results}")

verdict = "DIAGNOSTIC-ONLY" if not overwrites else "AFFECTS TESTS"
if len(ehjvjb_eids) <= 1:
    verdict = "NOT A COLLISION — deeper investigation needed"
say(f"\nVERDICT: {verdict}")
say(f"(Full details in diag_ehjvjb_output.txt)")
say("================================================")
