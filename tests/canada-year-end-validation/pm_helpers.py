"""Comparison helpers for PM accuracy test cases.

Bridge EOR Employee IDs to .dat obfuscated names and compare values.
"""
from config import DBConfig


def usd_to_cents(usd: float, rate: float) -> int:
    return int(round(usd * rate * 100))


def parse_dat_int(value: str) -> int:
    """Parse .dat fixed-width numeric field (handles negative values like '00000-6939')."""
    return int(value.lstrip('0') or '0')


def build_corp_map(db_conn, eor_id):
    """Map Eor_Loan_Out_Corp_Id -> UPPER(Corp_Name) for a given EOR.

    Uses Ps_Pay_Sheet.Eor_Loan_Out_Corp_Id to match the T4A SQL script
    (CPY-4471 line 133), which keys corps off pay sheets not employees.
    """
    schema = DBConfig.from_env().schema
    cur = db_conn.cursor()
    cur.execute(f"""
        SELECT DISTINCT ps.Eor_Loan_Out_Corp_Id, UPPER(loc.Corp_Name)
        FROM {schema}.Ps_Pay_Sheet ps
        JOIN {schema}.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
        JOIN {schema}.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
        WHERE ig.Eor_Id = {eor_id} AND emp.Employee_Type_Id = 2
            AND ps.Is_Deleted = 0
            AND ps.Eor_Loan_Out_Corp_Id IS NOT NULL""")
    result = {}
    for row in cur.fetchall():
        result[row[0]] = row[1].strip()
    cur.close()
    return result


def eid_to_corp_name(db_conn, employee_ids, corp_name_map):
    """Map employee IDs to DB corp names via Ps_Pay_Sheet corp ID.

    Uses Ps_Pay_Sheet.Eor_Loan_Out_Corp_Id to match the T4A SQL script
    (CPY-4471 line 133). Eo_Eor_Employee.Eor_Loan_Out_Corp_Id can differ
    from the pay-sheet value when an employee changed loan-out corps.
    """
    if not employee_ids:
        return {}
    schema = DBConfig.from_env().schema
    eid_csv = ",".join(str(e) for e in employee_ids)
    cur = db_conn.cursor()
    cur.execute(f"""
        SELECT DISTINCT ps.Eor_Employee_Id, ps.Eor_Loan_Out_Corp_Id
        FROM {schema}.Ps_Pay_Sheet ps
        WHERE ps.Eor_Employee_Id IN ({eid_csv})
          AND ps.Eor_Loan_Out_Corp_Id IS NOT NULL
          AND ps.Is_Deleted = 0""")
    result = {}
    for row in cur.fetchall():
        corp_name = corp_name_map.get(row[1])
        if corp_name:
            result[row[0]] = corp_name
    cur.close()
    return result


def t4_compare(cases, dat_records, name_map, rate, dat_field, use_tax):
    """Compare T4 PM cases against .dat using EID-based name lookup.

    Tolerance: ±1 cent per individual value.
    """
    dat_lookup = {}
    for rec in dat_records:
        key = (rec.get_text("recipient_last_name"),
               rec.get_text("recipient_first_name"),
               rec.get_text("province_of_employment"))
        dat_lookup[key] = parse_dat_int(rec.get_raw(dat_field))
    mismatches, skipped = [], []
    for c in cases:
        names = name_map.get(c.eor_employee_id)
        if names is None:
            skipped.append(f"{c.last_name} {c.province}: EID not in name map")
            continue
        key = (names[0], names[1], c.province)
        dat_val = dat_lookup.get(key)
        usd = c.tax_usd if use_tax else c.wages_usd
        if dat_val is None:
            mismatches.append(f"{c.last_name} {c.province}: not in .dat")
            continue
        expected = usd_to_cents(usd, rate)
        if abs(dat_val - expected) > 1:
            mismatches.append(
                f"{c.last_name} {c.province}: "
                f"dat={dat_val} expected={expected} diff={dat_val - expected}")
    return mismatches, skipped


def t4a_compare(cases, dat_records, eid_to_corp, rate, dat_field, use_tax):
    """Compare T4A PM cases against .dat using EID->corp name bridge."""
    dat_by_corp = {}
    for rec in dat_records:
        corp = rec.get_text("recipient_last_name")
        dat_by_corp.setdefault(corp, 0)
        dat_by_corp[corp] += parse_dat_int(rec.get_raw(dat_field))
    mismatches, skipped = [], []
    for c in cases:
        corp_name = eid_to_corp.get(c.eor_employee_id)
        if corp_name is None:
            skipped.append(f"{c.last_name}: EID not in corp map")
            continue
        dat_val = dat_by_corp.get(corp_name)
        usd = c.tax_usd if use_tax else c.wages_usd
        if dat_val is None:
            mismatches.append(f"{c.last_name} (corp={corp_name}): not in .dat")
            continue
        expected = usd_to_cents(usd, rate)
        if abs(dat_val - expected) > 1:
            mismatches.append(
                f"{c.last_name}: "
                f"dat={dat_val} expected={expected} diff={dat_val - expected}")
    return mismatches, skipped


def rl1_compare(cases, dat_records, name_map, rate, dat_field, use_tax):
    """Compare RL-1 PM cases against .dat using EID-based name lookup."""
    dat_lookup = {}
    for rec in dat_records:
        key = (rec.get_text("recipient_last_name"),
               rec.get_text("recipient_first_name"))
        dat_lookup[key] = parse_dat_int(rec.get_raw(dat_field))
    mismatches, skipped = [], []
    for c in cases:
        names = name_map.get(c.eor_employee_id)
        if names is None:
            skipped.append(f"{c.last_name}: EID not in name map")
            continue
        key = (names[0], names[1])
        dat_val = dat_lookup.get(key)
        usd = c.tax_usd if use_tax else c.wages_usd
        if dat_val is None:
            mismatches.append(f"{c.last_name}: not in .dat")
            continue
        expected = usd_to_cents(usd, rate)
        if abs(dat_val - expected) > 1:
            mismatches.append(
                f"{c.last_name}: "
                f"dat={dat_val} expected={expected} diff={dat_val - expected}")
    return mismatches, skipped
