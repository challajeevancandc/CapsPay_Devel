"""Calculation verification tests for T4A — independent recalculation vs .dat output."""
import pytest

TOLERANCE_CENTS = 0


def _dat_by_corp(records, field_name):
    """Aggregate .dat records by recipient corp name (trimmed)."""
    by_corp = {}
    for rec in records:
        corp = rec.get_text("recipient_last_name")
        by_corp.setdefault(corp, 0)
        by_corp[corp] += int(rec.get_raw(field_name))
    return by_corp


def _recalc_to_corp_names(recalc_dict, corp_name_map):
    """Convert recalc dict from (corp_id,) keys to corp_name keys."""
    result = {}
    for (corp_id,), value in recalc_dict.items():
        name = corp_name_map.get(corp_id)
        if name:
            result[name] = value
    return result


# ---------------------------------------------------------------------------
# T4A Box 048 (Fees for Services)
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4a
class TestT4ABox048Calc:
    """Verify T4A Box 048 against independent recalculation.

    Recalc: SUM(taxable gross * exchange_rate) per corporation,
    from Tc_Timecard_Gross + Tc_Expense + Tc_Other_Pay (Is_Taxable=1).
    """

    def test_total_matches_recalc(self, t4a_data_records, t4a_recalc):
        """Total Box 048 across all .dat records = total recalc."""
        dat_total = sum(
            int(r.get_raw("fees_for_services")) for r in t4a_data_records
        )
        recalc_total = sum(t4a_recalc["box048"].values())
        assert dat_total == recalc_total, (
            f"Total Box 048: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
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

    def test_per_corporation(
        self, t4a_data_records, t4a_recalc, corp_name_map
    ):
        """Box 048 per corporation: .dat aggregated by corp = recalc.

        Covers Sam A2: per-employee splitting produces different CAST
        truncation than per-corporation aggregation.
        """
        dat_corps = _dat_by_corp(t4a_data_records, "fees_for_services")
        recalc_corps = _recalc_to_corp_names(
            t4a_recalc["box048"], corp_name_map
        )
        mismatches = []
        all_keys = set(dat_corps.keys()) | set(recalc_corps.keys())
        for key in sorted(all_keys):
            dat_val = dat_corps.get(key, 0)
            expected = recalc_corps.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"{key}: dat={dat_val} recalc={expected}"
                )
        assert not mismatches, (
            "Box 048 per-corp mismatches:\n" + "\n".join(mismatches)
        )

    def test_no_missing_corporations(
        self, t4a_data_records, t4a_recalc, corp_name_map
    ):
        """Every recalc corporation should have .dat records."""
        dat_corps = {
            rec.get_text("recipient_last_name")
            for rec in t4a_data_records
        }
        recalc_corps = _recalc_to_corp_names(
            t4a_recalc["box048"], corp_name_map
        )
        missing = set(recalc_corps.keys()) - dat_corps
        assert not missing, f"Recalc corps missing from .dat: {missing}"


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
        assert dat_total == recalc_total, (
            f"Total Box 022: dat={dat_total} recalc={recalc_total} "
            f"diff={dat_total - recalc_total}"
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

    def test_per_corporation(
        self, t4a_data_records, t4a_recalc, corp_name_map
    ):
        """Box 022 per corporation: .dat aggregated by corp = recalc."""
        dat_corps = _dat_by_corp(t4a_data_records, "income_tax_deducted")
        recalc_corps = _recalc_to_corp_names(
            t4a_recalc["box022"], corp_name_map
        )
        mismatches = []
        all_keys = set(dat_corps.keys()) | set(recalc_corps.keys())
        for key in sorted(all_keys):
            dat_val = dat_corps.get(key, 0)
            expected = recalc_corps.get(key, 0)
            if abs(dat_val - expected) > TOLERANCE_CENTS:
                mismatches.append(
                    f"{key}: dat={dat_val} recalc={expected}"
                )
        assert not mismatches, (
            "Box 022 per-corp mismatches:\n" + "\n".join(mismatches)
        )

    def test_no_missing_corporations(
        self, t4a_data_records, t4a_recalc, corp_name_map
    ):
        """Every recalc corporation should have .dat records."""
        dat_corps = {
            rec.get_text("recipient_last_name")
            for rec in t4a_data_records
        }
        recalc_corps = _recalc_to_corp_names(
            t4a_recalc["box022"], corp_name_map
        )
        missing = set(recalc_corps.keys()) - dat_corps
        assert not missing, f"Recalc corps missing from .dat: {missing}"


# ---------------------------------------------------------------------------
# Exchange Rate
# ---------------------------------------------------------------------------

@pytest.mark.calculation
@pytest.mark.t4a
class TestT4AExchangeRate:
    """Verify exchange rate is correctly applied."""

    def test_exchange_rate_applied(self, t4a_data_records, t4a_output):
        """Exchange rate applied — at least some amounts should be non-zero."""
        rate = t4a_output["params"].exchange_rate
        assert rate > 0, f"Exchange rate must be positive, got {rate}"
        has_value = any(
            int(r.get_raw("fees_for_services")) > 0
            for r in t4a_data_records
        )
        assert has_value, f"No non-zero Box 048 with exchange rate {rate}"
