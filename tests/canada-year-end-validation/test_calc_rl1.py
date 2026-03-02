"""Calculation verification tests for RL-1 — independent recalculation vs .dat output."""
import pytest

TOLERANCE_CENTS = 0


def _dat_key(rec):
    """Extract (last_name, first_name) key from an RL-1 .dat record."""
    return (rec.get_text("recipient_last_name"), rec.get_text("recipient_first_name"))


def _recalc_to_name_keys(recalc_dict, name_map):
    """Convert recalc dict from (emp_id,) keys to (last, first) keys."""
    result = {}
    for (emp_id,), value in recalc_dict.items():
        names = name_map.get(emp_id)
        if names:
            result[(names[0], names[1])] = value
    return result


# ---------------------------------------------------------------------------
# RL-1 Box A (Employment Income — Quebec only)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1BoxACalc:
    """Verify RL-1 Box A against independent recalculation."""

    def test_per_employee(self, rl1_data_records, rl1_recalc, rl1_employee_name_map):
        """Box A in .dat matches recalc for each employee."""
        recalc = _recalc_to_name_keys(rl1_recalc["box_a"], rl1_employee_name_map)
        mismatches = []
        for i, rec in enumerate(rl1_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("employment_income"))
            expected = recalc.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box A mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, rl1_data_records, rl1_recalc):
        """Sum of all Box A in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("employment_income")) for r in rl1_data_records
        )
        recalc_total = sum(rl1_recalc["box_a"].values())
        assert dat_total == recalc_total, (
            f"Total Box A: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
        )

    def test_all_non_negative(self, rl1_data_records):
        """Box A should never be negative."""
        for i, rec in enumerate(rl1_data_records):
            assert int(rec.get_raw("employment_income")) >= 0, (
                f"Rec {i}: negative Box A"
            )

    def test_no_missing_dat_records(
        self, rl1_data_records, rl1_recalc, rl1_employee_name_map
    ):
        """Every recalc entry should have a matching .dat record."""
        recalc = _recalc_to_name_keys(rl1_recalc["box_a"], rl1_employee_name_map)
        dat_keys = {_dat_key(r) for r in rl1_data_records}
        missing = set(recalc.keys()) - dat_keys
        assert not missing, f"Recalc entries missing from .dat: {missing}"

    def test_no_extra_dat_records(
        self, rl1_data_records, rl1_recalc, rl1_employee_name_map
    ):
        """Every .dat record should have a matching recalc entry.

        Catches: employees in .dat who shouldn't be (e.g., projloc.State
        filtering inconsistency — Sam R1/R2).
        """
        recalc = _recalc_to_name_keys(rl1_recalc["box_a"], rl1_employee_name_map)
        mismatches = []
        for i, rec in enumerate(rl1_data_records):
            key = _dat_key(rec)
            if key not in recalc:
                dat_val = int(rec.get_raw("employment_income"))
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} not in recalc"
                )
        assert not mismatches, (
            "Extra .dat records with no recalc match:\n"
            + "\n".join(mismatches)
        )


# ---------------------------------------------------------------------------
# RL-1 Box E (Quebec Tax — QC PIT)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1BoxECalc:
    """Verify RL-1 Box E — QC PIT (Tax_Type_Id 13330)."""

    def test_per_employee(self, rl1_data_records, rl1_recalc, rl1_employee_name_map):
        """Box E in .dat matches recalc for each employee."""
        recalc = _recalc_to_name_keys(rl1_recalc["box_e"], rl1_employee_name_map)
        mismatches = []
        for i, rec in enumerate(rl1_data_records):
            key = _dat_key(rec)
            dat_val = int(rec.get_raw("quebec_tax"))
            expected = recalc.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"Rec {i}: {key} dat={dat_val} recalc={expected}"
                )
        assert not mismatches, "Box E mismatches:\n" + "\n".join(mismatches)

    def test_total_matches_recalc(self, rl1_data_records, rl1_recalc):
        """Sum of all Box E in .dat = sum of recalc."""
        dat_total = sum(
            int(r.get_raw("quebec_tax")) for r in rl1_data_records
        )
        recalc_total = sum(rl1_recalc["box_e"].values())
        assert dat_total == recalc_total, (
            f"Total Box E: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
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

    def test_no_missing_dat_records(
        self, rl1_data_records, rl1_recalc, rl1_employee_name_map
    ):
        """Every recalc Box E entry should have a matching .dat record.

        Catches: employees with QC PIT in DB but missing from .dat
        (same root cause as Box A — Sam E1 pattern for RL-1).
        """
        recalc = _recalc_to_name_keys(rl1_recalc["box_e"], rl1_employee_name_map)
        dat_keys = {_dat_key(r) for r in rl1_data_records}
        missing = set(recalc.keys()) - dat_keys
        assert not missing, (
            f"Box E recalc entries missing from .dat: {missing}"
        )


# ---------------------------------------------------------------------------
# Exchange Rate
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.rl1
class TestRL1ExchangeRate:
    """Verify exchange rate is correctly applied."""

    def test_exchange_rate_applied(self, rl1_data_records, rl1_output):
        """Exchange rate applied — at least some amounts should be non-zero."""
        rate = rl1_output["params"].exchange_rate
        assert rate > 0, f"Exchange rate must be positive, got {rate}"
        has_value = any(
            int(r.get_raw("employment_income")) > 0
            for r in rl1_data_records
        )
        assert has_value, f"No non-zero Box A with exchange rate {rate}"
