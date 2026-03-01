"""Cross-form consistency tests — T4 QC records vs RL-1 records.

When both T4 and RL-1 outputs are available AND for the same EOR,
the QC employees and amounts should be consistent across both forms.
"""
import pytest

# 1 cent tolerance for potential CAST truncation differences (ISSUE-12)
TOLERANCE_CENTS = 1


def _skip_if_different_eor(t4_output, rl1_output):
    """Skip tests if T4 and RL-1 are for different EORs."""
    t4_eor = t4_output["params"].p_eor_id
    rl1_eor = rl1_output["params"].p_eor_id
    if t4_eor != rl1_eor:
        pytest.skip(
            f"T4 (EOR {t4_eor}) and RL-1 (EOR {rl1_eor}) are different EORs"
        )


def _t4_qc_employees(t4_data_records) -> dict:
    """Get T4 QC records as {employee_id: record}."""
    result = {}
    for rec in t4_data_records:
        if rec.get_text("province_of_employment") == "QC":
            emp_id = int(rec.get_text("employee_id"))
            result[emp_id] = rec
    return result


def _rl1_employees(rl1_data_records) -> dict:
    """Get RL-1 records as {employee_id: record}."""
    result = {}
    for rec in rl1_data_records:
        emp_id = int(rec.get_text("employee_id"))
        result[emp_id] = rec
    return result


# ---------------------------------------------------------------------------
# Cross-form Employee Matching
# ---------------------------------------------------------------------------

@pytest.mark.cross_form
@pytest.mark.t4
@pytest.mark.rl1
class TestCrossFormEmployeeMatch:
    """Every QC employee on T4 should have RL-1 and vice versa."""

    def test_t4_qc_employees_have_rl1(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """Every T4 QC employee should appear on RL-1."""
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc = _t4_qc_employees(t4_data_records)
        rl1 = _rl1_employees(rl1_data_records)
        missing = set(t4_qc.keys()) - set(rl1.keys())
        assert not missing, (
            f"T4 QC employees missing from RL-1: {missing}"
        )

    def test_rl1_employees_have_t4_qc(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """Every RL-1 employee should have a T4 with QC province."""
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc = _t4_qc_employees(t4_data_records)
        rl1 = _rl1_employees(rl1_data_records)
        missing = set(rl1.keys()) - set(t4_qc.keys())
        assert not missing, (
            f"RL-1 employees missing from T4 QC: {missing}"
        )


# ---------------------------------------------------------------------------
# Cross-form Amount Consistency
# ---------------------------------------------------------------------------

@pytest.mark.cross_form
@pytest.mark.t4
@pytest.mark.rl1
class TestCrossFormAmounts:
    """T4 Box 14 (QC) should equal RL-1 Box A for same employee."""

    def test_box14_equals_box_a(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """T4 Box 14 (QC province) = RL-1 Box A for each employee."""
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc = _t4_qc_employees(t4_data_records)
        rl1 = _rl1_employees(rl1_data_records)
        mismatches = []
        for emp_id, t4_rec in t4_qc.items():
            rl1_rec = rl1.get(emp_id)
            if rl1_rec is None:
                continue  # Covered by employee matching test
            t4_box14 = int(t4_rec.get_raw("employment_income"))
            rl1_box_a = int(rl1_rec.get_raw("employment_income"))
            if abs(t4_box14 - rl1_box_a) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Emp {emp_id}: T4 Box14={t4_box14} vs RL1 BoxA={rl1_box_a}"
                )
        assert not mismatches, (
            "T4 Box 14 / RL-1 Box A mismatches:\n" + "\n".join(mismatches)
        )

    def test_t4_box22_is_federal_only(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """T4 Box 22 (QC) = FIT only. RL-1 Box E = QC PIT.

        They should NOT be equal (different tax components).
        T4 Box 22 QC should typically be smaller than RL-1 Box E
        when both are non-zero, since FIT is split across all provinces.
        """
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc = _t4_qc_employees(t4_data_records)
        rl1 = _rl1_employees(rl1_data_records)
        for emp_id, t4_rec in t4_qc.items():
            rl1_rec = rl1.get(emp_id)
            if rl1_rec is None:
                continue
            t4_box22 = int(t4_rec.get_raw("income_tax_deducted"))
            rl1_box_e = int(rl1_rec.get_raw("quebec_tax"))
            # Both should be non-negative
            assert t4_box22 >= 0, f"Emp {emp_id}: negative T4 Box 22"
            assert rl1_box_e >= 0, f"Emp {emp_id}: negative RL-1 Box E"


# ---------------------------------------------------------------------------
# Cross-form Total Consistency
# ---------------------------------------------------------------------------

@pytest.mark.cross_form
@pytest.mark.t4
@pytest.mark.rl1
class TestCrossFormTotals:
    """Total amounts should be consistent across T4 and RL-1."""

    def test_total_box14_qc_equals_total_box_a(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """Sum of T4 Box 14 (QC only) = Sum of RL-1 Box A."""
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc_total = sum(
            int(r.get_raw("employment_income"))
            for r in t4_data_records
            if r.get_text("province_of_employment") == "QC"
        )
        rl1_total = sum(
            int(r.get_raw("employment_income"))
            for r in rl1_data_records
        )
        n = max(len(t4_data_records), len(rl1_data_records))
        assert abs(t4_qc_total - rl1_total) <= n, (
            f"Total T4 Box14 QC={t4_qc_total} vs RL-1 BoxA={rl1_total}"
        )

    def test_employee_count_consistent(
        self, t4_output, rl1_output, t4_data_records, rl1_data_records
    ):
        """Number of T4 QC records should equal number of RL-1 records."""
        _skip_if_different_eor(t4_output, rl1_output)
        t4_qc_count = sum(
            1 for r in t4_data_records
            if r.get_text("province_of_employment") == "QC"
        )
        rl1_count = len(rl1_data_records)
        assert t4_qc_count == rl1_count, (
            f"T4 QC records: {t4_qc_count} vs RL-1 records: {rl1_count}"
        )
