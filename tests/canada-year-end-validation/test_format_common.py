"""Format validation tests for common header fields (pos 1-800), all form types."""
import pytest
from field_defs_common import COMMON_FIELDS


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _check_field_in_records(records, field_name, expected_len):
    """Verify a field has the correct raw length in all records."""
    for i, rec in enumerate(records):
        raw = rec.get_raw(field_name)
        assert len(raw) == expected_len, (
            f"Record {i}: {field_name} length {len(raw)} != {expected_len}"
        )


def _check_space_padded(records, field_name):
    """Verify a field is left-justified, right-padded with spaces."""
    for i, rec in enumerate(records):
        raw = rec.get_raw(field_name)
        stripped = raw.rstrip()
        expected = stripped.ljust(len(raw))
        assert raw == expected, (
            f"Record {i}: {field_name} not space-padded: {raw!r}"
        )


# ---------------------------------------------------------------------------
# T4 common header tests
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4
class TestT4CommonHeader:

    def test_record_type_is_1(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.record_type == "1"

    def test_recipient_last_name_40_chars(self, t4_data_records):
        _check_field_in_records(t4_data_records, "recipient_last_name", 40)

    def test_recipient_first_name_40_chars(self, t4_data_records):
        _check_field_in_records(t4_data_records, "recipient_first_name", 40)

    def test_recipient_name_space_padded(self, t4_data_records):
        _check_space_padded(t4_data_records, "recipient_last_name")
        _check_space_padded(t4_data_records, "recipient_first_name")

    def test_payer_name_40_chars(self, t4_data_records):
        _check_field_in_records(t4_data_records, "payer_name", 40)

    def test_payer_name_not_empty(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.get_text("payer_name") != ""

    def test_payer_country_indicator_is_1(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.get_raw("payer_country_ind") == "1"

    def test_contact_name(self, t4_data_records):
        for rec in t4_data_records:
            assert "BETHANY SUAREZ" in rec.get_text("employer_contact_name").upper()

    def test_contact_area_code(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.get_raw("contact_area_code") == "818"

    def test_contact_phone(self, t4_data_records):
        for rec in t4_data_records:
            assert "8486022" in rec.get_raw("contact_phone")

    def test_business_indicator_blank_for_t4(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.get_raw("business_indicator") == " "

    def test_filler_fields_are_spaces(self, t4_data_records):
        filler_fields = [
            "filler_2", "filler_14", "filler_40", "filler_42",
            "filler_44", "filler_45", "filler_46",
        ]
        for rec in t4_data_records:
            for fname in filler_fields:
                raw = rec.get_raw(fname)
                assert raw == " " * len(raw), (
                    f"{fname}: expected all spaces, got {raw!r}"
                )

    def test_country_indicator_valid(self, t4_data_records):
        for rec in t4_data_records:
            ind = rec.get_raw("recipient_country_ind")
            assert ind in ("1", "2", "3"), f"Invalid country indicator: {ind!r}"


# ---------------------------------------------------------------------------
# T4A common header tests
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4a
class TestT4ACommonHeader:

    def test_record_type_is_1(self, t4a_data_records):
        for rec in t4a_data_records:
            assert rec.record_type == "1"

    def test_business_indicator_is_b(self, t4a_data_records):
        for rec in t4a_data_records:
            assert rec.get_raw("business_indicator") == "B"

    def test_payer_country_indicator_is_1(self, t4a_data_records):
        for rec in t4a_data_records:
            assert rec.get_raw("payer_country_ind") == "1"

    def test_recipient_name_40_chars(self, t4a_data_records):
        _check_field_in_records(t4a_data_records, "recipient_last_name", 40)

    def test_payer_name_not_empty(self, t4a_data_records):
        for rec in t4a_data_records:
            assert rec.get_text("payer_name") != ""

    def test_contact_name(self, t4a_data_records):
        for rec in t4a_data_records:
            assert "BETHANY SUAREZ" in rec.get_text("employer_contact_name").upper()


# ---------------------------------------------------------------------------
# RL-1 common header tests
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.rl1
class TestRL1CommonHeader:

    def test_record_type_is_1(self, rl1_data_records):
        for rec in rl1_data_records:
            assert rec.record_type == "1"

    def test_business_indicator_blank_for_rl1(self, rl1_data_records):
        for rec in rl1_data_records:
            assert rec.get_raw("business_indicator") == " "

    def test_payer_country_indicator_is_1(self, rl1_data_records):
        for rec in rl1_data_records:
            assert rec.get_raw("payer_country_ind") == "1"

    def test_recipient_name_40_chars(self, rl1_data_records):
        _check_field_in_records(rl1_data_records, "recipient_last_name", 40)

    def test_recipient_name_not_empty(self, rl1_data_records):
        for rec in rl1_data_records:
            assert rec.get_text("recipient_last_name") != ""

    def test_payer_name_not_empty(self, rl1_data_records):
        for rec in rl1_data_records:
            assert rec.get_text("payer_name") != ""

    def test_contact_name(self, rl1_data_records):
        for rec in rl1_data_records:
            assert "BETHANY SUAREZ" in rec.get_text("employer_contact_name").upper()
