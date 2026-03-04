"""Calculation verification tests for T4 — independent recalculation vs .dat output."""
import pytest

from config import DBConfig, TAX_TYPE_IDS

TOLERANCE_CENTS = 0


def _dat_key(rec):
    """Extract (last_name, first_name, province) key from a T4 .dat record."""
    return (
        rec.get_text("recipient_last_name"),
        rec.get_text("recipient_first_name"),
        rec.get_text("province_of_employment"),
    )


def _recalc_to_name_keys(recalc_dict, name_map):
    """Convert recalc dict from (emp_id, province) keys to (last, first, province)."""
    result = {}
    for (emp_id, province), value in recalc_dict.items():
        names = name_map.get(emp_id)
        if names:
            result[(names[0], names[1], province)] = value
    return result


def _box22_diagnostic(conn, params) -> str:
    """Run targeted diagnostic queries to isolate Box 22 diff root cause.

    Checks three evidence-based leads:
    Q1: PIT filter mismatch (Tax_Type string vs Tax_Type_Id)
    Q2: PYE scope diff (script: pay-sheet level, recalc: per-timecard)
    Q3: 'Test' employee filter (script has it, recalc doesn't)
    """
    p = params
    s = DBConfig.from_env().schema
    FIT = TAX_TYPE_IDS["FIT"]
    QC = TAX_TYPE_IDS["QC_PIT"]
    base = f"""FROM {s}.Ps_Eor_Tax tax
    JOIN {s}.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
    JOIN {s}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    JOIN {s}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    JOIN {s}.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
    JOIN {s}.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND ps.Is_Deleted = 0
      AND tch.Is_Deleted = 0 AND ig.Is_Deleted = 0
      AND tax.Is_Deleted = 0 AND pt.Is_Deleted = 0
      AND pt.Country = 'CA' AND emp.Employee_Type_Id != 2"""
    pye_exists = f"""EXISTS (
        SELECT 1 FROM {s}.Tc_Timecard_Header adj
        JOIN {s}.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id
            AND pso.Is_Deleted = 0
        WHERE adj.Is_Deleted = 0
          AND adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
          AND pso.Pay_Year < {p.p_year})"""
    cur = conn.cursor()
    lines = ["\n--- Box 22 Diagnostic ---"]
    # Q1: PIT filter comparison
    cur.execute(f"""SELECT
        SUM(CASE WHEN pt.Tax_Type='80-000-0000-FIT-000' OR pt.Tax_Type_Id={QC}
                 THEN 0 ELSE tax.Amount*{p.exchange_rate} END),
        SUM(CASE WHEN pt.Tax_Type_Id IN ({FIT},{QC})
                 THEN 0 ELSE tax.Amount*{p.exchange_rate} END)
        {base}""")
    r = cur.fetchone()
    pit_str = round((r[0] or 0) * 100)
    pit_id = round((r[1] or 0) * 100)
    lines.append(f"Q1 PIT filter: by_Tax_Type={pit_str}c  by_Id={pit_id}c  "
                 f"diff={pit_str - pit_id}c")
    # Q2: Tax on PYE-excluded timecards (recalc excludes, script includes)
    cur.execute(f"""SELECT COUNT(*),
        ISNULL(SUM(CASE WHEN pt.Tax_Type_Id={QC} THEN 0
                        ELSE tax.Amount*{p.exchange_rate} END),0),
        ISNULL(SUM(CASE WHEN pt.Tax_Type_Id={FIT}
                        THEN tax.Amount*{p.exchange_rate} ELSE 0 END),0)
        {base} AND {pye_exists}""")
    r = cur.fetchone()
    pye_n, pye_pit, pye_fit = r[0], round((r[1] or 0) * 100), round((r[2] or 0) * 100)
    lines.append(f"Q2 PYE-excluded timecards: {pye_n} recs, "
                 f"PIT={pye_pit}c, FIT={pye_fit}c")
    # Q3: 'Test' employee tax
    cur.execute(f"""SELECT COUNT(*),
        ISNULL(SUM(tax.Amount*{p.exchange_rate}),0)
        {base}
        AND emp.Eor_Employee_Master_Id IN (
            SELECT Eor_Employee_Master_Id FROM {s}.Eo_Eor_Employee_Master
            WHERE Last_Name='Test')""")
    r = cur.fetchone()
    test_n, test_c = r[0], round((r[1] or 0) * 100)
    lines.append(f"Q3 'Test' employees: {test_n} recs, {test_c}c")
    cur.close()
    return "\n".join(lines)


