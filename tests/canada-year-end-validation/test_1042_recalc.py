"""1042-S independent recalc tests — compare script output vs DB queries.

Every monetary value and record is independently calculated from the
database and compared against the CPY-3552 script output.
"""
from decimal import Decimal

import pytest
import pyodbc

from config import DBConfig
from recalc_1042 import (
    get_expected_individuals, get_expected_loanouts, get_eor_info,
)
from conftest_1042 import _run_1042_script

TOLERANCE = Decimal("0.01")  # ±1 cent


def _to_decimal(val) -> Decimal:
    if val is None:
        return Decimal("0")
    return Decimal(str(val))


@pytest.fixture(scope="module")
def conn():
    cfg = DBConfig.from_env()
    c = pyodbc.connect(cfg.connection_string)
    yield c
    c.close()


@pytest.fixture(scope="module")
def script_eor1():
    return _run_1042_script(eor_id=1)


@pytest.fixture(scope="module")
def script_eor3():
    return _run_1042_script(eor_id=3)


@pytest.fixture(scope="module")
def recalc_individuals_eor1(conn):
    return get_expected_individuals(conn, eor_id=1)


@pytest.fixture(scope="module")
def recalc_individuals_eor3(conn):
    return get_expected_individuals(conn, eor_id=3)


@pytest.fixture(scope="module")
def recalc_loanouts_eor1(conn):
    return get_expected_loanouts(conn, eor_id=1)


@pytest.fixture(scope="module")
def recalc_loanouts_eor3(conn):
    return get_expected_loanouts(conn, eor_id=3)


def _script_individuals(script_rows):
    """Filter script output to individual records (Box 13F = '16')."""
    return [r for r in script_rows if str(r.get("BOX_13F_RECIPIENT_CH3_STATUS_CODE")) == "16"]


def _script_loanouts(script_rows):
    """Filter script output to loan-out records (Box 13F = '15')."""
    return [r for r in script_rows if str(r.get("BOX_13F_RECIPIENT_CH3_STATUS_CODE")) == "15"]


@pytest.mark.form1042
class TestRecordCounts:
    """Verify correct number of records for each EOR."""

    def test_eor1_individual_count(self, script_eor1, recalc_individuals_eor1):
        script_count = len(_script_individuals(script_eor1))
        recalc_count = len(recalc_individuals_eor1)
        assert script_count == recalc_count, (
            f"EOR 1 individuals: script={script_count}, recalc={recalc_count}"
        )

    def test_eor3_individual_count(self, script_eor3, recalc_individuals_eor3):
        script_count = len(_script_individuals(script_eor3))
        recalc_count = len(recalc_individuals_eor3)
        assert script_count == recalc_count, (
            f"EOR 3 individuals: script={script_count}, recalc={recalc_count}"
        )

    def test_eor1_loanout_count(self, script_eor1, recalc_loanouts_eor1):
        script_count = len(_script_loanouts(script_eor1))
        recalc_count = len(recalc_loanouts_eor1)
        assert script_count == recalc_count, (
            f"EOR 1 loan-outs: script={script_count}, recalc={recalc_count}"
        )

    def test_eor3_loanout_count(self, script_eor3, recalc_loanouts_eor3):
        script_count = len(_script_loanouts(script_eor3))
        recalc_count = len(recalc_loanouts_eor3)
        assert script_count == recalc_count, (
            f"EOR 3 loan-outs: script={script_count}, recalc={recalc_count}"
        )

    def test_eor1_total_count(self, script_eor1, recalc_individuals_eor1,
                               recalc_loanouts_eor1):
        expected = len(recalc_individuals_eor1) + len(recalc_loanouts_eor1)
        assert len(script_eor1) == expected, (
            f"EOR 1 total: script={len(script_eor1)}, recalc={expected}"
        )

    def test_eor3_total_count(self, script_eor3, recalc_individuals_eor3,
                               recalc_loanouts_eor3):
        expected = len(recalc_individuals_eor3) + len(recalc_loanouts_eor3)
        assert len(script_eor3) == expected, (
            f"EOR 3 total: script={len(script_eor3)}, recalc={expected}"
        )


