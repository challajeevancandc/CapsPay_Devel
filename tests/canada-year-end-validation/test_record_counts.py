"""Record count validation tests for T4, T4A, and RL-1."""
import pytest
from config import VALID_PROVINCES


# ---------------------------------------------------------------------------
# T4 Record Counts
# ---------------------------------------------------------------------------

@pytest.mark.counts
@pytest.mark.t4
class TestT4RecordCounts:

    def test_one_per_employee_per_province(self, t4_data_records):
        """Each (employee_name, province) combination should appear once."""
        seen = set()
        for i, rec in enumerate(t4_data_records):
            name = rec.get_text("recipient_last_name")
            first = rec.get_text("recipient_first_name")
            prov = rec.get_text("province_of_employment")
            key = (name, first, prov)
            assert key not in seen, (
                f"Record {i}: duplicate ({name}, {first}, {prov})"
            )
            seen.add(key)

    def test_no_duplicate_records(self, t4_data_records):
        """No two records with identical (name, province, Box14, Box22)."""
        seen = set()
        for i, rec in enumerate(t4_data_records):
            key = (
                rec.get_text("recipient_last_name"),
                rec.get_text("province_of_employment"),
                rec.get_raw("employment_income"),
                rec.get_raw("income_tax_deducted"),
            )
            assert key not in seen, f"Record {i}: exact duplicate found"
            seen.add(key)

    def test_province_codes_valid(self, t4_data_records):
        for i, rec in enumerate(t4_data_records):
            prov = rec.get_text("province_of_employment")
            assert prov in VALID_PROVINCES, (
                f"Record {i}: invalid province {prov!r}"
            )

    def test_no_test_employees(self, t4_data_records):
        for i, rec in enumerate(t4_data_records):
            name = rec.get_text("recipient_last_name").upper()
            assert name != "TEST", f"Record {i}: test employee found"

    def test_no_zero_dollar_records(self, t4_data_records):
        """No records where both Box 14 and Box 22 are zero."""
        for i, rec in enumerate(t4_data_records):
            box14 = int(rec.get_raw("employment_income"))
            box22 = int(rec.get_raw("income_tax_deducted"))
            assert box14 > 0 or box22 > 0, (
                f"Record {i}: both Box 14 and Box 22 are zero"
            )


# ---------------------------------------------------------------------------
# T4A Record Counts
# ---------------------------------------------------------------------------

@pytest.mark.counts
@pytest.mark.t4a
class TestT4ARecordCounts:

    @pytest.mark.xfail(reason="ISSUE-1: T4A produces per-employee not per-corp")
    def test_one_per_corporation(self, t4a_data_records):
        """Each corporation name should appear only once."""
        seen = set()
        for i, rec in enumerate(t4a_data_records):
            name = rec.get_text("recipient_last_name")
            assert name not in seen, (
                f"Record {i}: duplicate corporation {name!r}"
            )
            seen.add(name)

    def test_corporations_only(self, t4a_data_records):
        """All T4A records should have business indicator 'B'."""
        for i, rec in enumerate(t4a_data_records):
            assert rec.get_raw("business_indicator") == "B", (
                f"Record {i}: business indicator != 'B'"
            )

    def test_no_zero_dollar_records(self, t4a_data_records):
        for i, rec in enumerate(t4a_data_records):
            box048 = int(rec.get_raw("fees_for_services"))
            box022 = int(rec.get_raw("income_tax_deducted"))
            assert box048 > 0 or box022 > 0, (
                f"Record {i}: both Box 048 and Box 022 are zero"
            )

    def test_no_test_entries(self, t4a_data_records):
        for i, rec in enumerate(t4a_data_records):
            name = rec.get_text("recipient_last_name").upper()
            assert name != "TEST", f"Record {i}: test entry found"


# ---------------------------------------------------------------------------
# RL-1 Record Counts
# ---------------------------------------------------------------------------

@pytest.mark.counts
@pytest.mark.rl1
class TestRL1RecordCounts:

    def test_one_per_employee(self, rl1_data_records):
        """Each employee should appear only once on RL-1."""
        seen = set()
        for i, rec in enumerate(rl1_data_records):
            name = rec.get_text("recipient_last_name")
            first = rec.get_text("recipient_first_name")
            key = (name, first)
            assert key not in seen, (
                f"Record {i}: duplicate ({name}, {first})"
            )
            seen.add(key)

    def test_individuals_only(self, rl1_data_records):
        """RL-1 should NOT have business indicator 'B'."""
        for i, rec in enumerate(rl1_data_records):
            assert rec.get_raw("business_indicator") != "B", (
                f"Record {i}: corporation on RL-1"
            )

    def test_no_test_employees(self, rl1_data_records):
        for i, rec in enumerate(rl1_data_records):
            name = rec.get_text("recipient_last_name").upper()
            assert name != "TEST", f"Record {i}: test employee found"

    def test_no_zero_dollar_records(self, rl1_data_records):
        for i, rec in enumerate(rl1_data_records):
            box_a = int(rec.get_raw("employment_income"))
            box_e = int(rec.get_raw("quebec_tax"))
            assert box_a > 0 or box_e > 0, (
                f"Record {i}: both Box A and Box E are zero"
            )


# ---------------------------------------------------------------------------
# Balancing Record Counts
# ---------------------------------------------------------------------------

@pytest.mark.counts
class TestBalancingRecordCounts:

    def test_t4_exactly_one_balancing(self, t4_balancing):
        assert len(t4_balancing) == 1, (
            f"Expected 1 T4 balancing record, got {len(t4_balancing)}"
        )

    def test_t4a_exactly_one_balancing(self, t4a_balancing):
        assert len(t4a_balancing) == 1, (
            f"Expected 1 T4A balancing record, got {len(t4a_balancing)}"
        )

    def test_rl1_exactly_one_balancing(self, rl1_balancing):
        assert len(rl1_balancing) == 1, (
            f"Expected 1 RL-1 balancing record, got {len(rl1_balancing)}"
        )

    def test_t4_total_records(self, t4_data_records, t4_balancing):
        """Total rows = detail + balancing."""
        total = len(t4_data_records) + len(t4_balancing)
        assert total > 1, "T4 should have at least 1 detail + 1 balancing"

    def test_t4a_total_records(self, t4a_data_records, t4a_balancing):
        total = len(t4a_data_records) + len(t4a_balancing)
        assert total > 1, "T4A should have at least 1 detail + 1 balancing"

    def test_rl1_total_records(self, rl1_data_records, rl1_balancing):
        total = len(rl1_data_records) + len(rl1_balancing)
        assert total > 1, "RL-1 should have at least 1 detail + 1 balancing"
