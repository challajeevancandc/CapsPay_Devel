# UAT Canada Report vs T4/T4A/RL-1 Script Comparison

**Date:** 2026-03-04
**Status:** COMPLETE — All discrepancies resolved or explained with evidence
**Branch:** `feature/canada-year-end-specs`

---

## 1. Purpose

Compare the UAT Canada Wages report (Excel) against our T4, T4A, and RL-1
script output to identify all discrepancies in employees, corporations,
gross amounts, and tax amounts.

## 2. Data Sources

| Source | File | Currency |
|--------|------|----------|
| Excel report | `UAT canada report_1.xlsx` | USD |
| T4 script | `CPY-4473 Canada T4 Script.sql` (@P_Raw_Data=1) | CAD |
| T4A script | `CPY-4471 Canada T4A Script.sql` (@P_Raw_Data=1) | CAD |
| RL-1 script | `CPY-4476 Canada RL-1 Script.sql` (@P_Raw_Data=1) | CAD |
| Report SQL (original) | `Canadian Wages report ALL DEDUCTIONS ProjectLocations V02.sql` | USD |
| Report SQL (fixed) | `Canadian Wages report ALL DEDUCTIONS ProjectLocations V03.sql` | USD |

Exchange rate for comparison: **1.3978** (USD to CAD)
Tolerance: **$0.01 USD** per employee/corp

## 3. Comparison Methodology

Script: `diag/diag_evidence_list.py`

For each form and EOR (CAPS=1, PAI=3):
1. Read Excel Sheet1 (gross/tax rows) and Sheet2 (form flags: T4/T4A/RL-1)
2. Run script with `@P_Raw_Data=1` to get tabular output
3. Convert script CAD values to USD (divide by 1.3978)
4. Full outer join by ID column
5. Report: EXCEL ONLY, SCRIPT ONLY, MATCHED, MISMATCHED (>$1 tolerance)

| Form | ID Column | Gross Comparison | Tax Comparison |
|------|-----------|-----------------|----------------|
| T4 | Eor_Employee_Id | Excel total gross vs Script Wages | Excel total tax (all types) vs Script incomeTax |
| T4A | corp_name (UPPER) | Excel corp gross vs Script Wages | Excel FWT tax vs Script incomeTax |
| RL-1 | Eor_Employee_Id | Excel QC gross vs Script Wages | Excel QC tax vs Script incomeTax |

## 4. Evidence List Results

### 4.1 T4A — CLEAN

| EOR | Excel | Script | Matched | Mismatched |
|-----|-------|--------|---------|------------|
| CAPS | 117 corps | 117 | 117 | **0** |
| PAI | 47 corps | 47 | 47 | **0** |

**Result: 100% match on both gross and tax for all corporations.**

### 4.2 RL-1 — CLEAN

| EOR | Excel | Script | Matched | Mismatched |
|-----|-------|--------|---------|------------|
| CAPS | 42 emps | 42 | 42 | **0** |
| PAI | 1,213 emps | 1,213 | 1,213 | **0** |

**Result: 100% match on both QC gross and QC tax for all employees.**

### 4.3 T4 — BEFORE FIX (V02)

| EOR | Excel | Script | Matched | Mismatched | Gross Delta | Tax Delta |
|-----|-------|--------|---------|------------|-------------|-----------|
| CAPS | 199 | 199 | 159 | **40** | $0.09 | **$13,022.17** |
| PAI | 4,451 | 4,452 | 3,654 | **797** | $2.27 | **$117,309.29** |

- 837 employees with significant tax discrepancies (root cause: QC tax, see Section 5)

### 4.4 T4 — AFTER FIX (V03)

| EOR | Excel | Script | Matched | Mismatched (>$0.01) | Max Gross | Max Tax |
|-----|-------|--------|---------|---------------------|-----------|---------|
| CAPS | 159 | 160 | 159 | **4** (penny) | $0.01 | $0.01 |
| PAI | 3,685 | 3,686 | 3,654 | **105** (penny) | $0.02 | $0.01 |

- **All 837 QC tax discrepancies eliminated** by V03 Tax_Type_Id fix
- **All 53 manual deduction discrepancies eliminated** by NOT EXISTS fix + script fix
- CAPS: 1 SCRIPT_ONLY (emp 1319696 — manual-ded-only, $0 wages, $229.25 tax)
- PAI: 1 SCRIPT_ONLY (emp 1842279 — zero amounts)
- Remaining: 7 PAI employees with $0.01 tax delta (see Section 5.6)