@pytest.mark.form1042
class TestGrossAmounts:
    """Verify Box 2 (Gross Income) matches independent calculation."""

    def test_eor1_individual_gross(self, script_eor1, recalc_individuals_eor1):
        script_ind = _script_individuals(script_eor1)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_ind}
        for rec in recalc_individuals_eor1:
            name = rec["Name"]
            assert name in script_by_name, f"Missing individual: {name}"
            script_gross = _to_decimal(script_by_name[name]["BOX_2_GROSS_INCOME"])
            recalc_gross = _to_decimal(rec["Gross"])
            assert abs(script_gross - recalc_gross) <= TOLERANCE, (
                f"{name}: script gross={script_gross}, recalc={recalc_gross}"
            )

    def test_eor3_individual_gross(self, script_eor3, recalc_individuals_eor3):
        script_ind = _script_individuals(script_eor3)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_ind}
        for rec in recalc_individuals_eor3:
            name = rec["Name"]
            assert name in script_by_name, f"Missing individual: {name}"
            script_gross = _to_decimal(script_by_name[name]["BOX_2_GROSS_INCOME"])
            recalc_gross = _to_decimal(rec["Gross"])
            assert abs(script_gross - recalc_gross) <= TOLERANCE, (
                f"{name}: script gross={script_gross}, recalc={recalc_gross}"
            )

    def test_eor1_loanout_gross(self, script_eor1, recalc_loanouts_eor1):
        script_lo = _script_loanouts(script_eor1)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_lo}
        for rec in recalc_loanouts_eor1:
            name = rec["CorpName"]
            assert name in script_by_name, f"Missing loan-out: {name}"
            script_gross = _to_decimal(script_by_name[name]["BOX_2_GROSS_INCOME"])
            recalc_gross = _to_decimal(rec["Gross"])
            assert abs(script_gross - recalc_gross) <= TOLERANCE, (
                f"{name}: script gross={script_gross}, recalc={recalc_gross}"
            )

    def test_eor3_loanout_gross(self, script_eor3, recalc_loanouts_eor3):
        script_lo = _script_loanouts(script_eor3)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_lo}
        for rec in recalc_loanouts_eor3:
            name = rec["CorpName"]
            assert name in script_by_name, f"Missing loan-out: {name}"
            script_gross = _to_decimal(script_by_name[name]["BOX_2_GROSS_INCOME"])
            recalc_gross = _to_decimal(rec["Gross"])
            assert abs(script_gross - recalc_gross) <= TOLERANCE, (
                f"{name}: script gross={script_gross}, recalc={recalc_gross}"
            )


@pytest.mark.form1042
class TestTaxAmounts:
    """Verify Box 7A (Federal Tax Withheld) matches independent calculation."""

    def test_eor1_individual_tax(self, script_eor1, recalc_individuals_eor1):
        script_ind = _script_individuals(script_eor1)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_ind}
        for rec in recalc_individuals_eor1:
            name = rec["Name"]
            assert name in script_by_name, f"Missing individual: {name}"
            script_tax = _to_decimal(script_by_name[name]["BOX_7A_FEDERAL_TAX_WITHHELD"])
            recalc_tax = _to_decimal(rec["Tax"])
            assert abs(script_tax - recalc_tax) <= TOLERANCE, (
                f"{name}: script tax={script_tax}, recalc={recalc_tax}"
            )

    def test_eor3_individual_tax(self, script_eor3, recalc_individuals_eor3):
        script_ind = _script_individuals(script_eor3)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_ind}
        for rec in recalc_individuals_eor3:
            name = rec["Name"]
            assert name in script_by_name, f"Missing individual: {name}"
            script_tax = _to_decimal(script_by_name[name]["BOX_7A_FEDERAL_TAX_WITHHELD"])
            recalc_tax = _to_decimal(rec["Tax"])
            assert abs(script_tax - recalc_tax) <= TOLERANCE, (
                f"{name}: script tax={script_tax}, recalc={recalc_tax}"
            )

    def test_eor1_loanout_tax(self, script_eor1, recalc_loanouts_eor1):
        script_lo = _script_loanouts(script_eor1)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_lo}
        for rec in recalc_loanouts_eor1:
            name = rec["CorpName"]
            assert name in script_by_name, f"Missing loan-out: {name}"
            script_tax = _to_decimal(script_by_name[name]["BOX_7A_FEDERAL_TAX_WITHHELD"])
            recalc_tax = _to_decimal(rec["Tax"])
            assert abs(script_tax - recalc_tax) <= TOLERANCE, (
                f"{name}: script tax={script_tax}, recalc={recalc_tax}"
            )

    def test_eor3_loanout_tax(self, script_eor3, recalc_loanouts_eor3):
        script_lo = _script_loanouts(script_eor3)
        script_by_name = {r["BOX_13A_RECIPIENT_NAME"]: r for r in script_lo}
        for rec in recalc_loanouts_eor3:
            name = rec["CorpName"]
            assert name in script_by_name, f"Missing loan-out: {name}"
            script_tax = _to_decimal(script_by_name[name]["BOX_7A_FEDERAL_TAX_WITHHELD"])
            recalc_tax = _to_decimal(rec["Tax"])
            assert abs(script_tax - recalc_tax) <= TOLERANCE, (
                f"{name}: script tax={script_tax}, recalc={recalc_tax}"
            )


