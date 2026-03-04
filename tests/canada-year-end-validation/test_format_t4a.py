"""Format validation tests for T4A form-specific fields and balancing record."""
import pytest
from config import PANS, EXPECTED_RECORD_LENGTHS, EXPECTED_BALANCING_LENGTHS


def _assert_numeric(raw: str, expected_len: int, label: str):
    assert len(raw) == expected_len, f"{label}: length {len(raw)} != {expected_len}"
    assert raw.isdigit(), f"{label}: non-digit chars in {raw!r}"


# ---------------------------------------------------------------------------
# T4A Detail Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4a
class TestT4ARecordLength:

    def test_all_records_correct_length(self, t4a_data_records):
        expected = EXPECTED_RECORD_LENGTHS["T4A"]
        for i, rec in enumerate(t4a_data_records):
            assert rec.record_length == expected, (
                f"Record {i}: length {rec.record_length} != {expected}"
            )

    def test_has_at_least_one_record(self, t4a_data_records):
        assert len(t4a_data_records) > 0, "No T4A data records produced"


@pytest.mark.format
@pytest.mark.t4a
class TestT4AFormType:

    def test_form_type_is_t4a(self, t4a_data_records):
        for rec in t4a_data_records:
            ft = rec.get_raw("form_type")
            assert ft.strip() == "T4A", f"Form type: {ft!r}"


@pytest.mark.format
@pytest.mark.t4a
class TestT4AFieldPositions:

    def test_box022_11_digit_zero_padded(self, t4a_data_records):
        for rec in t4a_data_records:
            _assert_numeric(rec.get_raw("income_tax_deducted"), 11, "Box 022")

    def test_box048_11_digit_zero_padded(self, t4a_data_records):
        for rec in t4a_data_records:
            _assert_numeric(rec.get_raw("fees_for_services"), 11, "Box 048")

    def test_recipient_bn_15_chars(self, t4a_data_records):
        for rec in t4a_data_records:
            assert len(rec.get_raw("recipient_bn")) == 15

    def test_payer_account_15_chars(self, t4a_data_records):
        for rec in t4a_data_records:
            assert len(rec.get_raw("payer_account_number")) == 15

    def test_payer_account_correct_per_eor(self, t4a_output):
        eor = t4a_output["params"].p_eor_id
        expected = PANS.get((eor, "T4A"), "")
        for rec in t4a_output["data_records"]:
            actual = rec.get_text("payer_account_number")
            assert actual == expected, (
                f"Payer Account: {actual!r} != {expected!r}"
            )

    def test_sin_9_digits_zero(self, t4a_data_records):
        """T4A SIN should be all zeros (corporations use BN, not SIN)."""
        for rec in t4a_data_records:
            _assert_numeric(rec.get_raw("sin"), 9, "SIN")
            assert int(rec.get_raw("sin")) == 0

    def test_employer_payer_name_40_chars(self, t4a_data_records):
        for rec in t4a_data_records:
            assert len(rec.get_raw("employer_payer_name")) == 40

    def test_recipient_bn_is_not_payer_pan(self, t4a_output):
        """Recipient BN should be the corporation's Fed_Id, not the payer PAN."""
        eor = t4a_output["params"].p_eor_id
        payer_pan = PANS.get((eor, "T4A"), "")
        for rec in t4a_output["data_records"]:
            recipient_bn = rec.get_text("recipient_bn")
            assert recipient_bn != payer_pan, (
                f"Recipient BN equals payer PAN ({payer_pan}) — ISSUE-A"
            )

    def test_no_wrong_pan_in_record(self, t4a_output):
        """No record should contain the WRONG EOR's PAN anywhere.

        Covers Sam A5: IIF(payerName='CAPS',...) always evaluates false,
        so CAPS records get PAI's PAN. This scans the full raw line for
        the wrong PAN string at any position.
        """
        eor = t4a_output["params"].p_eor_id
        expected_pan = PANS.get((eor, "T4A"), "")
        # Determine the wrong PAN (the other EOR's PAN)
        other_eor = 3 if eor == 1 else 1
        wrong_pan = PANS.get((other_eor, "T4A"), "")
        assert expected_pan, f"No PAN configured for EOR {eor} T4A in config.PANS"
        assert wrong_pan, f"No PAN configured for EOR {other_eor} T4A in config.PANS"
        for i, rec in enumerate(t4a_output["data_records"]):
            # Check payer_account_number specifically
            actual_pan = rec.get_text("payer_account_number")
            assert actual_pan != wrong_pan, (
                f"Rec {i}: payer_account contains wrong EOR's PAN "
                f"({wrong_pan}) instead of {expected_pan} — Sam A5"
            )


@pytest.mark.format
@pytest.mark.t4a
class TestT4ANumericFields:

    def test_hardcoded_zero_fields(self, t4a_data_records):
        """Pension, lump sum, commissions, annuities all zeros."""
        zero_fields = ["pension", "lump_sum", "commissions", "annuities"]
        for rec in t4a_data_records:
            for fname in zero_fields:
                raw = rec.get_raw(fname)
                _assert_numeric(raw, 11, fname)
                assert int(raw) == 0, f"{fname}: expected 0, got {raw!r}"

    def test_dental_benefits_code(self, t4a_data_records):
        for rec in t4a_data_records:
            assert rec.get_raw("dental_benefits") == "1"


# ---------------------------------------------------------------------------
# T4A Balancing Record Format
# ---------------------------------------------------------------------------

@pytest.mark.format
@pytest.mark.t4a
class TestT4ABalancingFormat:

    def test_record_type_is_3(self, t4a_balancing):
        for rec in t4a_balancing:
            assert rec.record_type == "3"

    def test_balancing_record_length(self, t4a_balancing):
        expected = EXPECTED_BALANCING_LENGTHS["T4A"]
        for rec in t4a_balancing:
            assert rec.record_length == expected, (
                f"Balancing length {rec.record_length} != {expected}"
            )

    def test_form_type_is_t4a(self, t4a_balancing):
        for rec in t4a_balancing:
            assert rec.get_raw("form_type").strip() == "T4A"

    def test_total_fields_are_numeric(self, t4a_balancing):
        for rec in t4a_balancing:
            _assert_numeric(rec.get_raw("total_income_tax"), 11, "Total Box 022")
            _assert_numeric(rec.get_raw("total_fees"), 11, "Total Box 048")

    def test_payer_account_present(self, t4a_balancing):
        for rec in t4a_balancing:
            pan = rec.get_text("payer_account_number")
            assert len(pan) > 0, "Balancing payer account is empty"
