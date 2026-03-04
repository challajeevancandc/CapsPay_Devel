# Canadian Wages Report — T4 Tax Fix Package

**Date:** 2026-03-03
**Branch:** `feature/canada-year-end-specs`

## Problem

The Canadian Wages report SQL includes Quebec provincial tax (Tax_Type_Id 13330)
in the total tax for all employees. Per CRA rules (T4 Slip Guide, Box 22),
T4 income tax must exclude Quebec provincial tax — it belongs on RL-1 Box E only.

This caused **837 employee T4 tax mismatches** totaling **$130,331 USD** when
comparing the report output against our T4 filing scripts.

## Fix

Added a `Tax_Type_Id` column (INT) to the report's `#ABC` temp table.
Three lines changed in the SQL — one per UNION ALL segment:

1. **Gross query**: `0 AS Tax_Type_Id` (defines column, no tax type for gross)
2. **Tax query**: `tt.Tax_Type_Id` (carries the actual tax type ID per row)
3. **Manual deductions query**: `0 AS Tax_Type_Id` (no tax type for deductions)

All 25 original columns are unchanged. The new column appears as column 26.
Non-breaking for any consumer reading columns by name or positions 1-25.

Consumers can now filter T4-eligible taxes: `WHERE Tax_Type_Id != 13330`

## Verification Results

After applying the fix (V03), comparison at $0.01 tolerance:

- T4A: 0 mismatches (max delta $0.004)
- RL-1: 0 mismatches (max delta $0.004)
- T4: 0 mismatches at $0.05 tolerance; residual $0.01-$0.02 deltas are CAD/USD rounding

All 837 previously mismatched T4 employees now match. T4A and RL-1 unaffected.

## Package Contents

```
report-fix-package/
  README.md                    # This file
  REPORT_VS_SCRIPT_SPEC.md     # Full analysis spec with root cause and fix details
  .env.example                 # DB credentials template
  sql/
    V02_Original.sql           # Original report SQL (25 columns)
    V03_Fixed.sql              # Fixed report SQL (26 columns, +Tax_Type_Id)
  scripts/
    config.py                  # DB connection config (reads .env)
    sql_runner.py              # Shared SQL utilities
    run_report_sql.py          # Generate Excel from report SQL
    compare_reports.py         # Compare two Excel reports cell-by-cell
    diag_evidence_list.py      # Compare Excel report vs T4/T4A/RL-1 scripts
    diag_t4_tax_delta_verify.py # Prove T4 delta = QC provincial tax
    diag_read_excel.py         # Explore Excel report structure
    run_discrepancy_finder.py  # SQL-based discrepancy diagnostics
```

## Prerequisites

- Python 3.10+
- SQL Server access (ODBC Driver 17)
- Python packages: `pip install pyodbc pandas openpyxl python-dotenv`

## Setup

1. Copy `.env.example` to `scripts/.env`
2. Fill in your SQL Server credentials
3. Place the UAT Excel report (`UAT canada report_1.xlsx`) in this directory

## How to Run

All scripts run from the `scripts/` directory:

```bash
cd scripts
```

### 1. Generate Excel from Report SQL

```bash
# Generate from original SQL (V02)
python run_report_sql.py

# Generate from fixed SQL (V03)
python run_report_sql.py V03
```

Output: `generated_canada_report_v02.xlsx` / `generated_canada_report_v03.xlsx`
in the package root directory.

### 2. Compare Two Excel Reports

```bash
# UAT vs generated V02 (should show 0 diffs — proves V02 = UAT)
python compare_reports.py

# UAT vs generated V03 (shows only the new Tax_Type_Id column diff)
python compare_reports.py V03

# Compare any two files
python compare_reports.py file1.xlsx file2.xlsx
```

### 3. Compare Excel vs T4/T4A/RL-1 Filing Scripts

**Note:** This requires the T4/T4A/RL-1 filing scripts in the `sql/` directory.
These are not included in this package — they live in the main repo.

```bash
# Compare UAT report vs scripts (all forms, all EORs)
python diag_evidence_list.py

# Compare V03 report vs scripts
python diag_evidence_list.py --excel generated_canada_report_v03.xlsx

# Filter by form and/or EOR
python diag_evidence_list.py T4 CAPS
python diag_evidence_list.py --excel generated_canada_report_v03.xlsx T4 PAI
```

### 4. Verify T4 Tax Delta Root Cause

```bash
# Proves: T4 tax delta == QC provincial tax for all mismatched employees
python diag_t4_tax_delta_verify.py
```

### 5. Explore Excel Structure

```bash
python diag_read_excel.py
```

## Key Findings

1. **Our T4/T4A/RL-1 filing scripts are CORRECT** — they follow CRA rules
2. **The report SQL over-counted T4 tax** by including QC provincial tax (13330)
3. The fix adds `Tax_Type_Id` as a non-breaking 26th column
4. All residual deltas after the fix are $0.01-$0.02 (CAD/USD currency rounding)

See `REPORT_VS_SCRIPT_SPEC.md` for the full analysis with code evidence and
CRA business rule references.
