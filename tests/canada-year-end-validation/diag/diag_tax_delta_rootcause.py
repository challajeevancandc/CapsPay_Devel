"""Root cause analysis: Where are the extra tax records in Excel?

Ps_Eor_Tax only links via Timecard_Header_Id (no Pay_Sheet_Id).
Check if records are lost due to:
1. tch.Is_Deleted = 1 (deleted timecards)
2. Pay_Year mismatch
3. Timecard_Header_Id NULL or dangling

Usage: python3 diag/diag_tax_delta_rootcause.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import pyodbc
from config import DBConfig

YEAR = 2025

PAI_EIDS = [1786509, 1963571, 1860177, 1786507, 1951464,
            1918757, 1918773, 1787379, 1999308, 1917900]
CAPS_EIDS = [1633789, 1961842, 1738492, 1493276, 1319696,
             1997611, 1858994, 1751225, 1740881]


def run(conn, schema):
    for eor_name, eor_id, eids in [
        ("CAPS", 1, CAPS_EIDS), ("PAI", 3, PAI_EIDS)
    ]:
        eid_list = ",".join(str(e) for e in eids)
        print(f"\n{'='*70}")
        print(f"  {eor_name} — {len(eids)} employees")
        print(f"{'='*70}")

        # Q1: ALL Ps_Eor_Tax via tch → ps, NO Is_Deleted
        # filters on tch, no Pay_Year filter
        print("\n--- Q1: Ps_Eor_Tax with RELAXED filters ---")
        print("  (no tch.Is_Deleted, no Pay_Year, "
              "no Is_Sent_To_Accounting)")
        sql = f"""
        SELECT emp.Eor_Employee_Id, tax.Tax_Type_Id,
               COUNT(*) as cnt, SUM(tax.Amount) as total
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
            AND emp.Is_Deleted = 0
        WHERE ig.Eor_Id = {eor_id}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
        GROUP BY emp.Eor_Employee_Id, tax.Tax_Type_Id
        ORDER BY emp.Eor_Employee_Id"""
        cur = conn.cursor()
        cur.execute(sql)
        for r in cur.fetchall():
            print(f"  EID={r[0]} Type={r[1]} cnt={r[2]} "
                  f"total={float(r[3]):.2f}")
        cur.close()

        # Q2: Same but WITH tch.Is_Deleted = 0
        print("\n--- Q2: Same but WITH tch.Is_Deleted = 0 ---")
        sql = f"""
        SELECT emp.Eor_Employee_Id, tax.Tax_Type_Id,
               COUNT(*) as cnt, SUM(tax.Amount) as total
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
            AND emp.Is_Deleted = 0
        WHERE ig.Eor_Id = {eor_id}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
        GROUP BY emp.Eor_Employee_Id, tax.Tax_Type_Id
        ORDER BY emp.Eor_Employee_Id"""
        cur = conn.cursor()
        cur.execute(sql)
        for r in cur.fetchall():
            print(f"  EID={r[0]} Type={r[1]} cnt={r[2]} "
                  f"total={float(r[3]):.2f}")
        cur.close()

        # Q3: Check for deleted timecards with tax records
        print("\n--- Q3: Tax on DELETED timecards ---")
        sql = f"""
        SELECT emp.Eor_Employee_Id,
               SUM(CASE WHEN tch.Is_Deleted = 0
                   THEN tax.Amount ELSE 0 END) as active_amt,
               SUM(CASE WHEN tch.Is_Deleted = 1
                   THEN tax.Amount ELSE 0 END) as deleted_amt,
               SUM(CASE WHEN tch.Is_Deleted = 1
                   THEN 1 ELSE 0 END) as deleted_cnt
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        WHERE ig.Eor_Id = {eor_id} AND ps.Pay_Year = {YEAR}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
            AND ig.Is_Sent_To_Accounting = 1
        GROUP BY emp.Eor_Employee_Id
        HAVING SUM(CASE WHEN tch.Is_Deleted = 1
                   THEN tax.Amount ELSE 0 END) != 0
        ORDER BY emp.Eor_Employee_Id"""
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()
        if not rows:
            print("  No deleted timecards with tax records.")
        for r in rows:
            print(f"  EID={r[0]}: active={float(r[1]):.2f} "
                  f"deleted={float(r[2]):.2f} "
                  f"deleted_cnt={r[3]}")
        cur.close()

        # Q4: Check for tax on different Pay_Year
        print("\n--- Q4: Tax by Pay_Year ---")
        sql = f"""
        SELECT emp.Eor_Employee_Id, ps.Pay_Year,
               COUNT(*) as cnt, SUM(tax.Amount) as total
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        WHERE ig.Eor_Id = {eor_id}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
            AND ig.Is_Sent_To_Accounting = 1
        GROUP BY emp.Eor_Employee_Id, ps.Pay_Year
        ORDER BY emp.Eor_Employee_Id, ps.Pay_Year"""
        cur = conn.cursor()
        cur.execute(sql)
        for r in cur.fetchall():
            flag = " ***" if r[1] != YEAR else ""
            print(f"  EID={r[0]} Year={r[1]} cnt={r[2]} "
                  f"total={float(r[3]):.2f}{flag}")
        cur.close()

        # Q5: Dangling Timecard_Header_Ids
        print("\n--- Q5: Dangling/NULL Timecard_Header_Id ---")
        sql = f"""
        SELECT COUNT(*) as cnt, SUM(tax.Amount) as total
        FROM {schema}.Ps_Eor_Tax tax
        LEFT JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        WHERE tax.Is_Deleted = 0
            AND tax.Tax_Type_Id = 13319
            AND (tch.Timecard_Header_Id IS NULL
                 OR tax.Timecard_Header_Id IS NULL)"""
        cur = conn.cursor()
        cur.execute(sql)
        r = cur.fetchone()
        print(f"  Global dangling/NULL: cnt={r[0]} "
              f"total={float(r[1]) if r[1] else 0:.2f}")
        cur.close()

        # Q6: Check Timecard_Header_Void_Id
        print("\n--- Q6: Void timecards ---")
        sql = f"""
        SELECT emp.Eor_Employee_Id,
               COUNT(*) as cnt, SUM(tax.Amount) as total
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        WHERE ig.Eor_Id = {eor_id} AND ps.Pay_Year = {YEAR}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
            AND ig.Is_Sent_To_Accounting = 1
            AND tax.Timecard_Header_Void_Id IS NOT NULL
        GROUP BY emp.Eor_Employee_Id
        ORDER BY emp.Eor_Employee_Id"""
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()
        if not rows:
            print("  No void records.")
        for r in rows:
            print(f"  EID={r[0]}: cnt={r[1]} "
                  f"total={float(r[2]):.2f}")
        cur.close()

        # Q7: Check the Country filter on projloc
        print("\n--- Q7: FIT with/without CA country filter ---")
        sql = f"""
        SELECT emp.Eor_Employee_Id,
            SUM(tax.Amount) as total_all,
            SUM(CASE WHEN pl.Country = 'CA'
                THEN tax.Amount ELSE 0 END) as total_ca
        FROM {schema}.Ps_Eor_Tax tax
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        JOIN {schema}.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        LEFT JOIN {schema}.Cl_Project_Location pl
            ON pl.Project_Location_Id = tch.Project_Location_Id
        WHERE ig.Eor_Id = {eor_id} AND ps.Pay_Year = {YEAR}
            AND tax.Is_Deleted = 0
            AND emp.Eor_Employee_Id IN ({eid_list})
            AND tax.Tax_Type_Id = 13319
            AND ig.Is_Sent_To_Accounting = 1
        GROUP BY emp.Eor_Employee_Id
        ORDER BY emp.Eor_Employee_Id"""
        cur = conn.cursor()
        cur.execute(sql)
        for r in cur.fetchall():
            d = float(r[1]) - float(r[2])
            flag = f" *** non-CA={d:.2f}" if abs(d) > 0.01 else ""
            print(f"  EID={r[0]}: all={float(r[1]):.2f} "
                  f"CA_only={float(r[2]):.2f}{flag}")
        cur.close()


def main():
    db = DBConfig.from_env()
    conn = pyodbc.connect(db.connection_string)
    run(conn, db.schema)
    conn.close()
    print("\nDone.")


if __name__ == "__main__":
    main()
