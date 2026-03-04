"""Diagnostic: Compare script vs recalc manual FIT distribution for CEVSFMRO.

Script stores proportion base in DECIMAL(20,2) (#taxes_by_type_T4).
Recalc preserves full precision in #rc_ppit (SELECT INTO).
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent.parent))
import pyodbc
from config import DBConfig

RATE = 1.3978
RATE_DEC = f"CONVERT(DECIMAL(8,4), {RATE})"
EOR_ID = int(sys.argv[1]) if len(sys.argv) > 1 else 1
YEAR = 2025
LAST_NAME = "CEVSFMRO"
QC, FIT = 13330, 13319
PROVS = "'AB','BC','MB','NB','NL','NS','NT','NU','ON','PE','SK','YT'"
DB = "CapsPay"
PYE = f"""AND NOT EXISTS (
    SELECT 1 FROM {DB}.Tc_Timecard_Header adj
    JOIN {DB}.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id
        AND pso.Is_Deleted = 0
    WHERE adj.Is_Deleted = 0
      AND adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
      AND pso.Pay_Year < {YEAR})"""


def _q(cur, sql, params=()):
    cur.execute(sql, params)
    return cur.fetchall()


def _print_row(state, s_trunc, rc, label=""):
    diff = s_trunc - rc
    flag = " ***" if abs(diff) > 0.0001 else ""
    print(f"  [{state}]: script_dec20_2={s_trunc:.2f}  "
          f"recalc_full={rc:.10f}  diff={diff:.10f}{flag}")


def main():
    conn = pyodbc.connect(DBConfig.from_env().connection_string)
    cur = conn.cursor()

    # Find employee
    rows = _q(cur, f"""SET NOCOUNT ON;
    SELECT DISTINCT emp.Eor_Employee_Id FROM {DB}.Eo_Eor_Employee emp
    JOIN {DB}.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    JOIN {DB}.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
    JOIN {DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    WHERE empm.Last_Name = ? AND ps.Pay_Year = {YEAR} AND ig.Eor_Id = {EOR_ID}
        AND ps.Is_Deleted = 0 AND ig.Is_Deleted = 0""", (LAST_NAME,))
    if not rows:
        print(f"ERROR: {LAST_NAME} not found"); return
    emp_id = int(rows[0][0])
    print(f"Employee: {LAST_NAME} (ID={emp_id})\n{'=' * 90}")

    # Component 1: Auto PIT (Ps_Eor_Tax, excl FIT, QC zeroed)
    print("\n--- COMPONENT 1: Auto PIT (Ps_Eor_Tax) ---")
    rows = _q(cur, f"""SET NOCOUNT ON;
    SELECT pt.State,
        CAST(SUM(CASE WHEN pt.Tax_Type_Id={QC} THEN 0.0
                      ELSE tax.Amount*{RATE_DEC} END) AS DECIMAL(20,2)) AS s,
        SUM(CASE WHEN pt.Tax_Type_Id={QC} THEN 0.0
                 ELSE tax.Amount*{RATE} END) AS r
    FROM {DB}.Ps_Eor_Tax tax
    JOIN {DB}.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {DB}.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {DB}.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    WHERE ps.Pay_Year={YEAR} AND ig.Eor_Id={EOR_ID} AND ig.Is_Sent_To_Accounting=1
        AND tax.Is_Deleted=0 AND pt.Country='CA' AND emp.Employee_Type_Id!=2
        AND emp.Eor_Employee_Id={emp_id} AND pt.Tax_Type_Id!={FIT}
        AND pt.State IN ({PROVS}) {PYE}
    GROUP BY pt.State ORDER BY pt.State""")
    auto_s, auto_r = {}, {}
    for r in rows:
        auto_s[r[0]] = float(r[1]); auto_r[r[0]] = float(r[2])
        _print_row(r[0], float(r[1]), float(r[2]))

    # Component 2: Manual PIT (Tc_Timecard_Deduction, excl FIT='canada')
    print("\n--- COMPONENT 2: Manual PIT (Tc_Timecard_Deduction) ---")
    rows = _q(cur, f"""SET NOCOUNT ON;
    SELECT pt.State,
        CAST(SUM(tcd.Amount*{RATE_DEC}) AS DECIMAL(20,2)) AS s,
        SUM(tcd.Amount*{RATE}) AS r
    FROM {DB}.Tc_Timecard_Deduction tcd
    JOIN {DB}.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {DB}.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {DB}.Pr_Deduction_Type dedtype ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id AND dedtype.Is_Deleted = 0
    JOIN {DB}.Pr_Tax_Type pt ON pt.Country='CA'
        AND pt.State = CASE WHEN dedtype.Deduction_Type='canada' THEN ''
                            ELSE REPLACE(dedtype.Deduction_Type, 'can-', '') END
    WHERE ps.Pay_Year={YEAR} AND ig.Eor_Id={EOR_ID} AND ig.Is_Sent_To_Accounting=1
        AND tcd.Is_Deleted=0 AND emp.Employee_Type_Id!=2 AND dedtype.Deduction_Class_Id=13
        AND dedtype.Deduction_Type!='canada' AND pt.State IN ({PROVS})
        AND emp.Eor_Employee_Id={emp_id} {PYE}
    GROUP BY pt.State ORDER BY pt.State""")
    man_s, man_r = {}, {}
    if not rows:
        print("  (none)")
    for r in rows:
        man_s[r[0]] = float(r[1]); man_r[r[0]] = float(r[2])
        _print_row(r[0], float(r[1]), float(r[2]))

    # Component 3: Canadian gross check (prorated FIT exists?)
    print("\n--- COMPONENT 3: Canadian Gross ---")
    rows = _q(cur, f"""SET NOCOUNT ON;
    SELECT tcg.Work_State, SUM(tcg.G_Gross) AS gross
    FROM {DB}.Tc_Timecard_Gross tcg
    JOIN {DB}.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {DB}.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year={YEAR} AND ig.Eor_Id={EOR_ID} AND ig.Is_Sent_To_Accounting=1
        AND tcg.Is_Deleted=0 AND tcg.Is_Taxable=1 AND projloc.Country='CA'
        AND ps.Eor_Employee_Id={emp_id}
    GROUP BY tcg.Work_State ORDER BY tcg.Work_State""")
    if not rows:
        print("  (no Canadian gross — prorated FIT = 0)")
    for r in rows:
        print(f"  [{r[0]}]: gross={float(r[1]):.2f}")

    # Manual FIT total
    print("\n--- MANUAL FIT TOTAL ---")
    rows = _q(cur, f"""SET NOCOUNT ON;
    SELECT CAST(ROUND(SUM(tcd.Amount*{RATE_DEC})*100, 0) AS INT) AS sc,
           CAST(ROUND(SUM(tcd.Amount*{RATE})*100, 0) AS INT) AS rc
    FROM {DB}.Tc_Timecard_Deduction tcd
    JOIN {DB}.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {DB}.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {DB}.Pr_Deduction_Type dedtype ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id AND dedtype.Is_Deleted = 0
    WHERE ps.Pay_Year={YEAR} AND ig.Eor_Id={EOR_ID} AND ig.Is_Sent_To_Accounting=1
        AND tcd.Is_Deleted=0 AND emp.Employee_Type_Id!=2 AND dedtype.Deduction_Class_Id=13
        AND dedtype.Deduction_Type='canada' AND emp.Eor_Employee_Id={emp_id} {PYE}""")
    s_cents, rc_cents = int(rows[0][0]), int(rows[0][1])
    print(f"  Script cents={s_cents}  Recalc cents={rc_cents}  "
          f"Same? {'YES' if s_cents == rc_cents else 'NO ***'}")

    # Proportion base summary + distribution
    print("\n--- PROPORTION BASE + DISTRIBUTION ---")
    all_st = sorted(set(list(auto_s) + list(man_s) + list(auto_r) + list(man_r)))
    sb, rb = {}, {}
    for st in all_st:
        sb[st] = auto_s.get(st, 0) + man_s.get(st, 0)
        rb[st] = auto_r.get(st, 0) + man_r.get(st, 0)
    s_tot, r_tot = sum(sb.values()), sum(rb.values())
    active = [st for st in all_st if sb.get(st, 0) != 0 or rb.get(st, 0) != 0]

    for st in active:
        s_pct = sb[st] / s_tot * 100 if s_tot else 0
        r_pct = rb[st] / r_tot * 100 if r_tot else 0
        s_raw = s_cents * sb[st] / s_tot if s_tot else 0
        r_raw = rc_cents * rb[st] / r_tot if r_tot else 0
        flag = " ***" if round(s_raw) != round(r_raw) else ""
        print(f"  [{st}]: base_s={sb[st]:.2f} base_r={rb[st]:.10f}  "
              f"ratio_s={s_pct:.6f}% ratio_r={r_pct:.6f}%  "
              f"raw_s={s_raw:.4f}→{round(s_raw)} raw_r={r_raw:.4f}→{round(r_raw)}{flag}")
    print(f"  TOTALS: script={s_tot:.2f}  recalc={r_tot:.10f}")

    # After rounding correction
    print("\n--- AFTER ROUNDING CORRECTION ---")
    sd, rd = {}, {}
    for st in active:
        sd[st] = round(s_cents * sb[st] / s_tot) if s_tot else 0
        rd[st] = round(rc_cents * rb[st] / r_tot) if r_tot else 0
    if active:
        first = active[0]
        sd[first] = s_cents - sum(v for k, v in sd.items() if k != first)
        rd[first] = rc_cents - sum(v for k, v in rd.items() if k != first)
    for st in active:
        diff = sd[st] - rd[st]
        flag = " ***" if diff != 0 else ""
        print(f"  [{st}]: script={sd[st]}  recalc={rd[st]}  diff={diff}{flag}")

    print(f"\n{'=' * 90}")
    if sum(sd.values()) == sum(rd.values()) and any(sd[s] != rd[s] for s in active):
        print("ROOT CAUSE CONFIRMED: Same total, different per-province split.")
        print("DECIMAL(20,2) truncation in #taxes_by_type_T4 changes ratios.")

    cur.close()
    conn.close()


if __name__ == "__main__":
    main()
