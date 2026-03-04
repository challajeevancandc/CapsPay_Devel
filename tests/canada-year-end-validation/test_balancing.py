"""Balancing record validation — totals must equal sum of detail records."""
import pytest
from decimal import Decimal
from dat_parser import parse_dollars


# ---------------------------------------------------------------------------
# T4 Balancing
# ---------------------------------------------------------------------------

@pytest.mark.balancing
@pytest.mark.t4
class TestT4Balancing:

    def test_total_box14_equals_sum_of_details(self, t4_data_records, t4_balancing):
        """Balancing total employment income = SUM(all detail Box 14)."""
        detail_sum = sum(
            int(rec.get_raw("employment_income"))
            for rec in t4_data_records
        )
        assert len(t4_balancing) == 1
        bal = t4_balancing[0]
        bal_total = int(bal.get_raw("total_employment_inc"))
        assert bal_total == detail_sum, (
            f"T4 Bal Box 14: {bal_total} != SUM details {detail_sum}"
        )

    def test_total_box22_equals_sum_of_details(self, t4_data_records, t4_balancing):
        """Balancing total income tax = SUM(all detail Box 22)."""
        detail_sum = sum(
            int(rec.get_raw("income_tax_deducted"))
            for rec in t4_data_records
        )
        assert len(t4_balancing) == 1
        bal = t4_balancing[0]
        bal_total = int(bal.get_raw("total_income_tax"))
        assert bal_total == detail_sum, (
            f"T4 Bal Box 22: {bal_total} != SUM details {detail_sum}"
        )

    def test_pan_matches_detail(self, t4_data_records, t4_balancing):
        """PAN in balancing must match PAN in detail records."""
        assert len(t4_balancing) == 1
        bal_pan = t4_balancing[0].get_text("pan")
        for rec in t4_data_records:
            detail_pan = rec.get_text("pan")
            assert detail_pan == bal_pan, (
                f"Detail PAN {detail_pan!r} != Bal PAN {bal_pan!r}"
            )

    def test_hardcoded_zero_totals(self, t4_balancing):
        """CPP, EI, QPP, RPP, etc. totals should all be zero."""
        assert len(t4_balancing) == 1
        bal = t4_balancing[0]
        zero_fields = [
            "total_cpp", "total_ei_insurable", "total_qpp",
            "total_pensionable", "total_ei_premiums", "total_union_dues",
            "total_rpp", "total_charitable", "total_pension_adj",
            "total_ppip", "total_ppip_insurable", "total_cpp2", "total_qpp2",
        ]
        for fname in zero_fields:
            raw = bal.get_raw(fname)
            assert int(raw) == 0, f"T4 Bal {fname}: expected 0, got {raw!r}"


# ---------------------------------------------------------------------------
# T4A Balancing
# ---------------------------------------------------------------------------

@pytest.mark.balancing
@pytest.mark.t4a
class TestT4ABalancing:

    def test_total_box048_equals_sum_of_details(self, t4a_data_records, t4a_balancing):
        """Balancing total fees = SUM(all detail Box 048)."""
        detail_sum = sum(
            int(rec.get_raw("fees_for_services"))
            for rec in t4a_data_records
        )
        assert len(t4a_balancing) == 1
        bal_total = int(t4a_balancing[0].get_raw("total_fees"))
        assert bal_total == detail_sum, (
            f"T4A Bal Box 048: {bal_total} != SUM details {detail_sum}"
        )

    def test_total_box022_equals_sum_of_details(self, t4a_data_records, t4a_balancing):
        """Balancing total income tax = SUM(all detail Box 022)."""
        detail_sum = sum(
            int(rec.get_raw("income_tax_deducted"))
            for rec in t4a_data_records
        )
        assert len(t4a_balancing) == 1
        bal_total = int(t4a_balancing[0].get_raw("total_income_tax"))
        assert bal_total == detail_sum, (
            f"T4A Bal Box 022: {bal_total} != SUM details {detail_sum}"
        )

    def test_pan_matches_detail(self, t4a_data_records, t4a_balancing):
        assert len(t4a_balancing) == 1
        bal_pan = t4a_balancing[0].get_text("payer_account_number")
        for rec in t4a_data_records:
            detail_pan = rec.get_text("payer_account_number")
            assert detail_pan == bal_pan, (
                f"Detail PAN {detail_pan!r} != Bal PAN {bal_pan!r}"
            )

    def test_hardcoded_zero_totals(self, t4a_balancing):
        assert len(t4a_balancing) == 1
        bal = t4a_balancing[0]
        zero_fields = [
            "total_pension", "total_lump_sum",
            "total_commissions", "total_annuities",
        ]
        for fname in zero_fields:
            raw = bal.get_raw(fname)
            assert int(raw) == 0, f"T4A Bal {fname}: expected 0, got {raw!r}"


# ---------------------------------------------------------------------------
# RL-1 Balancing
# ---------------------------------------------------------------------------

@pytest.mark.balancing
@pytest.mark.rl1
class TestRL1Balancing:

    def test_total_box_a_equals_sum_of_details(self, rl1_data_records, rl1_balancing):
        """Balancing total Box A = SUM(all detail Box A)."""
        detail_sum = sum(
            int(rec.get_raw("employment_income"))
            for rec in rl1_data_records
        )
        assert len(rl1_balancing) == 1
        bal_total = int(rl1_balancing[0].get_raw("total_employment_inc"))
        assert bal_total == detail_sum, (
            f"RL-1 Bal Box A: {bal_total} != SUM details {detail_sum}"
        )

    def test_total_box_e_equals_sum_of_details(self, rl1_data_records, rl1_balancing):
        """Balancing total Box E = SUM(all detail Box E)."""
        detail_sum = sum(
            int(rec.get_raw("quebec_tax"))
            for rec in rl1_data_records
        )
        assert len(rl1_balancing) == 1
        bal_total = int(rl1_balancing[0].get_raw("total_quebec_tax"))
        assert bal_total == detail_sum, (
            f"RL-1 Bal Box E: {bal_total} != SUM details {detail_sum}"
        )

    def test_hardcoded_zero_totals(self, rl1_balancing):
        assert len(rl1_balancing) == 1
        bal = rl1_balancing[0]
        zero_fields = [
            "total_qpp", "total_ei", "total_rpp", "total_union_dues",
            "total_pensionable", "total_meals", "total_motor_vehicle",
            "total_private_health", "total_trips", "total_other_benefits",
            "total_commissions", "total_charitable", "total_other_taxable",
            "total_multi_employer", "total_deferred_salary",
            "total_indian_income", "total_tips", "total_allocated_tips",
            "total_phased_retire", "total_cpp", "total_qpip",
            "total_qpip_insurable",
        ]
        for fname in zero_fields:
            raw = bal.get_raw(fname)
            assert int(raw) == 0, f"RL-1 Bal {fname}: expected 0, got {raw!r}"
