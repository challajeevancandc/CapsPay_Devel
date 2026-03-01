"""Calculation verification tests for T4A — independent recalculation vs .dat output."""
import pytest

# 1 cent tolerance for potential CAST truncation differences (ISSUE-12)
TOLERANCE_CENTS = 1


# ---------------------------------------------------------------------------
# T4A Box 048 (Fees for Services)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4a
class TestT4ABox048Calc:
    """Verify T4A Box 048 against independent recalculation.

    Recalc: SUM(Amount_Calculated_On * exchange_rate) per corporation.
    Comparison is at total level because recalc aggregates by corporation
    while .dat records are per-employee (ISSUE-1).
    """

    def test_total_matches_recalc(self, t4a_data_records, t4a_recalc):
        """Total Box 048 across all .dat records = total recalc."""
        dat_total = sum(
            int(r.get_raw("fees_for_services")) for r in t4a_data_records
        )
        recalc_total = sum(t4a_recalc["box048"].values())
        assert abs(dat_total - recalc_total) <= len(t4a_data_records), (
            f"Total Box 048: dat={dat_total} recalc={recalc_total}"
        )

    def test_all_non_negative(self, t4a_data_records):
        """Box 048 should never be negative."""
        for i, rec in enumerate(t4a_data_records):
            assert int(rec.get_raw("fees_for_services")) >= 0, (
                f"Rec {i}: negative Box 048"
            )

    def test_has_nonzero_values(self, t4a_data_records):
        """At least one record should have non-zero Box 048."""
        has_value = any(
            int(r.get_raw("fees_for_services")) > 0
            for r in t4a_data_records
        )
        assert has_value, "All T4A Box 048 values are zero"


# ---------------------------------------------------------------------------
# T4A Box 022 (Income Tax Deducted)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4a
class TestT4ABox022Calc:
    """Verify T4A Box 022 — Federal + all PIT except QC, per corporation.

    QC PIT (Tax_Type_Id 13330) is excluded from T4A Box 022.
    """

    def test_total_matches_recalc(self, t4a_data_records, t4a_recalc):
        """Total Box 022 across all .dat records = total recalc."""
        dat_total = sum(
            int(r.get_raw("income_tax_deducted")) for r in t4a_data_records
        )
        recalc_total = sum(t4a_recalc["box022"].values())
        assert abs(dat_total - recalc_total) <= len(t4a_data_records), (
            f"Total Box 022: dat={dat_total} recalc={recalc_total}"
        )

    def test_all_non_negative(self, t4a_data_records):
        """Box 022 should never be negative."""
        for i, rec in enumerate(t4a_data_records):
            assert int(rec.get_raw("income_tax_deducted")) >= 0, (
                f"Rec {i}: negative Box 022"
            )

    def test_tax_does_not_exceed_fees(self, t4a_data_records):
        """Box 022 (tax) should not exceed Box 048 (fees)."""
        for i, rec in enumerate(t4a_data_records):
            box048 = int(rec.get_raw("fees_for_services"))
            box022 = int(rec.get_raw("income_tax_deducted"))
            assert box022 <= box048, (
                f"Rec {i}: Box 022 ({box022}) > Box 048 ({box048})"
            )

    def test_has_nonzero_values(self, t4a_data_records):
        """At least one record should have non-zero Box 022."""
        has_value = any(
            int(r.get_raw("income_tax_deducted")) > 0
            for r in t4a_data_records
        )
        assert has_value, "All T4A Box 022 values are zero"


# ---------------------------------------------------------------------------
# Exchange Rate
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4a
class TestT4AExchangeRate:
    """Verify exchange rate is correctly applied."""

    def test_exchange_rate_applied(self, t4a_data_records, t4a_output):
        """If exchange rate > 1, at least some amounts should be non-zero."""
        rate = t4a_output["params"].exchange_rate
        if rate <= 1.0:
            pytest.skip("Exchange rate <= 1, no conversion to verify")
        has_value = any(
            int(r.get_raw("fees_for_services")) > 0
            for r in t4a_data_records
        )
        assert has_value, "No non-zero Box 048 despite exchange rate > 1"
