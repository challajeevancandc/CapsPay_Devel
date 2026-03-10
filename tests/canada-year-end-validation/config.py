"""Configuration for Canada year-end tax form validation tests."""
import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv

# Load .env from this directory
load_dotenv(Path(__file__).parent / ".env")


@dataclass
class DBConfig:
    """SQL Server connection configuration."""
    server: str
    database: str
    schema: str
    user: str
    password: str
    driver: str = "ODBC Driver 17 for SQL Server"

    @classmethod
    def from_env(cls) -> "DBConfig":
        return cls(
            server=os.environ.get("TEST_DB_SERVER", ""),
            database=os.environ.get("TEST_DB_NAME", "CAPSPay"),
            schema=os.environ.get("TEST_DB_SCHEMA", "CapsPay"),
            user=os.environ.get("TEST_DB_USER", ""),
            password=os.environ.get("TEST_DB_PASSWORD", ""),
        )

    @property
    def connection_string(self) -> str:
        return (
            f"DRIVER={{{self.driver}}};"
            f"SERVER={self.server};"
            f"DATABASE={self.database};"
            f"UID={self.user};"
            f"PWD={self.password};"
        )


@dataclass
class ScriptParams:
    """Parameters parsed from a SQL script DECLARE block."""
    p_year: int = 2025
    p_format: str = "T4"
    p_eor_id: int = 1
    exchange_rate: float = 1.3978
    p_raw_data: int = 0


# --- Script Paths (relative to project root) ---

PROJECT_ROOT = Path(__file__).parent.parent.parent
SCRIPTS_DIR = PROJECT_ROOT / "Scripts" / "Year_End_Scripts" / "2025" / "Claude"

T4_SCRIPT = "CPY-4473 Canada T4 Script.sql"
T4A_SCRIPT = "CPY-4471 Canada T4A Script.sql"
RL1_SCRIPT = "CPY-4476 Canada RL-1 Script.sql"

# --- Test EOR ID — normalizes all scripts to the same EOR ---
# RL-1 script defaults to Eor_Id=3 while T4/T4A default to 1.
# This override ensures cross-form tests compare the same EOR.
TEST_EOR_ID = int(os.environ.get("TEST_EOR_ID", "1"))

# --- Output directory for generated .dat files ---

OUTPUT_DIR = Path(__file__).parent / "output"

# --- Constants ---

VALID_PROVINCES = [
    "AB", "BC", "MB", "NB", "NL", "NS", "NT", "NU",
    "ON", "PE", "QC", "SK", "YT",
]

PANS = {
    (1, "T4"):   "808872808RP0002",
    (1, "RL-1"): "1233568909RS0001",
    (1, "T4A"):  "808872808RP0001",
    (3, "T4"):   "808871404RP0002",
    (3, "RL-1"): "1233568941RS0001",
    (3, "T4A"):  "808871404RP0001",
}

TAX_TYPE_IDS = {
    "FIT": 13319,
    "QC_PIT": 13330,
}

# Employees with manual deductions entered without income (known data error).
# See specs/canada-year-end/manual_deductions.txt
MANUAL_DED_ONLY_EMPLOYEES = {
    1319696, 1493276, 1563856, 1617242, 1633789, 1738492, 1740881, 1751225,
    1806272, 1832839, 1858994, 1942241, 1961842, 1990540, 1992583, 1997611,
}

EXPECTED_RECORD_LENGTHS = {
    "T4": 1553,
    "T4A": 1447,
    "RL-1": 1884,
}

EXPECTED_BALANCING_LENGTHS = {
    "T4": 348,
    "T4A": 1254,
    "RL-1": 1200,
}