# ---------------------------------------------------------------------------
# T4 Box 14 (Employment Income)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4
class TestT4Box14Calc:
    """Verify T4 Box 14 against independent recalculation."""

    def test_per_employee_per_province(
        self, t4_data_records, t4_recalc, employee_name_map
    ):
        """Box 14 in .dat matches recalc for each (employee, province)."""
        recalc = _recalc_to_name_keys(t4_recalc["box14"], employee_name_map)
        mismatches = []
        for i, rec in enumerate(t4_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("employment_income"))
            expected = recalc.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box 14 mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, t4_data_records, t4_recalc):
        """Sum of all Box 14 in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("employment_income")) for r in t4_data_records
        )
        recalc_total = sum(t4_recalc["box14"].values())
        assert dat_total == recalc_total, (
            f"Total Box 14: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
        )

    def test_all_non_negative(self, t4_data_records):
        """Box 14 should never be negative."""
        for i, rec in enumerate(t4_data_records):
            assert int(rec.get_raw("employment_income")) >= 0, (
                f"Rec {i}: negative Box 14"
            )

    def test_no_missing_dat_records(
        self, t4_data_records, t4_recalc, employee_name_map
    ):
        """Every recalc entry should have a matching .dat record."""
        recalc = _recalc_to_name_keys(t4_recalc["box14"], employee_name_map)
        dat_keys = {_dat_key(r) for r in t4_data_records}
        missing = set(recalc.keys()) - dat_keys
        assert not missing, f"Recalc entries missing from .dat: {missing}"

    def test_no_extra_dat_records(
        self, t4_data_records, t4_recalc, employee_name_map,
        manual_ded_only_names,
    ):
        """Every .dat record should have a matching recalc entry.

        Catches: employees in .dat who shouldn't be (empty province,
        multi-match on Pr_Tax_Type inflation — Sam E5, F5).
        Skips manual-deduction-only employees (known data error: deductions
        entered without income, so Box 14=0 with no recalc match).
        """
        recalc = _recalc_to_name_keys(t4_recalc["box14"], employee_name_map)
        mismatches = []
        for i, rec in enumerate(t4_data_records):
            key = _dat_key(rec)
            if key not in recalc:
                if (key[0], key[1]) in manual_ded_only_names:
                    continue
                dat_val = int(rec.get_raw("employment_income"))
                mismatches.append(f"Rec {i}: {key} dat={dat_val} not in recalc")
        assert not mismatches, (
            "Extra .dat records with no recalc match:\n" + "\n".join(mismatches)
        )


# ---------------------------------------------------------------------------
# T4 Box 22 (Income Tax Deducted)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4
class TestT4Box22Calc:
    """Verify T4 Box 22 — prorated FIT + PIT, with QC PIT zeroed."""

    def test_per_employee_per_province(
        self, t4_data_records, t4_recalc, employee_name_map,
        manual_ded_only_names,
    ):
        """Box 22 in .dat matches recalc for each (employee, province).

        Skips manual-deduction-only employees (script processes their
        deductions through FIT proration; recalc uses face value).
        """
        recalc = _recalc_to_name_keys(t4_recalc["box22"], employee_name_map)
        mismatches = []
        for i, rec in enumerate(t4_data_records):
            key = _dat_key(rec)
            if (key[0], key[1]) in manual_ded_only_names:
                continue
            dat_val = int(rec.get_raw("income_tax_deducted"))
            expected = recalc.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box 22 mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(
        self, t4_data_records, t4_recalc, db_conn, t4_output,
        employee_name_map, manual_ded_only_names,
    ):
        """Sum of all Box 22 in .dat = sum of recalc.

        Excludes manual-deduction-only employees from both sides.
        """
        dat_total = 0
        for rec in t4_data_records:
            name = (
                rec.get_text("recipient_last_name"),
                rec.get_text("recipient_first_name"),
            )
            if name in manual_ded_only_names:
                continue
            dat_total += int(rec.get_raw("income_tax_deducted"))

        recalc_named = _recalc_to_name_keys(t4_recalc["box22"], employee_name_map)
        recalc_total = sum(
            v for k, v in recalc_named.items()
            if (k[0], k[1]) not in manual_ded_only_names
        )
        if dat_total != recalc_total:
            diag = _box22_diagnostic(db_conn, t4_output["params"])
        else:
            diag = ""
        assert dat_total == recalc_total, (
            f"Total Box 22: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}{diag}"
        )

    def test_all_non_negative(self, t4_data_records):
        """Box 22 should never be negative."""
        for i, rec in enumerate(t4_data_records):
            assert int(rec.get_raw("income_tax_deducted")) >= 0, (
                f"Rec {i}: negative Box 22"
            )

    def test_tax_does_not_exceed_income(
        self, t4_data_records, manual_ded_only_names,
    ):
        """Box 22 (tax) should not exceed Box 14 (income).

        Skips manual-deduction-only employees (known data error: deductions
        entered without income, so Box 22 > Box 14 is expected).
        """
        for i, rec in enumerate(t4_data_records):
            name = (
                rec.get_text("recipient_last_name"),
                rec.get_text("recipient_first_name"),
            )
            if name in manual_ded_only_names:
                continue
            box14 = int(rec.get_raw("employment_income"))
            box22 = int(rec.get_raw("income_tax_deducted"))
            assert box22 <= box14, (
                f"Rec {i}: Box 22 ({box22}) > Box 14 ({box14})"
            )

    def test_no_missing_dat_records(
        self, t4_data_records, t4_recalc, employee_name_map,
        manual_ded_only_names,
    ):
        """Every recalc Box 22 entry should have a matching .dat record.

        Catches: employees missing from .dat due to incomplete eligibility
        (Sam E1 — no Tc_Other_Pay branch in #timecards_T4).
        Skips manual-deduction-only employees (known data error: script may
        not produce a record if deduction province has no gross).
        """
        recalc = _recalc_to_name_keys(t4_recalc["box22"], employee_name_map)
        dat_keys = {_dat_key(r) for r in t4_data_records}
        missing = set(recalc.keys()) - dat_keys
        missing = {k for k in missing if (k[0], k[1]) not in manual_ded_only_names}
        assert not missing, (
            f"Box 22 recalc entries missing from .dat: {missing}"
        )


# ---------------------------------------------------------------------------
# FIT Proration Verification
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4
class TestT4FITProration:
    """Verify FIT is correctly prorated across provinces."""

    def test_employee_total_box22_non_negative(self, t4_data_records):
        """Sum of Box 22 across provinces per employee should be non-negative."""
        by_emp = {}
        for rec in t4_data_records:
            name = rec.get_text("recipient_last_name")
            box22 = int(rec.get_raw("income_tax_deducted"))
            by_emp.setdefault(name, 0)
            by_emp[name] += box22
        for name, total in by_emp.items():
            assert total >= 0, f"Employee {name}: negative total Box 22"

    def test_exchange_rate_applied(self, t4_data_records, t4_output):
        """Exchange rate applied — at least some amounts should be non-zero."""
        rate = t4_output["params"].exchange_rate
        assert rate > 0, f"Exchange rate must be positive, got {rate}"
        has_value = any(
            int(r.get_raw("employment_income")) > 0
            for r in t4_data_records
        )
        assert has_value, f"No non-zero Box 14 with exchange rate {rate}"
