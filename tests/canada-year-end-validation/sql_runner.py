"""Execute SQL scripts against SQL Server and capture result sets."""
import re
from pathlib import Path
from typing import List, Tuple, Any, Optional

from config import ScriptParams, DBConfig


def parse_declare_block(sql_text: str) -> ScriptParams:
    """Parse DECLARE block from a .sql file to extract parameters.

    Handles both the main script (has @P_format) and standalone scripts (no @P_format).
    """
    params = ScriptParams()

    m = re.search(r"@P_Year\s+INT\s*=\s*(\d+)", sql_text)
    if m:
        params.p_year = int(m.group(1))

    m = re.search(r"@P_format\s+VARCHAR\(\d+\)\s*=\s*'([^']+)'", sql_text)
    if m:
        params.p_format = m.group(1)

    m = re.search(r"@P_Eor_Id\s+INT\s*=\s*(\d+)", sql_text)
    if m:
        params.p_eor_id = int(m.group(1))

    m = re.search(
        r"@Us_To_CA_exchange_rate\s+DECIMAL\(\d+,\s*\d+\)\s*=\s*([\d.]+)",
        sql_text,
    )
    if m:
        params.exchange_rate = float(m.group(1))

    m = re.search(r"@P_Raw_Data\s+BIT\s*=\s*(\d+)", sql_text)
    if m:
        params.p_raw_data = int(m.group(1))

    return params


def detect_form_type(sql_path: Path, params: ScriptParams) -> str:
    """Determine the form type based on script filename or DECLARE params.

    Standalone scripts are identified by filename; main script uses @P_format.
    """
    name_lower = sql_path.name.lower()
    if "t4a" in name_lower:
        return "T4A"
    if "rl-1" in name_lower or "rl1" in name_lower:
        return "RL-1"
    # Main script: use @P_format
    return params.p_format


def read_script(sql_path: Path) -> str:
    """Read a SQL script file."""
    return sql_path.read_text(encoding="utf-8")


def ensure_raw_data_off(sql_text: str) -> str:
    """Ensure @P_Raw_Data is set to 0 to get .dat formatted output."""
    return re.sub(
        r"(@P_Raw_Data\s+BIT\s*=\s*)\d+",
        r"\g<1>0",
        sql_text,
    )


def ensure_eor_id(sql_text: str, eor_id: int) -> str:
    """Override @P_Eor_Id in DECLARE block to the given value."""
    return re.sub(
        r"(@P_Eor_Id\s+INT\s*=\s*)\d+",
        rf"\g<1>{eor_id}",
        sql_text,
    )


def replace_schema_prefix(sql_text: str) -> str:
    """Replace hardcoded 'CapsPay.' schema prefix with TEST_DB_SCHEMA from .env."""
    schema = DBConfig.from_env().schema
    return sql_text.replace("CapsPay.", f"{schema}.")



def execute_sql(conn, sql_text: str) -> List[List[Tuple]]:
    """Execute SQL text and capture all result sets.

    Returns a list of result sets; each result set is a list of row tuples.
    Uses cursor.nextset() to iterate through multiple result sets.
    """
    cursor = conn.cursor()
    cursor.execute(sql_text)

    result_sets = []
    while True:
        try:
            rows = cursor.fetchall()
            result_sets.append([tuple(row) for row in rows])
        except Exception:
            # No result set available (e.g., after SET NOCOUNT ON statements)
            pass

        if not cursor.nextset():
            break

    cursor.close()
    return result_sets


def run_script(conn, sql_path: Path, override_eor_id: int = None) -> dict:
    """Execute a script and return structured results.

    Args:
        override_eor_id: If set, override the script's @P_Eor_Id to this value.
            Used to normalize all scripts to the same EOR for cross-form testing.

    Returns dict with:
        - 'params': ScriptParams parsed from DECLARE block
        - 'form_type': detected form type
        - 'filename': suggested .dat filename (from 1st result set)
        - 'raw_rows': list of raw fixed-width strings (from 2nd result set)
    """
    sql_text = read_script(sql_path)
    params = parse_declare_block(sql_text)
    form_type = detect_form_type(sql_path, params)

    # Ensure we get .dat output, not raw data
    sql_text = ensure_raw_data_off(sql_text)

    # Normalize EOR across all scripts for cross-form consistency
    if override_eor_id is not None:
        sql_text = ensure_eor_id(sql_text, override_eor_id)
        params.p_eor_id = override_eor_id

    # Replace hardcoded CapsPay. schema prefix with TEST_DB_SCHEMA from .env
    sql_text = replace_schema_prefix(sql_text)

    result_sets = execute_sql(conn, sql_text)

    # Result set 0: filename (single row, single column)
    filename = ""
    if result_sets and result_sets[0]:
        filename = str(result_sets[0][0][0])

    # Result set 1: data rows + balancing record (each row is one CONCAT string)
    raw_rows = []
    if len(result_sets) > 1:
        for row in result_sets[1]:
            raw_rows.append(str(row[0]))

    return {
        "params": params,
        "form_type": form_type,
        "filename": filename,
        "raw_rows": raw_rows,
    }
