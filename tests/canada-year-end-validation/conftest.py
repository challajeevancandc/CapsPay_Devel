"""Shared pytest fixtures for Canada year-end validation tests."""
import os
from pathlib import Path
from typing import Dict, List, Optional

import pytest
import pyodbc

from config import (
    DBConfig, ScriptParams, SCRIPTS_DIR, OUTPUT_DIR,
    T4_SCRIPT, T4A_SCRIPT, RL1_SCRIPT, TEST_EOR_ID,
)
from dat_parser import ParsedRecord, parse_dat_output
from sql_runner import run_script


# ---------------------------------------------------------------------------
# Session-scoped fixtures (run once per test session)
# ---------------------------------------------------------------------------

@pytest.fixture(scope="session")
def db_conn():
    """Single pyodbc connection for the entire session."""
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    yield conn
    conn.close()


@pytest.fixture(scope="session")
def output_dir():
    """Ensure output directory exists for .dat files."""
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    return OUTPUT_DIR


# ---------------------------------------------------------------------------
# Script execution fixtures — each runs once per session, cached
# ---------------------------------------------------------------------------

def _execute_and_parse(script_name: str, output_dir: Path,
                       eor_id: int = None) -> dict:
    """Execute a SQL script in a fresh connection, parse output, write .dat file.

    Uses a dedicated connection per script to avoid temp table conflicts
    (scripts share temp table names like #tempTable).

    Args:
        eor_id: Override EOR ID. Defaults to TEST_EOR_ID from config.

    Returns dict with:
        - params: ScriptParams
        - form_type: str
        - filename: str
        - data_records: List[ParsedRecord]
        - balancing_records: List[ParsedRecord]
        - dat_path: Path to written .dat file
    """
    sql_path = SCRIPTS_DIR / script_name
    assert sql_path.exists(), f"Script not found: {sql_path}"

    effective_eor = eor_id if eor_id is not None else TEST_EOR_ID
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    try:
        result = run_script(conn, sql_path, override_eor_id=effective_eor)
    finally:
        conn.close()

    # Write .dat file
    dat_path = output_dir / result["filename"] if result["filename"] else None
    if dat_path and result["raw_rows"]:
        with open(dat_path, "w", encoding="utf-8") as f:
            for row in result["raw_rows"]:
                f.write(row + "\n")

    # Parse rows
    data_records, balancing_records = parse_dat_output(
        result["raw_rows"], result["form_type"]
    )

    return {
        "params": result["params"],
        "form_type": result["form_type"],
        "filename": result["filename"],
        "data_records": data_records,
        "balancing_records": balancing_records,
        "dat_path": dat_path,
    }


@pytest.fixture(scope="session")
def t4_output(output_dir) -> dict:
    """Execute T4 standalone script and parse output."""
    return _execute_and_parse(T4_SCRIPT, output_dir)


@pytest.fixture(scope="session")
def t4a_output(output_dir) -> dict:
    """Execute T4A standalone script and parse output."""
    return _execute_and_parse(T4A_SCRIPT, output_dir)


@pytest.fixture(scope="session")
def rl1_output(output_dir) -> dict:
    """Execute RL-1 standalone script and parse output."""
    return _execute_and_parse(RL1_SCRIPT, output_dir)


# ---------------------------------------------------------------------------
# Convenience fixtures for direct record access
# ---------------------------------------------------------------------------

@pytest.fixture(scope="session")
def t4_data_records(t4_output) -> List[ParsedRecord]:
    return t4_output["data_records"]


@pytest.fixture(scope="session")
def t4_balancing(t4_output) -> List[ParsedRecord]:
    return t4_output["balancing_records"]


@pytest.fixture(scope="session")
def t4a_data_records(t4a_output) -> List[ParsedRecord]:
    return t4a_output["data_records"]


@pytest.fixture(scope="session")
def t4a_balancing(t4a_output) -> List[ParsedRecord]:
    return t4a_output["balancing_records"]


@pytest.fixture(scope="session")
def rl1_data_records(rl1_output) -> List[ParsedRecord]:
    return rl1_output["data_records"]


@pytest.fixture(scope="session")
def rl1_balancing(rl1_output) -> List[ParsedRecord]:
    return rl1_output["balancing_records"]


# ---------------------------------------------------------------------------
# Recalculation fixtures (Option 2)
# ---------------------------------------------------------------------------

@pytest.fixture(scope="session")
def employee_name_map(db_conn, t4_output) -> Dict:
    """Map Eor_Employee_Id → (last_name, first_name) for T4/T4A matching."""
    from recalc_queries import get_employee_name_map
    return get_employee_name_map(db_conn, t4_output["params"].p_eor_id)


@pytest.fixture(scope="session")
def rl1_employee_name_map(db_conn, rl1_output) -> Dict:
    """Map Eor_Employee_Id → (last_name, first_name) for RL-1 matching.

    RL-1 may use a different Eor_Id than T4/T4A (e.g., Eor_Id=3 vs 1).
    """
    from recalc_queries import get_employee_name_map
    return get_employee_name_map(db_conn, rl1_output["params"].p_eor_id)


@pytest.fixture(scope="session")
def corp_name_map(db_conn, t4a_output) -> Dict:
    """Map Eor_Loan_Out_Corp_Id → UPPER(Corp_Name) for T4A per-corp matching.

    Uses Ps_Pay_Sheet.Eor_Loan_Out_Corp_Id to match the T4A SQL script.
    """
    from config import DBConfig
    schema = DBConfig.from_env().schema
    eor_id = t4a_output["params"].p_eor_id
    cursor = db_conn.cursor()
    cursor.execute(f"""
    SELECT DISTINCT ps.Eor_Loan_Out_Corp_Id, UPPER(loc.Corp_Name)
    FROM {schema}.Ps_Pay_Sheet ps
    JOIN {schema}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {schema}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {schema}.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
    WHERE ig.Eor_Id = {eor_id} AND emp.Employee_Type_Id = 2
        AND ps.Is_Deleted = 0 AND ps.Eor_Loan_Out_Corp_Id IS NOT NULL
    """)
    result = {}
    for row in cursor.fetchall():
        result[row[0]] = row[1].strip()
    cursor.close()
    return result


@pytest.fixture(scope="session")
def manual_ded_only_names(employee_name_map) -> set:
    """Set of (last_name, first_name) for employees with manual deductions
    entered without income (known data error)."""
    from config import MANUAL_DED_ONLY_EMPLOYEES
    names = set()
    for emp_id in MANUAL_DED_ONLY_EMPLOYEES:
        n = employee_name_map.get(emp_id)
        if n:
            names.add(n)
    return names


@pytest.fixture(scope="session")
def t4_recalc(db_conn, t4_output) -> Dict:
    """Run independent recalculation queries for T4."""
    from recalc_queries import run_t4_recalc
    return run_t4_recalc(db_conn, t4_output["params"])


@pytest.fixture(scope="session")
def t4a_recalc(db_conn, t4a_output) -> Dict:
    """Run independent recalculation queries for T4A."""
    from recalc_queries import run_t4a_recalc
    return run_t4a_recalc(db_conn, t4a_output["params"])


@pytest.fixture(scope="session")
def rl1_recalc(db_conn, rl1_output) -> Dict:
    """Run independent recalculation queries for RL-1."""
    from recalc_queries import run_rl1_recalc
    return run_rl1_recalc(db_conn, rl1_output["params"])
