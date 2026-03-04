"""Compare Excel report Raw Data against DB to verify accuracy.

Reads the 'Canadian Wages and Taxes report 2025.xlsx' Raw Data sheet,
aggregates by (EOR, Eor_Employee_Id), then queries the DB for the same
aggregations and shows deltas.

Usage: python diag/diag_report_vs_db.py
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

# Tax type description → DB Tax_Type_Id mapping
TAX_DESC_MAP = {
    "CANADA FEDERAL TAX": 13319,
    "CANADA- ALBERTA PROVINCIAL TAX": 13320,
    "CANADA- BRITISH COLUMBIA PROVINCIAL TAX": 13321,
    "CANADA- MANITOBA PROVINCIAL TAX": 13322,
    "CANADA- NEW BRUNSWICK PROVINCIAL TAX": 13323,
    "CANADA- NEWFOUNDLAND AND LABRADOR PROVINCIAL TAX": 13324,
    "CANADA- NORTHWEST TERRITORIES PROVINCIAL TAX": 13325,
    "CANADA- NOVA SCOTIA PROVINCIAL TAX": 13326,
    "CANADA- NUNAVUT PROVINCIAL TAX": 13327,
    "CANADA- ONTARIO PROVINCIAL TAX": 13328,
    "CANADA- PRINCE EDWARD ISLAND PROVINCIAL TAX": 13329,
    "CANADA- QUEBEC PROVINCIAL TAX": 13330,
    "CANADA- SASKATCHEWAN PROVINCIAL TAX": 13331,
    "CANADA- YUKON PROVINCIAL TAX": 13332,
    "Canadian FWT": 9074,
}


def read_excel():
    """Read Raw Data and aggregate by (EOR, EID, tax_type)."""
    wb = openpyxl.load_workbook(str(EXCEL), data_only=True)
    ws = wb["Raw Data"]
    # per_emp: (eor, eid) -> {tax_desc: total_amount}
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


def query_db_gross(conn, schema, eor_id):
    """Get total taxable gross per employee from DB (same as recalc)."""
    sql = f"""
    SELECT emp.Eor_Employee_Id, SUM(src.amount) AS gross
    FROM (
        SELECT tch.Pay_Sheet_Id, tcg.G_Gross AS amount,
               tcg.Project_Location_Id
        FROM {schema}.Tc_Timecard_Gross tcg
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        WHERE tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
        UNION ALL
        SELECT tch.Pay_Sheet_Id, tcg.Expense_Amount,
               tcg.Project_Location_Id
        FROM {schema}.Tc_Expense tcg
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        WHERE tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
        UNION ALL
        SELECT tch.Pay_Sheet_Id, tcg.Other_Pay_Total_Gross,
               tch.Project_Location_Id
        FROM {schema}.Tc_Other_Pay tcg
        JOIN {schema}.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        WHERE tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
    ) src
    JOIN {schema}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = src.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {schema}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
    JOIN {schema}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        AND emp.Is_Deleted = 0
    JOIN {schema}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = src.Project_Location_Id
        AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {YEAR} AND ig.Eor_Id = {eor_id}
        AND ig.Is_Sent_To_Accounting = 1 AND projloc.Country = 'CA'
    GROUP BY emp.Eor_Employee_Id"""
    cur = conn.cursor()
    cur.execute(sql)
    result = {}
    for row in cur.fetchall():
        result[row[0]] = round(float(row[1]), 2)
    cur.close()
    return result


def query_db_taxes(conn, schema, eor_id):
    """Get total tax per employee per Tax_Type_Id from DB."""
    sql = f"""
    SELECT emp.Eor_Employee_Id, tax.Tax_Type_Id,
           SUM(tax.Amount) AS total_tax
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
    JOIN {schema}.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    WHERE ps.Pay_Year = {YEAR} AND ig.Eor_Id = {eor_id}
        AND ig.Is_Sent_To_Accounting = 1 AND tax.Is_Deleted = 0
        AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)
    GROUP BY emp.Eor_Employee_Id, tax.Tax_Type_Id"""
    cur = conn.cursor()
    cur.execute(sql)
    # result: eid -> {tax_type_id: amount}
    result = defaultdict(lambda: defaultdict(float))
    for row in cur.fetchall():
        result[row[0]][row[1]] = round(float(row[2]), 2)
    cur.close()
    return result


def compare(excel_data):
    """Compare Excel against DB."""
    db = DBConfig.from_env()
    conn = pyodbc.connect(db.connection_string)

    for eor_name, eor_id in sorted(EOR_MAP.items()):
        print(f"\n{'='*70}")
        print(f"  {eor_name} (Eor_Id={eor_id})")
        print(f"{'='*70}")

        # --- GROSS comparison ---
        db_gross = query_db_gross(conn, db.schema, eor_id)
        xl_eids = {eid for (e, eid) in excel_data if e == eor_name}
        db_eids = set(db_gross.keys())

        xl_gross = {}
        for (e, eid), taxes in excel_data.items():
            if e != eor_name:
                continue
            xl_gross[eid] = round(taxes.get("Canadian Gross", 0), 2)

        xl_total = sum(xl_gross.values())
        db_total = sum(db_gross.values())
        print(f"\n--- GROSS (Canadian Gross, USD) ---")
        print(f"  Excel employees: {len(xl_eids)}")
        print(f"  DB employees:    {len(db_eids)}")
        print(f"  Excel total:     {xl_total:>15,.2f}")
        print(f"  DB total:        {db_total:>15,.2f}")
        print(f"  DELTA:           {xl_total - db_total:>15,.2f}")

        # Only in Excel
        only_xl = xl_eids - db_eids
        if only_xl:
            print(f"  Employees ONLY in Excel ({len(only_xl)}):")
            for eid in sorted(only_xl)[:5]:
                print(f"    EID={eid}, gross={xl_gross.get(eid, 0):.2f}")
            if len(only_xl) > 5:
                print(f"    ... and {len(only_xl)-5} more")

        # Only in DB
        only_db = db_eids - xl_eids
        if only_db:
            print(f"  Employees ONLY in DB ({len(only_db)}):")
            for eid in sorted(only_db)[:5]:
                print(f"    EID={eid}, gross={db_gross.get(eid, 0):.2f}")
            if len(only_db) > 5:
                print(f"    ... and {len(only_db)-5} more")

        # Per-employee gross deltas (top 10)
        gross_deltas = []
        for eid in xl_eids & db_eids:
            xl_val = xl_gross.get(eid, 0)
            db_val = db_gross.get(eid, 0)
            d = round(xl_val - db_val, 2)
            if abs(d) > 0.01:
                gross_deltas.append((eid, xl_val, db_val, d))
        gross_deltas.sort(key=lambda x: abs(x[3]), reverse=True)
        if gross_deltas:
            print(f"  Per-employee gross DELTAS ({len(gross_deltas)} mismatches):")
            for eid, xv, dv, d in gross_deltas[:10]:
                print(f"    EID={eid}: Excel={xv:.2f} DB={dv:.2f} "
                      f"delta={d:+.2f}")
            if len(gross_deltas) > 10:
                print(f"    ... and {len(gross_deltas)-10} more")
        else:
            print(f"  All common employees: gross matches exactly!")

        # --- TAX comparison ---
        db_taxes = query_db_taxes(conn, db.schema, eor_id)
        print(f"\n--- TAXES (USD) ---")

        for tax_desc, tax_id in sorted(TAX_DESC_MAP.items()):
            xl_sum = 0.0
            db_sum = 0.0
            mismatches = 0
            for eid in xl_eids | db_eids:
                xl_val = 0.0
                if (eor_name, eid) in excel_data:
                    xl_val = round(
                        excel_data[(eor_name, eid)].get(tax_desc, 0), 2)
                db_val = round(db_taxes.get(eid, {}).get(tax_id, 0), 2)
                xl_sum += xl_val
                db_sum += db_val
                if abs(xl_val - db_val) > 0.01:
                    mismatches += 1
            delta = round(xl_sum - db_sum, 2)
            if abs(delta) > 0.01 or mismatches > 0:
                print(f"  {tax_desc}")
                print(f"    Excel: {xl_sum:>12,.2f}  "
                      f"DB: {db_sum:>12,.2f}  "
                      f"Delta: {delta:>+10,.2f}  "
                      f"Mismatches: {mismatches}")
            elif xl_sum != 0 or db_sum != 0:
                print(f"  {tax_desc}: MATCH "
                      f"({xl_sum:,.2f})")

    conn.close()
    print("\nDone.")


if __name__ == "__main__":
    print("Reading Excel...")
    xl = read_excel()
    print(f"Loaded {len(xl)} employee records from Excel.")
    compare(xl)