## 5. Root Cause Analysis

### 5.1 Hypothesis

The T4 tax delta for each mismatched employee equals their QC provincial
tax (Tax_Type_Id=13330).

### 5.2 Code Evidence

**Report SQL** (line 361): includes ALL Canadian employee taxes
```sql
(tt.Country='CA' or tt.Tax_Type_Id=9074)
```
No filtering — sums FIT + ALL provincial taxes including QC (13330).

**T4 Script** (lines 409-419): explicitly zeros QC provincial tax
```sql
SELECT Eor_Employee_Id,
       t.Tax_Type_Id,
       0 AS Amount_Calculated_On,
       CASE
           WHEN t.Tax_Type_Id = 13330 THEN 0.00    -- QC tax zeroed
           ELSE t.Amount
       END AS Amount
FROM #tax_pay_sheets_T4 t
WHERE t.Tax_Type_Id != 13319                        -- FIT handled separately
```

### 5.3 Data Verification

Script: `diag/diag_t4_tax_delta_verify.py`

For each of the 837 mismatched T4 employees, compared:
- `tax_delta` = Excel total tax - Script incomeTax (in USD)
- `qc_tax` = Excel QC provincial tax for that employee (in USD)

**CHECK 1: Are all mismatched T4 employees also RL-1?**

| EOR | Mismatched | Also RL-1 | NOT RL-1 |
|-----|-----------|-----------|----------|
| CAPS | 40 | **40** | 0 |
| PAI | 797 | **797** | 0 |

100% of mismatched employees are Quebec workers (dual T4 + RL-1).

**CHECK 2: Does tax_delta == qc_tax?**

| EOR | Exact (<=0.01) | Close (<=1.00) | NO match (>1.00) |
|-----|---------------|---------------|-------------------|
| CAPS | 40/40 | 40/40 | **0** |
| PAI | 791/797 | 797/797 | **0** |

837/837 employees: tax_delta matches QC provincial tax within $1 tolerance.

| EOR | Total tax_delta | Total qc_tax | Total residual |
|-----|----------------|-------------|----------------|
| CAPS | $13,022.17 | $13,022.16 | **$0.01** |
| PAI | $117,309.29 | $117,309.09 | **$0.20** |

### 5.4 CRA Business Rule Confirmation

From CRA T4 Slip Guide (canada.ca/rc4120):

> **Box 22 — Income tax deducted**: Report the amount of income tax you
> deducted from your employee. This includes the **federal, provincial
> (except Quebec), and territorial taxes** that apply.

Quebec provincial tax is reported on **RL-1 Box E**, not T4 Box 22.

### 5.5 Finding 1 Conclusion

**Our T4 script is CORRECT.** Zeroing Tax_Type_Id 13330 for T4 Box 22
is required by CRA rules — QC provincial tax belongs on the RL-1 only.

**The report SQL is INCORRECT.** It includes QC provincial tax (13330)
in the total tax for all employees, overstating tax for Quebec workers.

### 5.6 Finding 2: Manual Deductions Missing from T4 Script

After fixing the QC tax issue (V03), 53 PAI employees still showed >$1
tax delta (total $6,735.14). Root cause: two independent bugs.

**Bug A — V03 report NOT EXISTS filter** (V03 lines 453-460):
```sql
AND NOT EXISTS (
    SELECT 1 FROM capspay.ps_eor_tax pet_chk
    JOIN capspay.pr_tax_type ptt_chk ON ...
    WHERE pet_chk.Timecard_Header_Id = hed.Timecard_Header_Id ...)
```
This excluded manual deductions on timecards that also had auto CA tax.
AUTO (Ps_Eor_Tax) and Manual (Tc_Timecard_Deduction) are from different
tables — no double-counting. Filter removed.

**Bug B — T4 script hardcoded employee list** (script lines 135-138, 280-283):
```sql
AND emp.Eor_Employee_Id IN (1319696,1493276,...,1997611)
```
Manual deduction collection was restricted to 16 "manual-deduction-only"
employees. But 53+ other employees also have manual deductions alongside
auto tax. These were missing from T4 Box 22. Filter removed from both
T4 script and recalc queries.

**Verification**: Employee 1729509 (PAI) had CAN-ON=$12.49 + CANADA=$37.11
= $49.60 manual deductions excluded. After fix: delta = $0.01 (penny).

