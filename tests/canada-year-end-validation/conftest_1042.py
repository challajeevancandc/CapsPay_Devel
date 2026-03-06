"""Fixtures for 1042-S data export validation tests.

Runs CPY-3552 script and provides parsed output for comparison
against independent recalc queries.
"""
import pytest
import pyodbc

from config import DBConfig

SCRIPT_1042 = "CPY-3552 Generate 1042 data export.sql"
SCRIPTS_DIR_1042 = (
    __import__("pathlib").Path(__file__).resolve().parent.parent.parent
    / "Scripts" / "Year_End_Scripts" / "2025"
)


def _read_and_prepare_script(eor_id: int) -> str:
    """Read 1042 script and set EOR ID."""
    import re
    sql_path = SCRIPTS_DIR_1042 / SCRIPT_1042
    sql_text = sql_path.read_text(encoding="utf-8")
    # Override EOR
    sql_text = re.sub(
        r"(@P_Eor_Id\s+TINYINT\s*=\s*)\d+",
        rf"\g<1>{eor_id}",
        sql_text,
    )
    # Replace schema prefix
    schema = DBConfig.from_env().schema
    sql_text = sql_text.replace("CapsPay.", f"{schema}.")
    return sql_text


def _run_1042_script(eor_id: int) -> list:
    """Run 1042 script for given EOR, return list of dicts (one per row).

    The script produces multiple intermediate result sets (DROP/INSERT)
    before the final two: filename (1 col) and data rows (68 cols).
    We iterate through all result sets and find the data by column count.
    """
    sql_text = _read_and_prepare_script(eor_id)

    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    try:
        cursor = conn.cursor()
        cursor.execute(sql_text)

        # Iterate all result sets; the data result set has many columns (60+)
        data_columns = []
        data_rows = []
        while True:
            if cursor.description:
                cols = [desc[0] for desc in cursor.description]
                rows = cursor.fetchall()
                # The data result set has 60+ columns (all BOX fields)
                if len(cols) > 10:
                    data_columns = cols
                    data_rows = rows
            if not cursor.nextset():
                break

        cursor.close()
    finally:
        conn.close()

    # Parse data rows into list of dicts
    records = []
    for row in data_rows:
        rec = {}
        for i, col in enumerate(data_columns):
            rec[col] = row[i]
        records.append(rec)
    return records


@pytest.fixture(scope="session")
def script_1042_eor1():
    """Run 1042 script for EOR 1 (CAPS), return list of row dicts."""
    return _run_1042_script(eor_id=1)


@pytest.fixture(scope="session")
def script_1042_eor3():
    """Run 1042 script for EOR 3 (PAI), return list of row dicts."""
    return _run_1042_script(eor_id=3)


@pytest.fixture(scope="session")
def db_conn():
    """Provide a database connection for recalc queries."""
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)
    yield conn
    conn.close()
