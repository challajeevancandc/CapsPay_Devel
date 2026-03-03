"""PM accuracy test cases — Excel expected values vs .dat output.

Matching is by Eor_Employee_Id (not name) since the test DB has obfuscated
names. Scripts are run per-EOR so every PM case is tested (no skipping).
"""
import pytest

from config import T4_SCRIPT, T4A_SCRIPT, RL1_SCRIPT
from conftest import _execute_and_parse
from pm_cases import EXCEL_PATH, load_pm_cases, t4_cases, t4a_cases, rl1_cases
from pm_helpers import (
    build_corp_map, eid_to_corp_name,
    t4_compare, t4a_compare, rl1_compare,
)
from recalc_queries import get_employee_name_map


def _skip_if_no_excel():
    if not EXCEL_PATH.exists():
        pytest.skip(f"Excel file not found: {EXCEL_PATH}")


def _check_results(label, cases_count, mismatches, skipped):
    """Assert no mismatches; skip if no cases could be tested."""
    tested = cases_count - len(skipped)
    if tested == 0:
        pytest.skip(f"No cases tested (skipped: {len(skipped)})")
    msg = f"{label} ({tested} tested, {len(skipped)} skipped)"
    assert not mismatches, msg + ":\n" + "\n".join(mismatches)


# ---------------------------------------------------------------------------
# Session fixture — runs scripts per-EOR found in PM Excel
# ---------------------------------------------------------------------------

@pytest.fixture(scope="session")
def pm_eor_data(output_dir, db_conn):
    """Run scripts for each EOR in PM cases, build .dat lookups + name maps."""
    cases = load_pm_cases()
    if not cases:
        return {}
    eor_ids = sorted({c.eor_id for c in cases})
    data = {}
    for eor_id in eor_ids:
        t4_out = _execute_and_parse(T4_SCRIPT, output_dir, eor_id=eor_id)
        t4a_out = _execute_and_parse(T4A_SCRIPT, output_dir, eor_id=eor_id)
        rl1_out = _execute_and_parse(RL1_SCRIPT, output_dir, eor_id=eor_id)
        data[eor_id] = {
            "t4_records": t4_out["data_records"],
            "t4a_records": t4a_out["data_records"],
            "rl1_records": rl1_out["data_records"],
            "rate": t4_out["params"].exchange_rate,
            "name_map": get_employee_name_map(db_conn, eor_id),
            "corp_map": build_corp_map(db_conn, eor_id),
        }
    return data


# ---------------------------------------------------------------------------
# T4 PM Cases
# ---------------------------------------------------------------------------

@pytest.mark.pm_cases
@pytest.mark.t4
class TestPMT4Cases:
    """PM accuracy test cases for T4 — Box 14 (wages) and Box 22 (tax)."""

    def test_wages_match(self, pm_eor_data):
        _skip_if_no_excel()
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = t4_cases(eor_id=eor_id)
            if not cases:
                continue
            mm, sk = t4_compare(
                cases, edata["t4_records"], edata["name_map"],
                edata["rate"], "employment_income", use_tax=False)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("T4 Box 14 PM", len(t4_cases()), all_mm, all_sk)

    def test_tax_match(self, pm_eor_data):
        _skip_if_no_excel()
        all_cases = [c for c in t4_cases() if c.tax_usd is not None]
        if not all_cases:
            pytest.skip("No T4 tax cases in Excel")
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = [c for c in t4_cases(eor_id=eor_id)
                     if c.tax_usd is not None]
            if not cases:
                continue
            mm, sk = t4_compare(
                cases, edata["t4_records"], edata["name_map"],
                edata["rate"], "income_tax_deducted", use_tax=True)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("T4 Box 22 PM", len(all_cases), all_mm, all_sk)


# ---------------------------------------------------------------------------
# T4A PM Cases
# ---------------------------------------------------------------------------

@pytest.mark.pm_cases
@pytest.mark.t4a
class TestPMT4ACases:
    """PM accuracy test cases for T4A — Box 048 (fees) and Box 022 (tax).

    Excel column A for T4A is Eor_Employee_Id (not corp ID).
    Bridge: employee_id -> Eor_Loan_Out_Corp_Id -> corp_map -> .dat.
    """

    def test_fees_match(self, pm_eor_data, db_conn):
        _skip_if_no_excel()
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = t4a_cases(eor_id=eor_id)
            if not cases:
                continue
            e2c = eid_to_corp_name(
                db_conn, [c.eor_employee_id for c in cases],
                edata["corp_map"])
            mm, sk = t4a_compare(
                cases, edata["t4a_records"], e2c, edata["rate"],
                "fees_for_services", use_tax=False)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("T4A Box 048 PM", len(t4a_cases()), all_mm, all_sk)

    def test_tax_match(self, pm_eor_data, db_conn):
        _skip_if_no_excel()
        all_cases = [c for c in t4a_cases() if c.tax_usd is not None]
        if not all_cases:
            pytest.skip("No T4A tax cases in Excel")
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = [c for c in t4a_cases(eor_id=eor_id)
                     if c.tax_usd is not None]
            if not cases:
                continue
            e2c = eid_to_corp_name(
                db_conn, [c.eor_employee_id for c in cases],
                edata["corp_map"])
            mm, sk = t4a_compare(
                cases, edata["t4a_records"], e2c, edata["rate"],
                "income_tax_deducted", use_tax=True)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("T4A Box 022 PM", len(all_cases), all_mm, all_sk)


# ---------------------------------------------------------------------------
# RL-1 PM Cases
# ---------------------------------------------------------------------------

@pytest.mark.pm_cases
@pytest.mark.rl1
class TestPMRL1Cases:
    """PM accuracy test cases for RL-1 — Box A (wages) and Box E (QC tax)."""

    def test_wages_match(self, pm_eor_data):
        _skip_if_no_excel()
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = rl1_cases(eor_id=eor_id)
            if not cases:
                continue
            mm, sk = rl1_compare(
                cases, edata["rl1_records"], edata["name_map"],
                edata["rate"], "employment_income", use_tax=False)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("RL-1 Box A PM", len(rl1_cases()), all_mm, all_sk)

    def test_tax_match(self, pm_eor_data):
        _skip_if_no_excel()
        all_cases = [c for c in rl1_cases() if c.tax_usd is not None]
        if not all_cases:
            pytest.skip("No RL-1 tax cases in Excel")
        all_mm, all_sk = [], []
        for eor_id, edata in pm_eor_data.items():
            cases = [c for c in rl1_cases(eor_id=eor_id)
                     if c.tax_usd is not None]
            if not cases:
                continue
            mm, sk = rl1_compare(
                cases, edata["rl1_records"], edata["name_map"],
                edata["rate"], "quebec_tax", use_tax=True)
            all_mm.extend(mm)
            all_sk.extend(sk)
        _check_results("RL-1 Box E PM", len(all_cases), all_mm, all_sk)
