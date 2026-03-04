"""Format validation tests for T4 form-specific fields and balancing record."""
import pytest
from config import PANS, VALID_PROVINCES, EXPECTED_RECORD_LENGTHS, EXPECTED_BALANCING_LENGTHS


def _assert_numeric_zero_padded(raw: str, expected_len: int, label: str):
    """Verify a numeric field is all digits and correct length."""
    assert len(raw) == expected_len, f"{label}: length {len(raw)} != {expected_len}"
    assert raw.isdigit(), f"{label}: non-digit chars in {raw!r}"


# ---------------------------------------------------------------------------
# T4 Detail Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4
class TestT4RecordLength:

    def test_all_records_correct_length(self, t4_data_records):
        expected = EXPECTED_RECORD_LENGTHS["T4"]
        for i, rec in enumerate(t4_data_records):
            assert rec.record_length == expected, (
                f"Record {i}: length {rec.record_length} != {expected}"
            )

    def test_has_at_least_one_record(self, t4_data_records):
        assert len(t4_data_records) > 0, "No T4 data records produced"


@pytest.mark.format
@pytest.mark.t4
class TestT4FormType:

    def test_form_type_is_t4(self, t4_data_records):
        for rec in t4_data_records:
            ft = rec.get_raw("form_type")
            assert ft.strip() == "T4", f"Form type: {ft!r}"


@pytest.mark.format
@pytest.mark.t4
class TestT4FieldPositions:

    def test_pan_21_chars(self, t4_data_records):
        for rec in t4_data_records:
            assert len(rec.get_raw("pan")) == 21

    def test_pan_correct_per_eor(self, t4_output):
        eor = t4_output["params"].p_eor_id
        expected_pan = PANS.get((eor, "T4"), "")
        for rec in t4_output["data_records"]:
            actual = rec.get_text("pan")
            assert actual == expected_pan, (
                f"PAN: {actual!r} != {expected_pan!r}"
            )

    def test_province_3_chars(self, t4_data_records):
        for rec in t4_data_records:
            assert len(rec.get_raw("province_of_employment")) == 3

    def test_province_is_valid_canadian(self, t4_data_records):
        for i, rec in enumerate(t4_data_records):
            prov = rec.get_text("province_of_employment")
            assert prov in VALID_PROVINCES, (
                f"Record {i}: invalid province {prov!r}"
            )

    def test_sin_9_digits(self, t4_data_records):
        for rec in t4_data_records:
            _assert_numeric_zero_padded(rec.get_raw("sin"), 9, "SIN")


@pytest.mark.format
@pytest.mark.t4
class TestT4NumericFields:

    def test_box14_10_digit_zero_padded(self, t4_data_records):
        for rec in t4_data_records:
            _assert_numeric_zero_padded(
                rec.get_raw("employment_income"), 10, "Box 14"
            )

    def test_box22_10_digit_zero_padded(self, t4_data_records):
        for rec in t4_data_records:
            _assert_numeric_zero_padded(
                rec.get_raw("income_tax_deducted"), 10, "Box 22"
            )

    def test_hardcoded_zero_fields(self, t4_data_records):
        """CPP, EI, QPP, RPP, union, charitable, pension adj all zeros."""
        zero_fields_10 = [
            "cpp_contributions", "ei_insurable_earnings", "qpp_contributions",
            "pensionable_earnings", "ei_premiums", "union_dues",
            "rpp_contributions", "charitable_donations", "pension_adjustment",
            "ppip_premiums", "ppip_insurable",
        ]
        for rec in t4_data_records:
            for fname in zero_fields_10:
                raw = rec.get_raw(fname)
                assert raw.isdigit(), f"{fname}: non-digit {raw!r}"
                assert int(raw) == 0, f"{fname}: expected 0, got {raw!r}"

    def test_dental_benefits_code(self, t4_data_records):
        for rec in t4_data_records:
            assert rec.get_raw("dental_benefits") == "1"

    def test_cpp2_qpp2_zero(self, t4_data_records):
        for rec in t4_data_records:
            _assert_numeric_zero_padded(rec.get_raw("cpp2"), 6, "CPP2")
            _assert_numeric_zero_padded(rec.get_raw("qpp2"), 6, "QPP2")


# ---------------------------------------------------------------------------
# T4 Balancing Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4
class TestT4BalancingFormat:

    def test_record_type_is_3(self, t4_balancing):
        for rec in t4_balancing:
            assert rec.record_type == "3"

    def test_balancing_record_length(self, t4_balancing):
        expected = EXPECTED_BALANCING_LENGTHS["T4"]
        for rec in t4_balancing:
            assert rec.record_length == expected, (
                f"Balancing length {rec.record_length} != {expected}"
            )

    def test_form_type_is_t4(self, t4_balancing):
        for rec in t4_balancing:
            assert rec.get_raw("form_type").strip() == "T4"

    def test_total_fields_are_numeric(self, t4_balancing):
        for rec in t4_balancing:
            _assert_numeric_zero_padded(
                rec.get_raw("total_employment_inc"), 13, "Total Box 14"
            )
            _assert_numeric_zero_padded(
                rec.get_raw("total_income_tax"), 13, "Total Box 22"
            )

    def test_pan_present(self, t4_balancing):
        for rec in t4_balancing:
            pan = rec.get_text("pan")
            assert len(pan) > 0, "Balancing PAN is empty"
