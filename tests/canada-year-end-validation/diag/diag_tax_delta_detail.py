"""Deep-dive into tax mismatches between Excel report and DB.

For each mismatched tax type, compare DB results with and without
the Is_Sent_To_Accounting filter to identify root cause.

Usage: python3 diag/diag_tax_delta_detail.py
"""
import sys
from pathlib import Path
from collections import defaultdict

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import openpyxl
import pyodbc
from config import DBConfig

EXCEL = Path(__file__).resolve().parent.parent / \
    "Canadian Wages and Taxes report 2025.xlsx"
EOR_MAP = {"CAPS": 1, "PAI": 3}
YEAR = 2025

TAX_DESC_MAP = {
    "CANADA FEDERAL TAX": 13319,
    "CANADA- BRITISH COLUMBIA PROVINCIAL TAX": 13321,
    "CANADA- NEW BRUNSWICK PROVINCIAL TAX": 13323,
    "CANADA- NOVA SCOTIA PROVINCIAL TAX": 13326,
    "CANADA- ONTARIO PROVINCIAL TAX": 13328,
}


def read_excel():
    """Read Raw Data and aggregate by (EOR, EID, tax_type)."""
    wb = openpyxl.load_workbook(str(EXCEL), data_only=True)
    ws = wb["Raw Data"]
    per_emp = defaultdict(lambda: defaultdict(float))
    for r in range(2, ws.max_row + 1):
        eor = ws.cell(r, 2).value
        tax_desc = ws.cell(r, 11).value
        amount = ws.cell(r, 12).value
        eid = ws.cell(r, 25).value
        if eor is None or amount is None or eid is None:
            continue
        per_emp[(eor, int(eid))][tax_desc] += float(amount)
    return per_emp


def query_taxes_with_and_without_filter(conn, schema, eor_id, tax_id):
    """Get taxes per employee WITH and WITHOUT Is_Sent_To_Accounting."""
    base = f"""
    SELECT emp.Eor_Employee_Id, SUM(tax.Amount) AS total_tax
    FROM {schema}.Ps_Eor_Tax tax
    JOIN {schema}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    JOIN {schema}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {schema}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
    JOIN {schema}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        AND emp.Is_Deleted = 0
    WHERE ps.Pay_Year = {YEAR} AND ig.Eor_Id = {eor_id}
        AND tax.Is_Deleted = 0 AND tax.Tax_Type_Id = {tax_id}
        {{filter}}
    GROUP BY emp.Eor_Employee_Id"""

    cur = conn.cursor()
    # WITH filter
    cur.execute(base.format(filter="AND ig.Is_Sent_To_Accounting = 1"))
    with_filter = {}
    for row in cur.fetchall():
        with_filter[row[0]] = round(float(row[1]), 2)

    # WITHOUT filter
    cur.execute(base.format(filter=""))
    without_filter = {}
    for row in cur.fetchall():
        without_filter[row[0]] = round(float(row[1]), 2)

    cur.close()
    return with_filter, without_filter


def query_mismatched_employee_details(conn, schema, eor_id, tax_id, eids):
    """For specific employees, get pay sheet details."""
    if not eids:
        return {}
    eid_list = ",".join(str(e) for e in eids)
    sql = f"""
    SELECT emp.Eor_Employee_Id, ps.Pay_Sheet_Id,
           ig.Is_Sent_To_Accounting, SUM(tax.Amount) AS tax_amt
    FROM {schema}.Ps_Eor_Tax tax
    JOIN {schema}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    JOIN {schema}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {schema}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
    JOIN {schema}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        AND emp.Is_Deleted = 0
    WHERE ps.Pay_Year = {YEAR} AND ig.Eor_Id = {eor_id}
        AND tax.Is_Deleted = 0 AND tax.Tax_Type_Id = {tax_id}
        AND emp.Eor_Employee_Id IN ({eid_list})
    GROUP BY emp.Eor_Employee_Id, ps.Pay_Sheet_Id,
             ig.Is_Sent_To_Accounting
    ORDER BY emp.Eor_Employee_Id, ig.Is_Sent_To_Accounting"""
    cur = conn.cursor()
    cur.execute(sql)
    result = defaultdict(list)
    for row in cur.fetchall():
        result[row[0]].append({
            "ps_id": row[1], "sent_acct": row[2],
            "amount": round(float(row[3]), 2)
        })
    cur.close()
    return result


