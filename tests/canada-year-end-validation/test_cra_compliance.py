"""CRA compliance tests — validate tax amounts against business rules.

These tests validate against CRA rules (the source of truth) rather than
the recalc (which mirrors the script's behavior). They catch bugs where
the script and recalc agree but both violate CRA requirements.
"""
import pytest

from config import DBConfig, MANUAL_DED_ONLY_EMPLOYEES, TAX_TYPE_IDS


def _pye_clause(schema, year):
    """Prior-year exclusion: timecards adjusting prior-year ones."""
    return f"""AND NOT EXISTS (
        SELECT 1 FROM {schema}.Tc_Timecard_Header adj
        JOIN {schema}.Ps_Pay_Sheet pso
            ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id AND pso.Is_Deleted = 0
        WHERE adj.Is_Deleted = 0
          AND adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
          AND pso.Pay_Year < {year})"""


def _query_9074_tax(conn, params):
    """Query Tax_Type_Id 9074 ('Canadian FWT', Country='US') for T4 employees.

    T4A script includes 9074, T4 script doesn't. If 9074 IS Canadian tax
    (and the T4A script says it is), these amounts are missing from T4 Box 22.
    """
    s = DBConfig.from_env().schema
    rate = params.exchange_rate
    pye = _pye_clause(s, params.p_year)

    sql = f"""
    SET NOCOUNT ON;
    SELECT emp.Eor_Employee_Id,
        CAST(ROUND(SUM(tax.Amount * {rate}) * 100, 0) AS INT) AS cents_9074
    FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    JOIN {s}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {s}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {s}.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    WHERE ps.Pay_Year = {params.p_year} AND ig.Eor_Id = {params.p_eor_id}
        AND ig.Is_Sent_To_Accounting = 1 AND tax.Is_Deleted = 0
        AND tax.Tax_Type_Id = 9074 AND tax.Is_Employee_Tax = 1
        AND emp.Employee_Type_Id != 2 AND empm.Last_Name != 'Test'
        {pye}
    GROUP BY emp.Eor_Employee_Id"""

    cursor = conn.cursor()
    cursor.execute(sql)
    result = {}
    for row in cursor.fetchall():
        result[int(row[0])] = int(row[1])
    cursor.close()
    return result


def _query_expected_box22(conn, params):
    """CRA-expected total Box 22 per manual-deduction employee.

    Sums both auto tax (Ps_Eor_Tax) and manual tax (Tc_Timecard_Deduction)
    at face value, excluding QC PIT. CRA RC4120 requires ALL income tax
    deducted to appear in Box 22.

    Rounds per (employee, province) before summing — matching the .dat
    structure where each province record is independently rounded to cents.
    """
    s = DBConfig.from_env().schema
    rate = params.exchange_rate
    QC = TAX_TYPE_IDS["QC_PIT"]
    emp_list = ",".join(str(e) for e in sorted(MANUAL_DED_ONLY_EMPLOYEES))
    pye = _pye_clause(s, params.p_year)

    sql = f"""
    SET NOCOUNT ON;
    SELECT Eor_Employee_Id,
        SUM(province_cents) AS expected_cents
    FROM (
        SELECT Eor_Employee_Id, State,
            CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS province_cents
        FROM (
            SELECT ps.Eor_Employee_Id, pt.State,
                SUM(CASE WHEN pt.Tax_Type_Id = {QC} THEN 0.0
                         ELSE tax.Amount * {rate} END) AS amount
            FROM {s}.Ps_Eor_Tax tax
            JOIN {s}.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                AND tch.Is_Deleted = 0
            JOIN {s}.Ps_Pay_Sheet ps
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
            JOIN {s}.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
            JOIN {s}.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
            JOIN {s}.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
            WHERE ps.Pay_Year = {params.p_year} AND ig.Eor_Id = {params.p_eor_id}
                AND ig.Is_Sent_To_Accounting = 1 AND tax.Is_Deleted = 0
                AND pt.Country = 'CA' AND tax.Is_Employee_Tax = 1
                AND emp.Employee_Type_Id != 2
                AND emp.Eor_Employee_Id IN ({emp_list})
                {pye}
            GROUP BY ps.Eor_Employee_Id, pt.State
            UNION ALL
            SELECT ps.Eor_Employee_Id,
                pt.State,
                SUM(tcd.Amount * {rate}) AS amount
            FROM {s}.Tc_Timecard_Deduction tcd
            JOIN {s}.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                AND tch.Is_Deleted = 0
            JOIN {s}.Ps_Pay_Sheet ps
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
            JOIN {s}.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
            JOIN {s}.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
            JOIN {s}.Pr_Deduction_Type dedtype
                ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id
                AND dedtype.Is_Deleted = 0
            LEFT JOIN {s}.Pr_Tax_Type pt ON pt.Country = 'CA'
                AND pt.State = CASE WHEN dedtype.Deduction_Type = 'canada'
                    THEN '' ELSE REPLACE(dedtype.Deduction_Type, 'can-', '') END
            WHERE ps.Pay_Year = {params.p_year} AND ig.Eor_Id = {params.p_eor_id}
                AND ig.Is_Sent_To_Accounting = 1 AND tcd.Is_Deleted = 0
                AND dedtype.Deduction_Class_Id = 13 AND pt.Country = 'CA'
                AND pt.Tax_Type_Id != {QC}
                AND emp.Employee_Type_Id != 2
                AND emp.Eor_Employee_Id IN ({emp_list})
                {pye}
            GROUP BY ps.Eor_Employee_Id, pt.State
        ) combined
        GROUP BY Eor_Employee_Id, State
    ) by_province
    GROUP BY Eor_Employee_Id"""

    cursor = conn.cursor()
    cursor.execute(sql)
    result = {}
    for row in cursor.fetchall():
        result[int(row[0])] = int(row[1])
    cursor.close()
    return result


