"""Dump PM Excel values for failing cases and analyze ratios.

No DB queries — just reads the Excel and compares against known .dat output.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from pm_cases import load_pm_cases

RATE = 1.3978

def usd_to_cents(usd):
    return int(round(usd * RATE * 100))

cases = load_pm_cases()

# Known .dat values from test output (cents)
DAT_VALUES = {
    # T4 Box 22 (income_tax_deducted) — per employee per province
    ("T4", "CAMPBELL", "BC", "tax"): 22159,
    ("T4", "MALONEY", "AB", "tax"): 29520,
    ("T4", "MALONEY", "BC", "tax"): 11357,
    ("T4", "MALONEY", "ON", "tax"): 45525,
    ("T4", "MALONEY", "QC", "tax"): 8176,
    ("T4", "VAUGHN", "NS", "tax"): 20966,
    ("T4", "VAUGHN", "ON", "tax"): 76838,
    # T4A — per corp (summed from .dat records)
    ("T4A", "9TWENTYFOUR", "", "wages"): 2733462,
    ("T4A", "ARIKA FILMS", "", "wages"): 899834,
    ("T4A", "9TWENTYFOUR", "", "tax"): 0,
    ("T4A", "ARIKA FILMS", "", "tax"): 134976,
    # RL-1 Box E — per employee
    ("RL-1", "BAKER", "", "tax"): 17291,
    ("RL-1", "CARTELLONE", "", "tax"): 62960,
}

# =====================================================================
# Dump ALL PM cases grouped by form
# =====================================================================
print("=" * 80)
print("ALL PM EXCEL CASES (raw values)")
print("=" * 80)

for form in ["T4", "T4A", "RL-1"]:
    form_cases = [c for c in cases if c.form == form]
    print(f"\n--- {form} ({len(form_cases)} cases) ---")
    print(f"  {'EID':<10} {'EOR':<5} {'Last':<20} {'Prov':<6} "
          f"{'Wages USD':<14} {'Tax USD':<14} {'Wages cents':<14} {'Tax cents':<14}")
    for c in sorted(form_cases, key=lambda x: x.last_name):
        w_cents = usd_to_cents(c.wages_usd)
        t_cents = usd_to_cents(c.tax_usd) if c.tax_usd else "N/A"
        print(f"  {c.eor_employee_id:<10} {c.eor_id:<5} {c.last_name:<20} "
              f"{c.province:<6} {c.wages_usd:<14.2f} "
              f"{c.tax_usd if c.tax_usd else 'N/A':<14} "
              f"{w_cents:<14} {t_cents:<14}")

# =====================================================================
# T4A: Check if PM values are per-employee or per-corp
# =====================================================================
print("\n" + "=" * 80)
print("T4A ANALYSIS: Per-employee vs per-corp?")
print("=" * 80)

t4a = [c for c in cases if c.form == "T4A"]
# Group by last_name (which is corp name for T4A in PM's Excel)
from collections import defaultdict
by_corp = defaultdict(list)
for c in t4a:
    by_corp[c.last_name].append(c)

for corp_name, corp_cases in sorted(by_corp.items()):
    total_wages_cents = sum(usd_to_cents(c.wages_usd) for c in corp_cases)
    total_tax_cents = sum(
        usd_to_cents(c.tax_usd) for c in corp_cases if c.tax_usd)
    print(f"\n  Corp: {corp_name} ({len(corp_cases)} employees in PM Excel)")
    for c in corp_cases:
        print(f"    EID {c.eor_employee_id}: "
              f"wages={c.wages_usd:.2f} USD = {usd_to_cents(c.wages_usd)} cents, "
              f"tax={c.tax_usd} USD = "
              f"{usd_to_cents(c.tax_usd) if c.tax_usd else 'N/A'} cents")
    print(f"    PM TOTAL (sum all employees): "
          f"wages={total_wages_cents} cents, tax={total_tax_cents} cents")

    # Compare against known .dat
    dat_wages = DAT_VALUES.get(("T4A", corp_name, "", "wages"))
    dat_tax = DAT_VALUES.get(("T4A", corp_name, "", "tax"))
    if dat_wages is not None:
        print(f"    .dat value:                  wages={dat_wages} cents, "
              f"tax={dat_tax} cents")
        # Individual employee PM vs .dat
        for c in corp_cases:
            ec = usd_to_cents(c.wages_usd)
            ratio = ec / dat_wages if dat_wages else "N/A"
            print(f"    EID {c.eor_employee_id} ratio (PM/dat): "
                  f"wages={ratio:.4f}")
        # Sum of all PM employees vs .dat
        ratio_sum = total_wages_cents / dat_wages if dat_wages else "N/A"
        print(f"    SUM ratio (all PM employees / dat): {ratio_sum:.4f}")

# =====================================================================
# RL-1 ANALYSIS: Exchange rate double-application?
# =====================================================================
print("\n" + "=" * 80)
print("RL-1 BOX E ANALYSIS: Double exchange rate?")
print("=" * 80)

rl1_tax = [c for c in cases if c.form == "RL-1" and c.tax_usd is not None]
for c in sorted(rl1_tax, key=lambda x: x.last_name):
    pm_cents = usd_to_cents(c.tax_usd)
    dat_key = ("RL-1", c.last_name, "", "tax")
    dat_val = DAT_VALUES.get(dat_key)
    if dat_val is not None:
        ratio = dat_val / pm_cents if pm_cents else "N/A"
        # If PM value is already in CAD, converting again would give:
        # dat = CAD_value * RATE * 100
        # pm_cents = CAD_value * RATE * 100 (if input was really CAD)
        # But pm_cents was computed as USD * RATE * 100
        # If PM put CAD in "USD" column: pm_cents = CAD * RATE * 100
        # Actual should be: CAD * 100
        # So dat/pm = (CAD * 100) / (CAD * RATE * 100) = 1/RATE? No...
        # If dat is correct (USD * RATE * 100) and PM put CAD (not USD):
        #   pm_cents = CAD * RATE * 100 (overcounting by RATE)
        #   dat = USD * RATE * 100 = (CAD/RATE) * RATE * 100 = CAD * 100
        # Wait, that doesn't work either. Let me just print numbers.
        print(f"\n  {c.last_name}: EID={c.eor_employee_id}")
        print(f"    PM Excel tax_usd = {c.tax_usd:.2f}")
        print(f"    PM converted to cents (USD * {RATE} * 100) = {pm_cents}")
        print(f"    .dat value = {dat_val}")
        print(f"    Ratio dat/pm = {ratio:.6f}")
        print(f"    Exchange rate = {RATE}")
        print(f"    If PM value is CAD (not USD), correct cents = "
              f"{int(round(c.tax_usd * 100))}")
        print(f"    .dat / (PM_CAD_cents) = "
              f"{dat_val / int(round(c.tax_usd * 100)):.6f}"
              if int(round(c.tax_usd * 100)) != 0 else "N/A")

# =====================================================================
# T4 BOX 22 ANALYSIS: CAMPBELL BC
# =====================================================================
print("\n" + "=" * 80)
print("T4 BOX 22 ANALYSIS: CAMPBELL BC")
print("=" * 80)

campbell = [c for c in cases if c.form == "T4" and c.last_name == "CAMPBELL"
            and c.province == "BC" and c.tax_usd is not None]
for c in campbell:
    pm_cents = usd_to_cents(c.tax_usd)
    dat_val = DAT_VALUES.get(("T4", c.last_name, c.province, "tax"))
    if dat_val is not None:
        ratio = dat_val / pm_cents if pm_cents else "N/A"
        print(f"  EID={c.eor_employee_id}, Province={c.province}")
        print(f"  PM Excel tax_usd = {c.tax_usd:.2f}")
        print(f"  PM converted (USD * {RATE} * 100) = {pm_cents}")
        print(f"  .dat value = {dat_val}")
        print(f"  Ratio dat/pm = {ratio:.6f}")
        print(f"  Ratio = {ratio:.2f}x")

print("\nDone.")
