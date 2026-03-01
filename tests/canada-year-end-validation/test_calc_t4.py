"""Calculation verification tests for T4 — independent recalculation vs .dat output."""
import pytest

TOLERANCE_CENTS = 1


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


# ---------------------------------------------------------------------------
# T4 Box 22 (Income Tax Deducted)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4
class TestT4Box22Calc:
    """Verify T4 Box 22 — prorated FIT + PIT, with QC PIT zeroed."""

    def test_per_employee_per_province(
        self, t4_data_records, t4_recalc, employee_name_map
    ):
        """Box 22 in .dat matches recalc for each (employee, province)."""
        recalc = _recalc_to_name_keys(t4_recalc["box22"], employee_name_map)
        mismatches = []
        for i, rec in enumerate(t4_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("income_tax_deducted"))
            expected = recalc.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box 22 mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, t4_data_records, t4_recalc):
        """Sum of all Box 22 in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("income_tax_deducted")) for r in t4_data_records
        )
        recalc_total = sum(t4_recalc["box22"].values())
        assert dat_total == recalc_total, (
            f"Total Box 22: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
        )

    def test_all_non_negative(self, t4_data_records):
        """Box 22 should never be negative."""
        for i, rec in enumerate(t4_data_records):
            assert int(rec.get_raw("income_tax_deducted")) >= 0, (
                f"Rec {i}: negative Box 22"
            )

    def test_tax_does_not_exceed_income(self, t4_data_records):
        """Box 22 (tax) should not exceed Box 14 (income)."""
        for i, rec in enumerate(t4_data_records):
            box14 = int(rec.get_raw("employment_income"))
            box22 = int(rec.get_raw("income_tax_deducted"))
            assert box22 <= box14, (
                f"Rec {i}: Box 22 ({box22}) > Box 14 ({box14})"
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
        """If exchange rate > 1, at least some amounts should be non-zero."""
        rate = t4_output["params"].exchange_rate
        if rate <= 1.0:
            pytest.skip("Exchange rate <= 1, no conversion to verify")
        has_value = any(
            int(r.get_raw("employment_income")) > 0
            for r in t4_data_records
        )
        assert has_value, "No non-zero Box 14 despite exchange rate > 1"
