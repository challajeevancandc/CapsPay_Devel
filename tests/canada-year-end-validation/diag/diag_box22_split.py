"""Diagnostic: decompose Box 22 into PIT + FIT for mismatched employees.

Runs the recalc proration pipeline, then outputs intermediate values
(G_Gross, Pay_Sheet_Gross, proration, pay_sheet_fit, prorated_fit)
AND the PIT subquery separately, for each of the 3 mismatched employees.
"""
import sys
from pathlib import Path

_PARENT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_PARENT))

from dotenv import load_dotenv
load_dotenv(_PARENT / ".env")

import pyodbc
from config import DBConfig, ScriptParams, TAX_TYPE_IDS, TEST_EOR_ID
from recalc_queries import (
    _proration_gross_src, _tax_joins, _TF, _pye, _DB,
)

TARGET_NAMES = [
    ("MWAGFS", "KUKP", "QC"),
    ("OFEYNP", "QKQMUROAVUH", "QC"),
    ("JVCWORXQVP", "BLQFDXVF", "AB"),
]


def get_target_eids(conn, eor_id):
    """Resolve (last, first) → Eor_Employee_Id."""
    cur = conn.cursor()
    cur.execute(f"""
    SELECT DISTINCT emp.Eor_Employee_Id,
           UPPER(em.Last_Name), UPPER(em.First_Name)
    FROM {_DB}.Eo_Eor_Employee emp
    JOIN {_DB}.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    JOIN {_DB}.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ig.Eor_Id = {eor_id}""")
    lookup = {}
    for row in cur.fetchall():
        lookup[(row[1].strip(), row[2].strip())] = row[0]
    cur.close()
    result = {}
    for last, first, prov in TARGET_NAMES:
        eid = lookup.get((last, first))
        if eid:
            result[(last, first, prov)] = eid
        else:
            print(f"WARNING: {last}, {first} not found")
    return result


