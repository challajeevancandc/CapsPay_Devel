"""Format validation tests for RL-1 form-specific fields and balancing record."""
import pytest
from config import PANS, EXPECTED_RECORD_LENGTHS, EXPECTED_BALANCING_LENGTHS


def _assert_numeric(raw: str, expected_len: int, label: str):
    assert len(raw) == expected_len, f"{label}: length {len(raw)} != {expected_len}"
    assert raw.isdigit(), f"{label}: non-digit chars in {raw!r}"


# ---------------------------------------------------------------------------
# RL-1 Detail Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.rl1
class TestRL1RecordLength:

    def test_all_records_correct_length(self, rl1_data_records):
        expected = EXPECTED_RECORD_LENGTHS["RL-1"]
        for i, rec in enumerate(rl1_data_records):
            assert rec.record_length == expected, (
                f"Record {i}: length {rec.record_length} != {expected}"
            )

    def test_has_at_least_one_record(self, rl1_data_records):
        assert len(rl1_data_records) > 0, "No RL-1 data records produced"


@pytest.mark.format
@pytest.mark.rl1
class TestRL1FormType:

    def test_form_type_is_rl1(self, rl1_data_records):
        for rec in rl1_data_records:
            ft = rec.get_raw("form_type")
            assert ft.strip() == "RL-1", f"Form type: {ft!r}"


@pytest.mark.format
@pytest.mark.rl1
class TestRL1FieldPositions:

    def test_box_a_10_digit_zero_padded(self, rl1_data_records):
        for rec in rl1_data_records:
            _assert_numeric(rec.get_raw("employment_income"), 10, "Box A")

    def test_box_e_10_digit_zero_padded(self, rl1_data_records):
        for rec in rl1_data_records:
            _assert_numeric(rec.get_raw("quebec_tax"), 10, "Box E")

    def test_sin_9_digits(self, rl1_data_records):
        for rec in rl1_data_records:
            _assert_numeric(rec.get_raw("sin"), 9, "SIN")

    def test_account_number_16_chars(self, rl1_data_records):
        for rec in rl1_data_records:
            assert len(rec.get_raw("account_number")) == 16

    def test_account_number_correct_per_eor(self, rl1_output):
        eor = rl1_output["params"].p_eor_id
        expected = PANS.get((eor, "RL-1"), "")
        for rec in rl1_output["data_records"]:
            actual = rec.get_text("account_number")
            assert actual == expected, (
                f"Account number: {actual!r} != {expected!r}"
            )


@pytest.mark.format
@pytest.mark.rl1
class TestRL1NumericFields:

    def test_hardcoded_zero_fields(self, rl1_data_records):
        """QPP, EI, RPP, union, health, etc. all zeros."""
        zero_fields = [
            "qpp_contributions", "ei_premiums", "rpp_contributions",
            "union_dues", "pensionable_wages", "qpip_premiums",
            "qpip_insurable", "private_health", "trips_remote",
            "other_benefits", "commissions", "charitable_donations",
            "other_taxable_income", "multi_employer_ins",
            "deferred_salary", "indian_income", "tips_received",
            "tips_allocated", "phased_retirement",
            "meals_accommodation", "motor_vehicle",
        ]
        for rec in rl1_data_records:
            for fname in zero_fields:
                raw = rec.get_raw(fname)
                _assert_numeric(raw, 10, fname)
                assert int(raw) == 0, f"{fname}: expected 0, got {raw!r}"

    def test_box_a_has_value(self, rl1_data_records):
        """Box A (employment income) should not be zero for all records."""
        non_zero = sum(
            1 for rec in rl1_data_records
            if int(rec.get_raw("employment_income")) > 0
        )
        assert non_zero > 0, "All RL-1 Box A values are zero"

    def test_box_e_has_value(self, rl1_data_records):
        """Box E (Quebec tax) should not be zero for all records."""
        non_zero = sum(
            1 for rec in rl1_data_records
            if int(rec.get_raw("quebec_tax")) > 0
        )
        assert non_zero > 0, "All RL-1 Box E values are zero"


# ---------------------------------------------------------------------------
# RL-1 Balancing Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.rl1
class TestRL1BalancingFormat:

    def test_record_type_is_3(self, rl1_balancing):
        for rec in rl1_balancing:
            assert rec.record_type == "3"

    def test_balancing_record_length(self, rl1_balancing):
        expected = EXPECTED_BALANCING_LENGTHS["RL-1"]
        for rec in rl1_balancing:
            assert rec.record_length == expected, (
                f"Balancing length {rec.record_length} != {expected}"
            )

    def test_form_type_is_rl1(self, rl1_balancing):
        for rec in rl1_balancing:
            assert rec.get_raw("form_type").strip() == "RL-1"

    def test_total_fields_are_numeric(self, rl1_balancing):
        for rec in rl1_balancing:
            _assert_numeric(
                rec.get_raw("total_employment_inc"), 12, "Total Box A"
            )
            _assert_numeric(
                rec.get_raw("total_quebec_tax"), 12, "Total Box E"
            )