@pytest.mark.form1042
class TestTaxRate:
    """Verify Box 3B tax rate is correctly derived from tax/gross."""

    def test_eor1_tax_rate(self, script_eor1):
        for rec in script_eor1:
            gross = _to_decimal(rec["BOX_2_GROSS_INCOME"])
            tax = _to_decimal(rec["BOX_7A_FEDERAL_TAX_WITHHELD"])
            rate = _to_decimal(rec["BOX_3B_TAX_RATE"])
            if gross == 0:
                continue
            expected_rate = round(abs(tax) / gross * 100, 2)
            assert abs(rate - Decimal(str(expected_rate))) <= Decimal("0.1"), (
                f"{rec['BOX_13A_RECIPIENT_NAME']}: rate={rate}, "
                f"expected={expected_rate} (tax={tax}, gross={gross})"
            )

    def test_eor3_tax_rate(self, script_eor3):
        for rec in script_eor3:
            gross = _to_decimal(rec["BOX_2_GROSS_INCOME"])
            tax = _to_decimal(rec["BOX_7A_FEDERAL_TAX_WITHHELD"])
            rate = _to_decimal(rec["BOX_3B_TAX_RATE"])
            if gross == 0:
                continue
            expected_rate = round(abs(tax) / gross * 100, 2)
            assert abs(rate - Decimal(str(expected_rate))) <= Decimal("0.1"), (
                f"{rec['BOX_13A_RECIPIENT_NAME']}: rate={rate}, "
                f"expected={expected_rate} (tax={tax}, gross={gross})"
            )


@pytest.mark.form1042
class TestNoZeroRecords:
    """No records where BOTH gross=0 AND tax=0."""

    def test_eor1_no_zero_records(self, script_eor1):
        for rec in script_eor1:
            gross = _to_decimal(rec["BOX_2_GROSS_INCOME"])
            tax = _to_decimal(rec["BOX_7A_FEDERAL_TAX_WITHHELD"])
            assert not (gross == 0 and tax == 0), (
                f"Zero record: {rec['BOX_13A_RECIPIENT_NAME']} "
                f"gross={gross}, tax={tax}"
            )

    def test_eor3_no_zero_records(self, script_eor3):
        for rec in script_eor3:
            gross = _to_decimal(rec["BOX_2_GROSS_INCOME"])
            tax = _to_decimal(rec["BOX_7A_FEDERAL_TAX_WITHHELD"])
            assert not (gross == 0 and tax == 0), (
                f"Zero record: {rec['BOX_13A_RECIPIENT_NAME']} "
                f"gross={gross}, tax={tax}"
            )


@pytest.mark.form1042
class TestNoDuplicates:
    """One 1042-S per employee (individual) or corporation (loan-out).

    Individuals: Use recalc results (which apply all business logic
    including zero-amount exclusion) to get expected name counts.
    Loan-outs: Fed_Id (Box 13E) must be unique per corporation.
    """

    def test_eor1_individual_no_extra_duplicates(
            self, script_eor1, recalc_individuals_eor1):
        """Each name appears exactly as many times as the recalc expects."""
        from collections import Counter
        expected = Counter(r["Name"] for r in recalc_individuals_eor1)
        actual = Counter(
            r["BOX_13A_RECIPIENT_NAME"] for r in _script_individuals(script_eor1))
        for name, exp_count in expected.items():
            act_count = actual.get(name, 0)
            assert act_count == exp_count, (
                f"{name}: script has {act_count}, expected {exp_count}"
            )

    def test_eor3_individual_no_extra_duplicates(
            self, script_eor3, recalc_individuals_eor3):
        """Each name appears exactly as many times as the recalc expects."""
        from collections import Counter
        expected = Counter(r["Name"] for r in recalc_individuals_eor3)
        actual = Counter(
            r["BOX_13A_RECIPIENT_NAME"] for r in _script_individuals(script_eor3))
        for name, exp_count in expected.items():
            act_count = actual.get(name, 0)
            assert act_count == exp_count, (
                f"{name}: script has {act_count}, expected {exp_count}"
            )

    def test_eor1_loanout_fed_id_unique(self, script_eor1):
        """Loan-out Fed_Id (Box 13E) must be unique per corporation."""
        loanouts = _script_loanouts(script_eor1)
        fed_ids = [r["BOX_13E_RECIPIENT_US_TIN"] for r in loanouts
                   if r.get("BOX_13E_RECIPIENT_US_TIN")]
        dupes = [f for f in fed_ids if fed_ids.count(f) > 1]
        assert len(dupes) == 0, (
            f"Duplicate loan-out Fed_Id in EOR 1: {set(dupes)}")

    def test_eor3_loanout_fed_id_unique(self, script_eor3):
        """Loan-out Fed_Id (Box 13E) must be unique per corporation."""
        loanouts = _script_loanouts(script_eor3)
        fed_ids = [r["BOX_13E_RECIPIENT_US_TIN"] for r in loanouts
                   if r.get("BOX_13E_RECIPIENT_US_TIN")]
        dupes = [f for f in fed_ids if fed_ids.count(f) > 1]
        assert len(dupes) == 0, (
            f"Duplicate loan-out Fed_Id in EOR 3: {set(dupes)}")
