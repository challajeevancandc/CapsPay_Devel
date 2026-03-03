"""Read PM-compiled accuracy test cases from Excel at runtime.

The Excel file (Canada YE Test Cases.xlsx) contains expected values in USD
for T4, T4A, and RL-1 forms. Values must be converted to CAD cents using
the script's exchange rate before comparison.
"""
from dataclasses import dataclass
from pathlib import Path
from typing import List, Optional

import openpyxl

EXCEL_PATH = Path(__file__).parent / "Canada YE Test Cases.xlsx"
SHEET_NAME = "Test Cases Sent to Roman"


@dataclass
class PMTestCase:
    """Single PM test case row."""

    eor_employee_id: int
    eor_id: int
    last_name: str
    first_name: str
    form: str
    province: str
    wages_usd: float
    tax_usd: Optional[float]


def _clean(val) -> str:
    """Strip whitespace from a cell value, return empty string if None."""
    if val is None:
        return ""
    return str(val).strip()


def _to_float(val) -> Optional[float]:
    """Convert cell value to float, return None if blank/None."""
    if val is None:
        return None
    return float(val)


def load_pm_cases() -> List[PMTestCase]:
    """Read Excel file, return deduplicated list of PMTestCase.

    Layout: A=EmpId, B=Eor_Id, C=Last, D=First, E=Form, F=Province,
            G=Wages, H=T4/RL-1 Tax, I=T4A Tax.
    Deduplicates by (last_name, first_name, form, province).
    """
    if not EXCEL_PATH.exists():
        return []
    wb = openpyxl.load_workbook(EXCEL_PATH, data_only=True)
    ws = wb[SHEET_NAME]
    cases: List[PMTestCase] = []
    seen = set()
    for row in ws.iter_rows(min_row=2, values_only=True):
        eid_raw, eor_raw, last, first, form, prov, wages, tax_g, tax_h = row[:9]
        if eid_raw is None:
            continue
        form_clean = _clean(form)
        last_clean = _clean(last)
        first_clean = _clean(first)
        prov_clean = _clean(prov)
        dedup_key = (last_clean, first_clean, form_clean, prov_clean)
        if dedup_key in seen:
            continue
        seen.add(dedup_key)
        tax_usd = _to_float(tax_h) if form_clean == "T4A" else _to_float(tax_g)
        cases.append(PMTestCase(
            eor_employee_id=int(eid_raw),
            eor_id=int(eor_raw),
            last_name=last_clean,
            first_name=first_clean,
            form=form_clean,
            province=prov_clean,
            wages_usd=float(wages),
            tax_usd=tax_usd,
        ))
    wb.close()
    return cases


def t4_cases(eor_id: Optional[int] = None) -> List[PMTestCase]:
    """Return T4 test cases, optionally filtered by EOR."""
    cases = [c for c in load_pm_cases() if c.form == "T4"]
    if eor_id is not None:
        cases = [c for c in cases if c.eor_id == eor_id]
    return cases


def t4a_cases(eor_id: Optional[int] = None) -> List[PMTestCase]:
    """Return T4A test cases, optionally filtered by EOR."""
    cases = [c for c in load_pm_cases() if c.form == "T4A"]
    if eor_id is not None:
        cases = [c for c in cases if c.eor_id == eor_id]
    return cases


def rl1_cases(eor_id: Optional[int] = None) -> List[PMTestCase]:
    """Return RL-1 test cases, optionally filtered by EOR."""
    cases = [c for c in load_pm_cases() if c.form == "RL-1"]
    if eor_id is not None:
        cases = [c for c in cases if c.eor_id == eor_id]
    return cases
