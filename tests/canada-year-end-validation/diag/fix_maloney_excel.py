"""Fix MALONEY T4 tax values in PM Excel to match confirmed .dat output.

The .dat values (CAD cents) are correct. Back-calculates USD tax values
that produce the correct CAD cents via: int(round(usd * rate * 100)).
"""
import sys
from pathlib import Path

_PARENT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_PARENT))

from dotenv import load_dotenv
load_dotenv(_PARENT / ".env")

import openpyxl
from config import ScriptParams

EXCEL_PATH = _PARENT / "Canada YE Test Cases.xlsx"
SHEET_NAME = "Test Cases Sent to Roman"
RATE = ScriptParams().exchange_rate  # 1.3978

# Confirmed correct .dat values (CAD cents)
CORRECT_DAT = {
    "AB": 29520,
    "BC": 11357,
    "ON": 45525,
    "QC": 8176,
}


def usd_to_cents(usd, rate):
    return int(round(usd * rate * 100))


def find_usd_for_cents(target_cents, rate):
    """Find USD value that produces target CAD cents."""
    # Start from approximate, then search nearby
    approx = target_cents / (rate * 100)
    # Check a range around the approximate value
    best = approx
    for delta in [i * 0.001 for i in range(-100, 101)]:
        candidate = round(approx + delta, 2)
        if usd_to_cents(candidate, rate) == target_cents:
            best = candidate
            break
    return best


def main():
    wb = openpyxl.load_workbook(EXCEL_PATH)
    ws = wb[SHEET_NAME]

    print(f"Exchange rate: {RATE}")
    print(f"Excel: {EXCEL_PATH}")
    print()

    updated = 0
    for row in ws.iter_rows(min_row=2):
        last_name = str(row[2].value or "").strip()
        form = str(row[4].value or "").strip()
        prov = str(row[5].value or "").strip()

        if last_name != "MALONEY" or form != "T4":
            continue

        if prov not in CORRECT_DAT:
            continue

        old_usd = row[7].value  # Column H (0-indexed: 7)
        old_cents = usd_to_cents(float(old_usd), RATE) if old_usd else 0
        target_cents = CORRECT_DAT[prov]
        new_usd = find_usd_for_cents(target_cents, RATE)
        new_cents = usd_to_cents(new_usd, RATE)

        print(f"MALONEY {prov}:")
        print(f"  Old: USD={old_usd} -> {old_cents} cents")
        print(f"  New: USD={new_usd} -> {new_cents} cents "
              f"(target={target_cents})")

        if new_cents != target_cents:
            print(f"  WARNING: could not find exact USD match!")
        else:
            row[7].value = new_usd
            updated += 1

    if updated > 0:
        wb.save(EXCEL_PATH)
        print(f"\nSaved {updated} updates to Excel.")
    else:
        print("\nNo updates made.")
    wb.close()


if __name__ == "__main__":
    main()