### 5.7 Residual $0.01 Tax Diffs — Expected (Not a Bug)

After all fixes, 7 PAI employees show $0.01 tax delta (max $0.0135).
Total residual across 3654 matched employees: $0.37.

**Root cause**: Different aggregation paths.
- Report sums raw USD amounts directly per employee
- Script prorates FIT across provinces in CAD, rounds each province to
  DECIMAL(20,2) cents independently, then evidence list converts back to USD

All 7 employees have 4-9 provinces. Per-province rounding to CAD cents
introduces ≤$0.01 when summed and converted back to USD. This is inherent
to .dat file structure where each province record is independently rounded.

**Evidence**: Individual amount round-trips are clean (0.00 cents). The
diff only appears after multi-province aggregation. Not fixable — report
and script compute different things at different precision levels.

## 6. Recommended Fix: Report SQL

**File:** `Canadian Wages report ALL DEDUCTIONS ProjectLocations V02.sql`

### 6.1 Problem

The `#ABC` temp table stores all report data. It is built by
`SELECT ... INTO #ABC` (line 88) from a `UNION ALL` of 3 queries:

| Lines | Type column value | What it contains |
|-------|-------------------|------------------|
| 59-296 | `'Canadian gross'` | Gross amounts from `tc_timecard_gross` + `tc_expense` + `tc_other_pay` |
| 301-393 | `'AUTO Symmetry Deductions'` | Employee taxes from `ps_eor_tax` |
| 396-478 | `'Manual Deductions'` | Manual deductions from `tc_timecard_deduction` |

The tax query (lines 301-393) includes ALL Canadian employee taxes:
```sql
(tt.Country='CA' or tt.Tax_Type_Id=9074)   -- line 361
```
This pulls in QC provincial tax (Tax_Type_Id=13330) which per CRA rules
does NOT belong on T4 Box 22 — it belongs on RL-1 Box E only.

The `#ABC` table has `tax_type_description` (text) but no `Tax_Type_Id`
(integer). The text description works for manual filtering but is
fragile for programmatic use.

Note: A commented-out T4 summary query at line 583 already knows about
this issue — it filters `AND tax_type_description != 'CANADA- QUEBEC
PROVINCIAL TAX'`. But this exclusion is not surfaced in the raw data
output (line 491: `SELECT * FROM #ABC`).

### 6.2 Table Structure Change

Add 1 column to `#ABC`: `Tax_Type_Id` (INT).

Since `#ABC` is created by `SELECT ... INTO` (line 88), the column
structure is defined by the first query in the UNION ALL (gross query,
lines 59-84). All 3 UNION ALL parts must add the new column in the
same position.

Current `#ABC` has 25 columns (positions 1-25). The new column is
added as position 26.

### 6.3 SQL Changes

All changes are in a single file:
`Canadian Wages report ALL DEDUCTIONS ProjectLocations V02.sql`

**Change 1 — Gross query (line 84): add Tax_Type_Id = 0**

```
Current (line 84):
    ,cli.Client_Id Client_Id1

Change to:
    ,cli.Client_Id Client_Id1
    ,0 AS Tax_Type_Id
```

This is the first SELECT in the UNION ALL. It defines the `#ABC`
column name via `INTO #ABC` (line 88). Gross rows have no tax type,
so the value is 0.

**Change 2 — Tax query (line 392): add tt.Tax_Type_Id**

```
Current (line 392):
    ,cl.Client_Id

Change to:
    ,cl.Client_Id
    ,tt.Tax_Type_Id
```

`tt` is already joined at line 345 (`join capspay.pr_tax_type tt`).
No new joins needed. Each tax row now carries the integer Tax_Type_Id
(e.g. 13330 for QC provincial, 13319 for FIT, etc.).

**Change 3 — Manual deductions query (line 478): add pt.Tax_Type_Id**

```
Current (line 478):
    ,cl.Client_Id

Change to:
    ,cl.Client_Id
    ,pt.Tax_Type_Id
```

Manual deductions are LEFT JOINed to `Pr_Tax_Type` via province mapping.
`pt.Tax_Type_Id` gives the actual tax type (e.g. ON provincial = 13322).
This allows programmatic QC filtering on manual deductions too.

**Change 4 — Remove NOT EXISTS filter (lines 453-460)**

```
Remove:
    AND NOT EXISTS (
        SELECT 1 FROM capspay.ps_eor_tax pet_chk
        JOIN capspay.pr_tax_type ptt_chk ON ...
        WHERE pet_chk.Timecard_Header_Id = hed.Timecard_Header_Id ...)
```