# ---------------------------------------------------------------------------
# T4 CRA Compliance — Box 22
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4
class TestT4CRACompliance:
    """CRA RC4120: all income tax deducted must appear in Box 22.

    The recalc tests validate script-vs-recalc consistency but both
    exclude manual FIT (province filter / proration loss). This test
    validates against the DB source of truth: what was actually deducted.
    """

    def test_9074_canadian_fwt_in_box22(
        self, t4_data_records, db_conn, t4_output, employee_name_map,
    ):
        """Tax_Type_Id 9074 ('Canadian FWT') must be in T4 Box 22.

        9074 has Country='US' in Pr_Tax_Type but represents Canadian FWT.
        T4A script explicitly includes it; T4 script excludes it via
        pt.Country='CA' filter. If 9074 tax was deducted, CRA requires
        it in Box 22.
        """
        tax_9074 = _query_9074_tax(db_conn, t4_output["params"])
        if not tax_9074:
            return  # No 9074 tax in data — nothing to test

        total_missing = sum(tax_9074.values())
        emp_count = len(tax_9074)

        details = []
        for emp_id in sorted(tax_9074.keys())[:10]:
            name = employee_name_map.get(emp_id, ("?", "?"))
            details.append(
                f"  Emp {emp_id} ({name[0]}): {tax_9074[emp_id]}c"
            )
        if emp_count > 10:
            details.append(f"  ... and {emp_count - 10} more employees")

        assert total_missing == 0, (
            "CRA RC4120 violation: Tax_Type_Id 9074 ('Canadian FWT') "
            "excluded from T4 Box 22.\n"
            "T4A script includes 9074, T4 script does not "
            "(filter: pt.Country='CA' excludes 9074 with Country='US').\n"
            f"Affected: {emp_count} employees, "
            f"total {total_missing}c missing.\n"
            + "\n".join(details)
        )

    def test_manual_ded_employee_total_box22(
        self, t4_data_records, db_conn, t4_output, employee_name_map,
    ):
        """Total Box 22 per employee = total tax deducted from DB.

        Known T4 script bug: FIT proration zeros manual FIT on
        pay sheets with no Canadian gross (IIF(Gross=0, 0, ...)).
        """
        expected = _query_expected_box22(db_conn, t4_output["params"])

        # Reverse map: (last, first) -> emp_id
        name_to_id = {v: k for k, v in employee_name_map.items()}

        # Sum .dat Box 22 per employee (across all provinces)
        actual = {}
        for rec in t4_data_records:
            name = (
                rec.get_text("recipient_last_name"),
                rec.get_text("recipient_first_name"),
            )
            emp_id = name_to_id.get(name)
            if emp_id in MANUAL_DED_ONLY_EMPLOYEES:
                actual.setdefault(emp_id, 0)
                actual[emp_id] += int(rec.get_raw("income_tax_deducted"))

        mismatches = []
        for emp_id in sorted(MANUAL_DED_ONLY_EMPLOYEES):
            exp = expected.get(emp_id, 0)
            act = actual.get(emp_id, 0)
            if abs(exp - act) > 1:
                name = employee_name_map.get(emp_id, ("?", "?"))
                mismatches.append(
                    f"Emp {emp_id} ({name[0]}): "
                    f"expected={exp}c actual={act}c diff={exp - act}c"
                )

        assert not mismatches, (
            "CRA RC4120 violation: manual-deduction employees have "
            "unreported tax in Box 22.\n"
            "Root cause: FIT proration zeros manual FIT on zero-gross "
            "pay sheets (IIF(Gross=0, 0, ...)).\n"
            + "\n".join(mismatches)
        )
