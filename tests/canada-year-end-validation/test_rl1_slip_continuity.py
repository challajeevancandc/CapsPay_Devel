"""RL-1 slip number continuity across EOR 1 (CAPS) and EOR 3 (PAI).

SPEC-16: When the script runs for EOR 1, it outputs the next available
starting slip number.  EOR 3 receives that number and continues the
sequence.  No duplicates across both files.

The Modulus 7 check digit (SPEC-15) must be correct on all slips.
"""
import re
from pathlib import Path

import pytest
import pyodbc

from config import DBConfig, SCRIPTS_DIR, RL1_SCRIPT, OUTPUT_DIR
from dat_parser import parse_dat_output
from sql_runner import (
    read_script, ensure_raw_data_off, ensure_eor_id,
    replace_schema_prefix, execute_sql, parse_declare_block,
    detect_form_type,
)


def _ensure_starting_slip(sql_text: str, starting_slip: int) -> str:
    """Override @P_Starting_Slip_Number in DECLARE block."""
    return re.sub(
        r"(@P_Starting_Slip_Number\s+BIGINT\s*=\s*)\d+",
        rf"\g<1>{starting_slip}",
        sql_text,
    )


def _run_rl1_for_eor(eor_id: int, starting_slip: int = None):
    """Run RL-1 script for a specific EOR, return parsed records + next slip.

    Returns dict with:
        - data_records: list of ParsedRecord
        - next_starting_slip: int (from script's output result set)
    """
    sql_path = SCRIPTS_DIR / RL1_SCRIPT
    sql_text = read_script(sql_path)
    sql_text = ensure_raw_data_off(sql_text)
    sql_text = ensure_eor_id(sql_text, eor_id)
    sql_text = replace_schema_prefix(sql_text)

    if starting_slip is not None:
        sql_text = _ensure_starting_slip(sql_text, starting_slip)

    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    try:
        result_sets = execute_sql(conn, sql_text)
    finally:
        conn.close()

    # RS0 = filename, RS1 = data rows, RS2 = next_starting_slip_number
    raw_rows = []
    if len(result_sets) > 1:
        for row in result_sets[1]:
            raw_rows.append(str(row[0]))

    data_records, _ = parse_dat_output(raw_rows, "RL-1")

    next_slip = None
    if len(result_sets) > 2 and result_sets[2]:
        next_slip = int(result_sets[2][0][0])

    return {
        "data_records": data_records,
        "next_starting_slip": next_slip,
    }


def _get_slip_numbers(records):
    """Extract (base8, check_digit, full9) tuples from records."""
    slips = []
    for rec in records:
        raw = rec.get_raw("tax_slip_number_ppr")
        base = int(raw[:8])
        check = int(raw[8])
        full = int(raw)
        slips.append((base, check, full))
    return slips


@pytest.mark.format
@pytest.mark.rl1
class TestRL1SlipContinuity:
    """Verify slip numbers are continuous across EOR 1 and EOR 3."""

    @pytest.fixture(scope="class")
    def eor1_result(self):
        """Run RL-1 for EOR 1 (CAPS)."""
        return _run_rl1_for_eor(eor_id=1)

    @pytest.fixture(scope="class")
    def eor3_result(self, eor1_result):
        """Run RL-1 for EOR 3 (PAI), starting from EOR 1's next slip."""
        next_slip = eor1_result["next_starting_slip"]
        assert next_slip is not None, (
            "Script did not output next_starting_slip_number"
        )
        return _run_rl1_for_eor(eor_id=3, starting_slip=next_slip)

    def test_eor1_has_records(self, eor1_result):
        assert len(eor1_result["data_records"]) > 0, "No EOR 1 RL-1 records"

    def test_eor3_has_records(self, eor3_result):
        assert len(eor3_result["data_records"]) > 0, "No EOR 3 RL-1 records"

    def test_eor1_outputs_next_slip(self, eor1_result):
        """EOR 1 must output the next available starting slip number."""
        assert eor1_result["next_starting_slip"] is not None

    def test_eor3_continues_from_eor1(self, eor1_result, eor3_result):
        """EOR 3's first base number = EOR 1's last base number + 1."""
        eor1_slips = _get_slip_numbers(eor1_result["data_records"])
        eor3_slips = _get_slip_numbers(eor3_result["data_records"])

        eor1_last_base = eor1_slips[-1][0]
        eor3_first_base = eor3_slips[0][0]

        assert eor3_first_base == eor1_last_base + 1, (
            f"EOR 3 first base {eor3_first_base} != "
            f"EOR 1 last base {eor1_last_base} + 1"
        )

    def test_no_duplicates_across_eors(self, eor1_result, eor3_result):
        """No slip number duplicates across both EOR files."""
        eor1_fulls = {s[2] for s in _get_slip_numbers(eor1_result["data_records"])}
        eor3_fulls = {s[2] for s in _get_slip_numbers(eor3_result["data_records"])}

        overlap = eor1_fulls & eor3_fulls
        assert len(overlap) == 0, (
            f"Duplicate slip numbers across EORs: {overlap}"
        )

    def test_all_check_digits_correct(self, eor1_result, eor3_result):
        """Modulus 7 check digit correct on all slips from both EORs."""
        all_records = (
            eor1_result["data_records"] + eor3_result["data_records"]
        )
        for i, rec in enumerate(all_records):
            raw = rec.get_raw("tax_slip_number_ppr")
            base = int(raw[:8])
            check = int(raw[8])
            expected = base % 7
            assert check == expected, (
                f"Record {i}: slip {raw} — check digit {check} != "
                f"{base} % 7 = {expected}"
            )
