"""Calculation verification tests for RL-1 — independent recalculation vs .dat output."""
import pytest

# 1 cent tolerance for potential CAST truncation differences (ISSUE-12)
TOLERANCE_CENTS = 1


def _dat_key(rec):
    """Extract (employee_id,) key from an RL-1 .dat record."""
    return (int(rec.get_text("employee_id")),)


# ---------------------------------------------------------------------------
# RL-1 Box A (Employment Income — Quebec only)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1BoxACalc:
    """Verify RL-1 Box A against independent recalculation.

    Recalc: SUM(Amount_Calculated_On * exchange_rate) for QC province only,
    individuals only (Employee_Type_Id != 2), excluding FIT.
    """

    def test_per_employee(self, rl1_data_records, rl1_recalc):
        """Box A in .dat matches recalc for each employee."""
        mismatches = []
        for i, rec in enumerate(rl1_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("employment_income"))
            expected = rl1_recalc["box_a"].get(key)
            if expected is None:
                mismatches.append(f"Rec {i}: emp {key[0]} not in recalc")
            elif abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: emp {key[0]} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box A mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, rl1_data_records, rl1_recalc):
        """Sum of all Box A in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("employment_income")) for r in rl1_data_records
        )
        recalc_total = sum(rl1_recalc["box_a"].values())
        assert abs(dat_total - recalc_total) <= len(rl1_data_records), (
            f"Total Box A: dat={dat_total} recalc={recalc_total}"
        )

    def test_all_non_negative(self, rl1_data_records):
        """Box A should never be negative."""
        for i, rec in enumerate(rl1_data_records):
            assert int(rec.get_raw("employment_income")) >= 0, (
                f"Rec {i}: negative Box A"
            )

    def test_no_missing_dat_records(self, rl1_data_records, rl1_recalc):
        """Every recalc entry should have a matching .dat record."""
        dat_keys = {_dat_key(r) for r in rl1_data_records}
        missing = set(rl1_recalc["box_a"].keys()) - dat_keys
        assert not missing, f"Recalc entries missing from .dat: {missing}"


# ---------------------------------------------------------------------------
# RL-1 Box E (Quebec Tax — QC PIT)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1BoxECalc:
    """Verify RL-1 Box E — QC PIT (Tax_Type_Id 13330).

    Unlike T4/T4A, QC PIT is PRESERVED on RL-1, not zeroed.
    """

    def test_per_employee(self, rl1_data_records, rl1_recalc):
        """Box E in .dat matches recalc for each employee."""
        mismatches = []
        for i, rec in enumerate(rl1_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("quebec_tax"))
            expected = rl1_recalc["box_e"].get(key)
            if expected is None:
                mismatches.append(f"Rec {i}: emp {key[0]} not in recalc")
            elif abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: emp {key[0]} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box E mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, rl1_data_records, rl1_recalc):
        """Sum of all Box E in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("quebec_tax")) for r in rl1_data_records
        )
        recalc_total = sum(rl1_recalc["box_e"].values())
        assert abs(dat_total - recalc_total) <= len(rl1_data_records), (
            f"Total Box E: dat={dat_total} recalc={recalc_total}"
        )

    def test_all_non_negative(self, rl1_data_records):
        """Box E should never be negative."""
        for i, rec in enumerate(rl1_data_records):
            assert int(rec.get_raw("quebec_tax")) >= 0, (
                f"Rec {i}: negative Box E"
            )

    def test_tax_does_not_exceed_income(self, rl1_data_records):
        """Box E (QC tax) should not exceed Box A (income)."""
        for i, rec in enumerate(rl1_data_records):
            box_a = int(rec.get_raw("employment_income"))
            box_e = int(rec.get_raw("quebec_tax"))
            if box_a > 0:
                assert box_e <= box_a, (
                    f"Rec {i}: Box E ({box_e}) > Box A ({box_a})"
                )


# ---------------------------------------------------------------------------
# Exchange Rate
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1ExchangeRate:
    """Verify exchange rate is correctly applied."""

    def test_exchange_rate_applied(self, rl1_data_records, rl1_output):
        """If exchange rate > 1, at least some amounts should be non-zero."""
        rate = rl1_output["params"].exchange_rate
        if rate <= 1.0:
            pytest.skip("Exchange rate <= 1, no conversion to verify")
        has_value = any(
            int(r.get_raw("employment_income")) > 0
            for r in rl1_data_records
        )
        assert has_value, "No non-zero Box A despite exchange rate > 1"
