"""RL-1 slip number validation — Revenue Quebec Modulus 7 check digit.

SPEC-15: The 9th digit of every RL-1 slip number must be a check digit
calculated as (first_8_digits % 7).  The check digit cycles 0-6 and
never exceeds 6.

These tests run against .dat output from the CPY-4476 RL-1 script.
"""
import pytest


def _split_slip(slip_str: str):
    """Split a 9-char slip number into (8-digit base, check digit)."""
    assert len(slip_str) == 9, f"Slip number must be 9 chars, got {len(slip_str)}: {slip_str!r}"
    assert slip_str.isdigit(), f"Slip number must be all digits: {slip_str!r}"
    base = int(slip_str[:8])
    check = int(slip_str[8])
    return base, check


@pytest.mark.format
@pytest.mark.rl1
class TestRL1SlipNumberCheckDigit:
    """Validate Revenue Quebec Modulus 7 check digit on RL-1 slip numbers."""

    def test_slip_number_is_9_digits(self, rl1_data_records):
        """Every RL-1 record must have a 9-digit slip number."""
        for i, rec in enumerate(rl1_data_records):
            raw = rec.get_raw("tax_slip_number_ppr")
            assert len(raw) == 9, (
                f"Record {i}: slip number length {len(raw)} != 9: {raw!r}"
            )
            assert raw.isdigit(), (
                f"Record {i}: slip number has non-digit chars: {raw!r}"
            )

    def test_check_digit_is_modulus_7(self, rl1_data_records):
        """9th digit must equal (first 8 digits % 7)."""
        for i, rec in enumerate(rl1_data_records):
            raw = rec.get_raw("tax_slip_number_ppr")
            base, check = _split_slip(raw)
            expected = base % 7
            assert check == expected, (
                f"Record {i}: slip {raw} — check digit {check} != "
                f"{base} % 7 = {expected}"
            )

    def test_check_digit_never_exceeds_6(self, rl1_data_records):
        """Check digit must be 0-6 (never 7, 8, or 9)."""
        for i, rec in enumerate(rl1_data_records):
            raw = rec.get_raw("tax_slip_number_ppr")
            check = int(raw[8])
            assert check <= 6, (
                f"Record {i}: slip {raw} — check digit {check} > 6"
            )

    def test_slip_numbers_are_sequential(self, rl1_data_records):
        """The 8-digit base numbers must be sequential (increment by 1)."""
        bases = []
        for rec in rl1_data_records:
            raw = rec.get_raw("tax_slip_number_ppr")
            base, _ = _split_slip(raw)
            bases.append(base)

        assert len(bases) > 0, "No RL-1 records to check"
        for i in range(1, len(bases)):
            assert bases[i] == bases[i - 1] + 1, (
                f"Record {i}: base {bases[i]} is not sequential — "
                f"expected {bases[i - 1] + 1}"
            )

    def test_slip_numbers_are_unique(self, rl1_data_records):
        """All 9-digit slip numbers must be unique."""
        slips = [rec.get_raw("tax_slip_number_ppr") for rec in rl1_data_records]
        assert len(slips) == len(set(slips)), (
            f"Duplicate slip numbers found: {len(slips)} total, "
            f"{len(set(slips))} unique"
        )

    def test_mag_and_ppr_slip_numbers_match(self, rl1_data_records):
        """Field 69 (tax_slip_number_mag) must equal field 77 (tax_slip_number_ppr)."""
        for i, rec in enumerate(rl1_data_records):
            mag = rec.get_raw("tax_slip_number_mag")
            ppr = rec.get_raw("tax_slip_number_ppr")
            assert mag == ppr, (
                f"Record {i}: mag={mag!r} != ppr={ppr!r}"
            )

    def test_mag_slip_number_is_9_digits(self, rl1_data_records):
        """Field 69 (tax_slip_number_mag) must be a 9-digit number."""
        for i, rec in enumerate(rl1_data_records):
            raw = rec.get_raw("tax_slip_number_mag")
            assert len(raw) == 9, (
                f"Record {i}: mag slip length {len(raw)} != 9: {raw!r}"
            )
            assert raw.isdigit(), (
                f"Record {i}: mag slip has non-digit chars: {raw!r}"
            )

    def test_vendor_examples_modulus_7(self):
        """Verify Modulus 7 formula against all 14 vendor-confirmed examples."""
        vendor_examples = [
            (32495001, 324950010),
            (32495002, 324950021),
            (32495003, 324950032),
            (32495004, 324950043),
            (32495005, 324950054),
            (32495006, 324950065),
            (32495007, 324950076),
            (32495008, 324950080),
            (32495009, 324950091),
            (32495010, 324950102),
            (32495011, 324950113),
            (32495012, 324950124),
            (32495013, 324950135),
            (32495014, 324950146),
        ]
        for base8, expected9 in vendor_examples:
            check_digit = base8 % 7
            actual9 = base8 * 10 + check_digit
            assert actual9 == expected9, (
                f"Base {base8}: expected {expected9}, got {actual9}"
            )

    def test_official_example_modulus_7(self):
        """Verify against Revenue Quebec's official example (71997012 → 719970123)."""
        base = 71997012
        expected_check = 3
        expected_full = 719970123

        check_digit = base % 7
        assert check_digit == expected_check, (
            f"Official example: {base} % 7 = {check_digit}, expected {expected_check}"
        )
        full = base * 10 + check_digit
        assert full == expected_full, (
            f"Official example: expected {expected_full}, got {full}"
        )
