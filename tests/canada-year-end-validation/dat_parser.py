"""Parse FMO23-compliant .dat file records into structured data."""
from dataclasses import dataclass, field
from decimal import Decimal
from typing import Dict, List, Optional, Tuple


@dataclass(frozen=True)
class FieldDef:
    """Definition of a single field in an FMO23 record."""
    name: str
    start: int      # 1-based position
    length: int
    fmt: str         # "N" (numeric zero-padded) or "A/N" (alphanumeric space-padded)
    box: str = ""    # CRA/RQ box number if applicable


def extract_field(line: str, start_1based: int, length: int) -> str:
    """Extract a field from a fixed-width line using 1-based position."""
    idx = start_1based - 1
    return line[idx: idx + length]


def parse_dollars(raw: str) -> Decimal:
    """Convert zero-padded cents string to Decimal dollars.

    Example: '0000012345' -> Decimal('123.45')
    """
    raw = raw.strip()
    if not raw or not raw.isdigit():
        return Decimal("0.00")
    return Decimal(raw) / Decimal("100")


@dataclass
class ParsedRecord:
    """A single parsed .dat record with field access."""
    raw_line: str
    record_type: str        # "1" (detail) or "3" (balancing)
    form_type: str          # "T4", "T4A", "RL-1"
    fields: Dict[str, str] = field(default_factory=dict)

    @property
    def record_length(self) -> int:
        return len(self.raw_line)

    def get_dollars(self, field_name: str) -> Decimal:
        """Get a dollar value (2 implied decimal places)."""
        raw = self.fields.get(field_name, "0")
        return parse_dollars(raw)

    def get_text(self, field_name: str) -> str:
        """Get a trimmed text value."""
        return self.fields.get(field_name, "").strip()

    def get_raw(self, field_name: str) -> str:
        """Get raw (untrimmed) value for padding validation."""
        return self.fields.get(field_name, "")


def _detect_form_type_from_line(line: str) -> str:
    """Detect form type from position 801-805 (detail) or 2-6 (balancing)."""
    record_type = line[0:1]
    if record_type == "3":
        # Balancing record: form type at pos 2-6
        return line[1:6].strip()
    # Detail record: form type at pos 801-805
    if len(line) > 805:
        return line[800:805].strip()
    return "UNKNOWN"


def _get_field_defs(form_type: str, is_balancing: bool):
    """Get the appropriate field definitions for a form type."""
    # Import here to avoid circular imports
    from field_defs_common import COMMON_FIELDS
    from field_defs_t4 import T4_FIELDS, T4_BAL_FIELDS
    from field_defs_t4a import T4A_FIELDS, T4A_BAL_FIELDS
    from field_defs_rl1 import RL1_FIELDS, RL1_BAL_FIELDS

    if is_balancing:
        return {
            "T4": T4_BAL_FIELDS,
            "T4A": T4A_BAL_FIELDS,
            "RL-1": RL1_BAL_FIELDS,
        }.get(form_type, [])

    form_specific = {
        "T4": T4_FIELDS,
        "T4A": T4A_FIELDS,
        "RL-1": RL1_FIELDS,
    }.get(form_type, [])

    return COMMON_FIELDS + form_specific


def parse_record(line: str, form_type: Optional[str] = None) -> ParsedRecord:
    """Parse a single fixed-width line into a ParsedRecord."""
    if not line:
        return ParsedRecord(raw_line=line, record_type="?", form_type="UNKNOWN")

    record_type = line[0:1]
    is_balancing = record_type == "3"

    if form_type is None:
        form_type = _detect_form_type_from_line(line)

    field_defs = _get_field_defs(form_type, is_balancing)
    fields = {}
    for fd in field_defs:
        if fd.start - 1 + fd.length <= len(line):
            fields[fd.name] = extract_field(line, fd.start, fd.length)

    return ParsedRecord(
        raw_line=line,
        record_type=record_type,
        form_type=form_type,
        fields=fields,
    )


def parse_dat_output(
    rows: List[str], form_type: str
) -> Tuple[List[ParsedRecord], List[ParsedRecord]]:
    """Parse all rows from script output.

    Returns (data_records, balancing_records).
    """
    data_records = []
    balancing_records = []

    for row in rows:
        if not row:
            continue
        record = parse_record(row, form_type)
        if record.record_type == "3":
            balancing_records.append(record)
        else:
            data_records.append(record)

    return data_records, balancing_records