def run_diag(conn, p: ScriptParams, targets):
    """Run diagnostic queries for target employees."""
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    pye = _pye(p.p_year)
    FIT = TAX_TYPE_IDS['FIT']
    QC = TAX_TYPE_IDS['QC_PIT']
    R = f"CONVERT(DECIMAL(8,4), {p.exchange_rate})"
    eids = list(targets.values())
    eid_csv = ",".join(str(e) for e in eids)
    cur = conn.cursor()

    print("=" * 70)
    print("PART 1: PIT breakdown (non-FIT tax per employee per province)")
    print("=" * 70)
    cur.execute(f"""
    SELECT emp.Eor_Employee_Id, pt.State, pt.Tax_Type_Id, pt.Tax_Type,
        SUM(tax.Amount) AS usd_amount,
        SUM(tax.Amount * {p.exchange_rate}) AS cad_amount,
        COUNT(*) AS num_rows
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        AND emp.Eor_Employee_Id IN ({eid_csv})
    GROUP BY emp.Eor_Employee_Id, pt.State, pt.Tax_Type_Id, pt.Tax_Type
    ORDER BY emp.Eor_Employee_Id, pt.State, pt.Tax_Type_Id""")
    rows = cur.fetchall()
    for r in rows:
        zeroed = " [ZEROED]" if r[2] == QC else ""
        print(f"  EID={r[0]} State={r[1]} TaxType={r[2]} ({r[3]}) "
              f"USD={r[4]:.6f} CAD={r[5]:.6f} rows={r[6]}{zeroed}")

    # PIT totals per (employee, state) — recalc approach
    print("\nPIT totals per (employee, state) — recalc approach:")
    cur.execute(f"""
    SELECT emp.Eor_Employee_Id, pt.State,
        SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                 ELSE tax.Amount * {p.exchange_rate} END) AS pit_cad,
        CAST(ROUND(SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                 ELSE tax.Amount * {p.exchange_rate} END) * 100, 0) AS INT)
            AS pit_cents
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        AND emp.Eor_Employee_Id IN ({eid_csv})
    GROUP BY emp.Eor_Employee_Id, pt.State
    ORDER BY emp.Eor_Employee_Id, pt.State""")
    pit_map = {}
    for r in cur.fetchall():
        print(f"  EID={r[0]} State={r[1]} PIT_CAD={r[2]:.10f} "
              f"PIT_cents={r[3]}")
        pit_map[(r[0], r[1])] = (r[2], r[3])

    print("\n" + "=" * 70)
    print("PART 2: FIT proration pipeline — run full recalc, query temps")
    print("=" * 70)

    # Build and run the recalc SQL up to the proration, but WITHOUT
    # the final SELECT and WITHOUT dropping temps
    ins_tcg = _proration_gross_src(p, "Tc_Timecard_Gross", "tcg.G_Gross")
    ins_exp = _proration_gross_src(
        p, "Tc_Expense", "tcg.Expense_Amount",
        "AND tcg.Work_State = projloc.State")
    neg = "is_negative BIT NOT NULL DEFAULT 0"

    proration_sql = f"""
    SET NOCOUNT ON;
    DROP TABLE IF EXISTS #rc_gd;
    CREATE TABLE #rc_gd (Pay_Sheet_Id BIGINT, Eor_Employee_Id INT,
        Work_State VARCHAR(50), G_Gross DECIMAL(20,6), {neg});
    INSERT INTO #rc_gd (Pay_Sheet_Id,Eor_Employee_Id,Work_State,
        G_Gross,is_negative)
    {ins_tcg};
    INSERT INTO #rc_gd (Pay_Sheet_Id,Eor_Employee_Id,Work_State,
        G_Gross,is_negative)
    {ins_exp};
    DROP TABLE IF EXISTS #rc_gps;
    CREATE TABLE #rc_gps (Pay_Sheet_Id BIGINT, Eor_Employee_Id INT,
        Work_State VARCHAR(50), G_Gross DECIMAL(20,6),
        Pay_Sheet_Gross DECIMAL(20,6), proration DECIMAL(20,6),
        pay_sheet_fit DECIMAL(20,6), prorated_fit DECIMAL(20,6),
        {neg}, rownum INT);
    INSERT INTO #rc_gps (Pay_Sheet_Id,Eor_Employee_Id,Work_State,
        G_Gross,is_negative)
    SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        SUM(G_Gross)*{R}, is_negative
    FROM #rc_gd GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State,
        is_negative;
    UPDATE g SET g.rownum=a.rn FROM #rc_gps g JOIN (
        SELECT Pay_Sheet_Id, Work_State, is_negative,
            ROW_NUMBER() OVER (PARTITION BY Pay_Sheet_Id,is_negative
            ORDER BY Work_State) AS rn
        FROM #rc_gps) a
    ON a.Pay_Sheet_Id=g.Pay_Sheet_Id AND a.Work_State=g.Work_State
        AND a.is_negative=g.is_negative;
    UPDATE g SET g.Pay_Sheet_Gross=t.tg FROM #rc_gps g JOIN (
        SELECT Pay_Sheet_Id, is_negative, SUM(G_Gross) AS tg
        FROM #rc_gps GROUP BY Pay_Sheet_Id, is_negative) t
    ON t.Pay_Sheet_Id=g.Pay_Sheet_Id AND t.is_negative=g.is_negative;
    UPDATE g SET g.proration=IIF(ISNULL(Pay_Sheet_Gross,0)=0, 0,
        CONVERT(DECIMAL(20,2),g.G_Gross)
        /CONVERT(DECIMAL(20,2),Pay_Sheet_Gross)) FROM #rc_gps g;
    DROP TABLE IF EXISTS #rc_fps;
    CREATE TABLE #rc_fps (Pay_Sheet_Id BIGINT, {neg},
        fit DECIMAL(20,6));
    INSERT INTO #rc_fps (Pay_Sheet_Id, is_negative, fit)
    SELECT ps.Pay_Sheet_Id,
        ISNULL(tcha.Is_Negative_Adjustment,0), SUM(tax.Amount*{R})
    {_tax_joins()}
    LEFT JOIN {_DB}.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id=tch.Timecard_Header_Id
        AND tcha.Is_Deleted=0
    WHERE {tf} AND emp.Employee_Type_Id!=2
        AND pt.Tax_Type_Id={FIT} {pye}
    GROUP BY ps.Pay_Sheet_Id, ISNULL(tcha.Is_Negative_Adjustment, 0);
    UPDATE g SET g.pay_sheet_fit=f.fit FROM #rc_gps g
    JOIN #rc_fps f ON f.Pay_Sheet_Id=g.Pay_Sheet_Id
        AND f.is_negative=g.is_negative;
    UPDATE g SET g.prorated_fit=CONVERT(DECIMAL(20,2),
        proration*g.pay_sheet_fit) FROM #rc_gps g;
    UPDATE g SET g.prorated_fit=g.prorated_fit-a.diff
    FROM #rc_gps g JOIN (
        SELECT n.Pay_Sheet_Id, n.is_negative,
            SUM(n.prorated_fit)-n.pay_sheet_fit AS diff
        FROM #rc_gps o JOIN #rc_gps n
            ON n.Pay_Sheet_Id=o.Pay_Sheet_Id
            AND n.Work_State=o.Work_State
            AND n.is_negative=o.is_negative
        GROUP BY n.Pay_Sheet_Id, n.pay_sheet_fit, n.is_negative) a
    ON a.Pay_Sheet_Id=g.Pay_Sheet_Id AND a.is_negative=g.is_negative
        AND g.rownum=1;
    SET NOCOUNT OFF;
    """
    cur.execute(proration_sql)
    # consume any result sets from SET NOCOUNT
    while cur.nextset():
        pass

    # Now query #rc_gps for target employees
    print("\n#rc_gps rows for target employees:")
    print(f"  {'EID':>8} {'State':>5} {'neg':>3} {'rn':>2} "
          f"{'G_Gross':>14} {'PS_Gross':>14} {'proration':>12} "
          f"{'ps_fit':>14} {'pro_fit':>12}")
    cur.execute(f"""
    SELECT Eor_Employee_Id, Work_State, is_negative, rownum,
        G_Gross, Pay_Sheet_Gross, proration, pay_sheet_fit, prorated_fit
    FROM #rc_gps WHERE Eor_Employee_Id IN ({eid_csv})
    ORDER BY Eor_Employee_Id, Work_State, is_negative""")
    fit_map = {}
    for r in cur.fetchall():
        print(f"  {r[0]:>8} {r[1]:>5} {r[2]:>3} {r[3]:>2} "
              f"{r[4]:>14.6f} {r[5]:>14.6f} {r[6]:>12.6f} "
              f"{r[7]:>14.6f} {r[8]:>12.6f}")
        key = (r[0], r[1])
        fit_map[key] = fit_map.get(key, 0) + float(r[8] or 0)

    # FIT totals per (employee, state)
    print("\nFIT totals per (employee, state) — SUM(prorated_fit):")
    cur.execute(f"""
    SELECT Eor_Employee_Id, Work_State,
        SUM(ISNULL(prorated_fit, 0)) AS total_fit,
        CAST(ROUND(SUM(ISNULL(prorated_fit, 0)) * 100, 0) AS INT)
            AS fit_cents
    FROM #rc_gps WHERE Eor_Employee_Id IN ({eid_csv})
    GROUP BY Eor_Employee_Id, Work_State
    ORDER BY Eor_Employee_Id, Work_State""")
    for r in cur.fetchall():
        print(f"  EID={r[0]} State={r[1]} FIT_CAD={r[2]:.10f} "
              f"FIT_cents={r[3]}")
        fit_map[(r[0], r[1])] = (float(r[2]), int(r[3]))

    # Cleanup temps
    cur.execute("""DROP TABLE IF EXISTS #rc_gd;
    DROP TABLE IF EXISTS #rc_gps; DROP TABLE IF EXISTS #rc_fps;""")
    while cur.nextset():
        pass

    print("\n" + "=" * 70)
    print("PART 3: COMBINED — PIT + FIT = Box 22")
    print("=" * 70)
    print(f"  {'Name':>25} {'Prov':>4} {'PIT_CAD':>14} {'FIT_CAD':>14} "
          f"{'Sum_CAD':>14} {'PIT_c':>7} {'FIT_c':>7} {'Box22_c':>7}")
    for (last, first, prov), eid in targets.items():
        pit_cad, pit_c = pit_map.get((eid, prov), (0, 0))
        fit_cad, fit_c = fit_map.get((eid, prov), (0, 0))
        sum_cad = float(pit_cad) + float(fit_cad)
        box22 = int(round(sum_cad * 100))
        # Also compute via ROUND like SQL does
        print(f"  {last+', '+first:>25} {prov:>4} {pit_cad:>14.6f} "
              f"{fit_cad:>14.6f} {sum_cad:>14.6f} {pit_c:>7} "
              f"{fit_c:>7} {box22:>7}")

    cur.close()


def main():
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    p = ScriptParams(p_eor_id=TEST_EOR_ID)
    targets = get_target_eids(conn, p.p_eor_id)
    print(f"Params: year={p.p_year}, eor={p.p_eor_id}, rate={p.exchange_rate}")
    print(f"Targets: {targets}\n")
    run_diag(conn, p, targets)
    conn.close()


if __name__ == "__main__":
    main()