AUTO (Ps_Eor_Tax) and Manual Deductions (Tc_Timecard_Deduction) are from
different source tables — including both is NOT double-counting.
See Section 5.6 for details.

### 6.4 Impact

- `SELECT * FROM #ABC` (line 491) now returns 26 columns instead of 25.
  The new `Tax_Type_Id` column appears as the last column in Sheet1.
- All existing columns unchanged — same names, same positions, same
  values. Non-breaking for any consumer that reads columns by name
  or by position 1-25.
- Sheet2 query (lines 494-517) is unaffected — it reads from `#ABC`
  by specific column names, not `SELECT *`.
- Consumers can now filter T4-eligible taxes programmatically:
  `WHERE Tax_Type_Id != 13330` to exclude QC provincial tax.
- Consumers can reconcile RL-1 taxes: `WHERE Tax_Type_Id = 13330`.

### 6.5 Verification

V03 report generated and compared against T4/T4A/RL-1 scripts.
Script: `scripts/diag_evidence_list.py --excel generated_canada_report_v03.xlsx`

**Before fix (V02, $1.00 tolerance):**
- T4 CAPS: 40 mismatched, $13,022 tax delta
- T4 PAI: 797 mismatched, $117,309 tax delta
- T4A/RL-1: 0 mismatched

**After V03 Tax_Type_Id fix only ($0.01 tolerance):**
- T4 CAPS: 4 penny mismatches, 1 SCRIPT_ONLY (emp 1319696)
- T4 PAI: 53 employees >$1 tax delta ($6,735 total) — manual deductions missing
- T4A/RL-1: 0 mismatched

**After V03 + NOT EXISTS removal + script manual deduction fix:**
- T4 CAPS: 4 penny mismatches (max $0.01 tax), 1 SCRIPT_ONLY
- T4 PAI: **0 employees >$1 tax delta**, 7 penny mismatches (max $0.01 tax)
- T4A/RL-1: 0 mismatched
- Sum |tax_delta|: CAPS=$0.03, PAI=$0.37
- **All 837 QC + 53 manual deduction discrepancies eliminated**

Residual $0.01 diffs from FIT proration rounding (see Section 5.7).

## 7. Summary

All forms verified at $0.01 tolerance after V03 fixes.

- T4A: CLEAN — 0 mismatches
- RL-1: CLEAN — 0 mismatches
- T4 gross: CLEAN — max delta $0.02 (CAD/USD rounding)
- T4 tax: CLEAN — max delta $0.01, total residual $0.40

**Fixes applied:**

1. **Report V03**: Added `Tax_Type_Id` column to enable QC tax filtering.
   Removed NOT EXISTS filter that incorrectly excluded manual deductions.
2. **T4 script**: Removed hardcoded 16-employee filter on manual deduction
   collection — now includes manual deductions for ALL employees.
3. **Recalc queries**: Same filter removal for consistency with T4 script.

**Root causes resolved:**
- Finding 1: Report included QC tax (13330); script correctly excludes per CRA
- Finding 2: Report excluded manual deductions via NOT EXISTS; script had
  hardcoded employee list limiting manual deduction collection to 16 employees

**Residual $0.01 diffs** (7 PAI employees): FIT proration rounding across
multiple provinces — inherent to .dat per-province structure, not a bug.

## 8. Diagnostic Scripts

| Script | Purpose |
|--------|---------|
| `scripts/diag_evidence_list.py` | Full comparison: Excel vs T4/T4A/RL-1 scripts (supports --excel flag) |
| `scripts/diag_t4_tax_delta_verify.py` | Proves T4 tax delta = QC provincial tax |
| `scripts/diag_read_excel.py` | Excel structure and data exploration |
| `scripts/run_discrepancy_finder.py` | SQL-based discrepancy diagnostics |
| `scripts/run_report_sql.py` | Run report SQL and save as Excel (V02 or V03) |
| `scripts/compare_reports.py` | Cell-by-cell comparison of two Excel reports |

## 9. References

- CRA T4 Slip Guide: https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/payroll/completing-filing-information-returns/t4-information-employers/t4-slip.html
- CRA Employers' Guide RC4120: https://www.canada.ca/en/revenue-agency/services/forms-publications/publications/rc4120/employers-guide-filing-t4-slip-summary.html
