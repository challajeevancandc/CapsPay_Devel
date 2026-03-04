"""Analyze the discrepancy finder output to understand patterns."""
import sys
import re
from pathlib import Path
from collections import defaultdict

OUTPUT_FILE = Path(__file__).parent.parent / "output.txt"

lines = OUTPUT_FILE.read_text().splitlines()

# Find DIAG RL1-3 data (the only non-empty diagnostic)
in_rl1_3 = False
header_line = None
data_rows = []

for i, line in enumerate(lines):
    if "DIAG RL1-3" in line and "rows affected" not in line:
        in_rl1_3 = True
        continue
    if in_rl1_3 and "rows affected" in line:
        continue
    if in_rl1_3 and line.strip().startswith("Eor_Employee_Id"):
        header_line = line
        continue
    if in_rl1_3 and "====" in line:
        in_rl1_3 = False
        continue
    if in_rl1_3 and line.strip():
        data_rows.append(line)

print(f"Total data rows parsed: {len(data_rows)}")

# Parse rows
employees = defaultdict(lambda: {"taxes": [], "total_usd": 0.0, "total_cad": 0.0})
tax_type_totals = defaultdict(lambda: {"count": 0, "total_usd": 0.0})

for row in data_rows:
    parts = row.split()
    if len(parts) < 6:
        continue
    emp_id = parts[0]
    # Find tax_type_id (a 5-digit number)
    tax_type_id = None
    tax_name_parts = []
    usd_val = None
    cad_val = None

    for j, p in enumerate(parts):
        if p.isdigit() and len(p) == 5:
            tax_type_id = int(p)
            # Everything after tax_type_id until the last 2 numbers is the tax name
            remaining = parts[j+1:]
            # Last two values are USD and CAD
            try:
                cad_val = float(remaining[-1])
                usd_val = float(remaining[-2])
                tax_name = " ".join(remaining[:-2])
            except (ValueError, IndexError):
                tax_name = "UNKNOWN"
            break

    if tax_type_id and usd_val is not None:
        employees[emp_id]["taxes"].append({
            "tax_type_id": tax_type_id,
            "tax_name": tax_name,
            "usd": usd_val,
            "cad": cad_val,
        })
        employees[emp_id]["total_usd"] += usd_val
        employees[emp_id]["total_cad"] += cad_val

        tax_type_totals[tax_type_id]["count"] += 1
        tax_type_totals[tax_type_id]["total_usd"] += usd_val
        tax_type_totals[tax_type_id]["name"] = tax_name if tax_name else ""

print(f"Unique employees affected: {len(employees)}")
print(f"Unique tax types: {len(tax_type_totals)}")

# Tax type summary
print("\n=== TAX TYPE BREAKDOWN ===")
print(f"{'Tax_Type_Id':>12} {'Count':>6} {'Total_USD':>14} {'Total_CAD':>14}  Description")
print("-" * 100)
for tid in sorted(tax_type_totals.keys()):
    info = tax_type_totals[tid]
    cad = info["total_usd"] * 1.3978
    print(f"{tid:>12} {info['count']:>6} {info['total_usd']:>14.2f} {cad:>14.2f}  {info.get('name', '')}")

grand_usd = sum(v["total_usd"] for v in employees.values())
grand_cad = grand_usd * 1.3978
print(f"\n{'GRAND TOTAL':>12} {len(data_rows):>6} {grand_usd:>14.2f} {grand_cad:>14.2f}")

# Top 10 employees by total excluded tax
print("\n=== TOP 20 EMPLOYEES BY EXCLUDED TAX (USD) ===")
sorted_emps = sorted(employees.items(), key=lambda x: -x[1]["total_usd"])
print(f"{'Emp_Id':>12} {'Num_Taxes':>10} {'Total_USD':>14} {'Total_CAD':>14}  Tax Types")
print("-" * 100)
for emp_id, info in sorted_emps[:20]:
    tax_ids = sorted(set(t["tax_type_id"] for t in info["taxes"]))
    tax_str = ", ".join(str(t) for t in tax_ids)
    print(f"{emp_id:>12} {len(info['taxes']):>10} {info['total_usd']:>14.2f} {info['total_cad']:>14.2f}  {tax_str}")

# Distribution: how many tax types per employee
from collections import Counter
tax_count_dist = Counter(len(v["taxes"]) for v in employees.values())
print("\n=== DISTRIBUTION: Tax types per employee ===")
for count in sorted(tax_count_dist.keys()):
    print(f"  {count} tax types: {tax_count_dist[count]} employees")

# Key question: are 13319 (Federal) present for ALL employees?
has_federal = sum(1 for v in employees.values()
                  if any(t["tax_type_id"] == 13319 for t in v["taxes"]))
print(f"\n=== KEY INSIGHT ===")
print(f"Employees with Federal Tax (13319): {has_federal} / {len(employees)}")
print(f"Employees WITHOUT Federal Tax: {len(employees) - has_federal}")

# Check: which tax type 13330 (QC provincial) is NOT in the list
# (it shouldn't be — our RL-1 already includes it)
has_qc = sum(1 for v in employees.values()
             if any(t["tax_type_id"] == 13330 for t in v["taxes"]))
print(f"Employees with QC Provincial Tax (13330): {has_qc} (should be 0)")