def main():
    xl = read_excel()
    db = DBConfig.from_env()
    conn = pyodbc.connect(db.connection_string)

    for eor_name, eor_id in sorted(EOR_MAP.items()):
        print(f"\n{'='*70}")
        print(f"  {eor_name} (Eor_Id={eor_id})")
        print(f"{'='*70}")

        xl_eids = {eid for (e, eid) in xl if e == eor_name}

        for tax_desc, tax_id in sorted(TAX_DESC_MAP.items()):
            with_f, without_f = query_taxes_with_and_without_filter(
                conn, db.schema, eor_id, tax_id)

            # Get Excel values for this tax type
            xl_tax = {}
            for (e, eid) in xl:
                if e != eor_name:
                    continue
                val = round(xl[(e, eid)].get(tax_desc, 0), 2)
                if val != 0:
                    xl_tax[eid] = val

            # Find mismatches (Excel vs WITH filter)
            all_eids = set(xl_tax.keys()) | set(with_f.keys())
            mismatches = []
            for eid in all_eids:
                xv = xl_tax.get(eid, 0)
                dv_with = with_f.get(eid, 0)
                dv_without = without_f.get(eid, 0)
                d = round(xv - dv_with, 2)
                if abs(d) > 0.01:
                    mismatches.append((eid, xv, dv_with, dv_without, d))

            if not mismatches:
                continue

            mismatches.sort(key=lambda x: abs(x[4]), reverse=True)

            # Summary
            xl_total = sum(xl_tax.values())
            db_with_total = sum(with_f.values())
            db_without_total = sum(without_f.values())
            print(f"\n--- {tax_desc} (Tax_Type_Id={tax_id}) ---")
            print(f"  Excel total:             {xl_total:>12,.2f}")
            print(f"  DB (with filter):        {db_with_total:>12,.2f}")
            print(f"  DB (WITHOUT filter):     {db_without_total:>12,.2f}")
            print(f"  Delta (XL - DB_with):    "
                  f"{xl_total - db_with_total:>+12,.2f}")
            print(f"  Delta (XL - DB_without): "
                  f"{xl_total - db_without_total:>+12,.2f}")
            explained = db_without_total - db_with_total
            print(f"  Filter impact:           {explained:>+12,.2f}")

            # Show mismatched employees (top 10)
            print(f"  Mismatched employees: {len(mismatches)}")
            mismatch_eids = []
            for eid, xv, dv_w, dv_wo, d in mismatches[:10]:
                flag = ""
                if abs(xv - dv_wo) <= 0.01:
                    flag = " <-- EXPLAINED by filter"
                elif abs(dv_w - dv_wo) > 0.01:
                    flag = " <-- PARTIALLY explained"
                print(f"    EID={eid}: XL={xv:.2f} "
                      f"DB_with={dv_w:.2f} "
                      f"DB_without={dv_wo:.2f} "
                      f"delta={d:+.2f}{flag}")
                mismatch_eids.append(eid)

            if len(mismatches) > 10:
                print(f"    ... and {len(mismatches)-10} more")

            # Count how many are fully/partially explained
            fully_explained = sum(
                1 for _, xv, _, dv_wo, _ in mismatches
                if abs(xv - dv_wo) <= 0.01)
            partially = sum(
                1 for _, xv, dv_w, dv_wo, _ in mismatches
                if abs(xv - dv_wo) > 0.01
                and abs(dv_w - dv_wo) > 0.01)
            unexplained = len(mismatches) - fully_explained - partially
            print(f"  Fully explained by filter: {fully_explained}")
            print(f"  Partially explained:       {partially}")
            print(f"  Unexplained:               {unexplained}")

            # Show pay sheet details for top mismatches
            if mismatch_eids[:3]:
                details = query_mismatched_employee_details(
                    conn, db.schema, eor_id, tax_id,
                    mismatch_eids[:3])
                for eid in mismatch_eids[:3]:
                    if eid in details:
                        print(f"\n    Detail for EID={eid}:")
                        for d in details[eid]:
                            flag = "INCLUDED" if d["sent_acct"] \
                                else "EXCLUDED"
                            print(f"      PS={d['ps_id']} "
                                  f"Sent={d['sent_acct']} "
                                  f"Amt={d['amount']:.2f} "
                                  f"[{flag}]")

    conn.close()
    print("\nDone.")


if __name__ == "__main__":
    print("Reading Excel...")
    main()
