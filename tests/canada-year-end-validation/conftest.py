"""Shared pytest fixtures for Canada year-end validation tests."""
import os
from pathlib import Path
from typing import Dict, List, Optional

import pytest
import pyodbc

from config import (
    DBConfig, ScriptParams, SCRIPTS_DIR, OUTPUT_DIR,
    MAIN_SCRIPT, T4A_STANDALONE, RL1_STANDALONE,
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

def _execute_and_parse(conn, script_name: str, output_dir: Path) -> dict:
    """Execute a SQL script, parse output, write .dat file.

    Returns dict with:
        - params: ScriptParams
        - form_type: str
        - filename: str
        - data_records: List[ParsedRecord]
        - balancing_records: List[ParsedRecord]
        - dat_path: Path to written .dat file
    """
    sql_path = SCRIPTS_DIR / script_name
    if not sql_path.exists():
        pytest.skip(f"Script not found: {sql_path}")

    result = run_script(conn, sql_path)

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
def t4_output(db_conn, output_dir) -> dict:
    """Execute main script (T4 mode) and parse output."""
    return _execute_and_parse(db_conn, MAIN_SCRIPT, output_dir)


@pytest.fixture(scope="session")
def t4a_output(db_conn, output_dir) -> dict:
    """Execute T4A standalone script and parse output."""
    return _execute_and_parse(db_conn, T4A_STANDALONE, output_dir)


@pytest.fixture(scope="session")
def rl1_output(db_conn, output_dir) -> dict:
    """Execute RL-1 standalone script and parse output."""
    return _execute_and_parse(db_conn, RL1_STANDALONE, output_dir)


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
