# SPEC: 1042-S Data Export Fix Package

**Status:** DRAFT
**Date:** 2026-03-06
**Script:** `Scripts/Year_End_Scripts/2025/CPY-3552 Generate 1042 data export.sql`
**Jira:** CPY-3552, CPY-4523

---

## Overview

Generate IRS Form 1042-S data for Non-Resident Alien (NRA) employees and
loan-out corporations paid in the US. The script produces a data file per
EOR (CAPS=1, PAI=3) with all required 1042-S box columns.

## Employee Selection

### Current (WRONG)
```sql
AND ee.Employee_Type_Id != 2
AND (emp_master.SSN LIKE '8888%' OR emp_master.SSN LIKE '999%')
```

### Corrected
```sql
AND ee.Employee_Type_Id IN (3, 13)
```

| ID | Code | Description |
|----|------|-------------|
| 3 | NRAWV | NRA work visa — FWT @ 30%, all other taxes apply |
| 13 | NRA30 | NRA — FWT @ 30% only |

Source: `EmployeeType.java` enum.

## Changes Required

### FIX-1: Replace SSN-based selection with Employee_Type_Id (CRITICAL)

**File:** `#fake` table query (lines 4-29)

Replace the SSN LIKE pattern with `Employee_Type_Id IN (3, 13)`.
Remove `Employee_Type_Id != 2` (redundant — we filter FOR specific IDs).

### FIX-2: Remove `#fake` table and simplify (MODERATE)

The `#fake` table was used to identify fake-SSN employees for zero-tax
filtering. With Employee_Type_Id-based selection, all selected employees
are NRA by definition. Remove `#fake` table, its LEFT JOINs (lines
413-415, 493-494), and the IIF filter on lines 415 and 495.

Replace with direct filter:
```sql
WHERE emp.Gross != 0 OR t.Amount != 0
```
Per requirement: exclude only when BOTH Box 2 (Gross) = 0 AND Box 7A
(Withholding) = 0.

### FIX-3: Box 2 Gross — KEEP `Is_Taxable = 1` (NO CHANGE)

**Current (line 160):** `AND tcg.Is_Taxable = 1`

**Original requirement text:** "include both Taxable and Non-taxable wages"
**Correction:** Tax returns do not include non-taxable wages. The
`Is_Taxable = 1` filter on Tc_Timecard_Gross is correct — it excludes
non-taxable items (per diem, reimbursements, etc.). Gross already
includes Expense and Other_Pay sources which don't have this filter.

**No change needed.**

### FIX-4: Unique Form Identifier — use `@P_Pay_Year` (INFO)

**Current (lines 258-261):**
```sql
CONCAT(IIF(@P_Eor_Id = 1, '00001', '00003'), '-2025-',
       FORMAT(ROW_NUMBER()..., '0000'))
```
Year is hardcoded as `'-2025-'`.

**Note:** IRS requires 10-digit numeric, but sample file uses current
format (`00001-2025-0001`). Keep current format but replace hardcoded
year with `@P_Pay_Year`:
```sql
CONCAT(IIF(@P_Eor_Id = 1, '00001', '00003'), '-',
       CAST(@P_Pay_Year AS VARCHAR), '-',
       FORMAT(ROW_NUMBER() OVER (ORDER BY a.BOX_13A_RECIPIENT_NAME), '0000'))
```

### FIX-5: Box 13C recipient address — fix bug (BUG)

**Current (line 366, individual SELECT):**
```sql
UPPER(CONCAT(addr.Addr_Line_1,
    IIF(eor.Addr_Line_2 IS NULL, '', ' '),
    ISNULL(eor.Addr_Line_2, '')))
```
Mixes recipient `addr.Addr_Line_1` with EOR `eor.Addr_Line_2`.

**Fix:** Change `eor.Addr_Line_2` to `addr.Addr_Line_2`:
```sql
UPPER(CONCAT(addr.Addr_Line_1,
    IIF(addr.Addr_Line_2 IS NULL, '', ' '),
    ISNULL(addr.Addr_Line_2, '')))
```

### FIX-6: Use `@P_Pay_Year` in Unique Form Identifier (INFO)

**Current (line 261):** Hardcoded `'-2025-'` string.

**Fix:** Addressed by FIX-4 which uses `@P_Pay_Year`.

### FIX-7: Box 3B — calculate actual tax rate (CRITICAL)

**Current (lines 339, 425):** Hardcoded `30`.

**Requirement:** "Get calc rate from the tax liability for the FWT
non-registered tax." Generally 30% but must not be hardcoded. CAPS may
not always store the value.

**Fix:** Calculate from actual tax data:
```sql
CASE WHEN emp.Gross = 0 THEN 0
     ELSE ROUND(ABS(t.Amount) / emp.Gross * 100, 2)
END AS BOX_3B_TAX_RATE
```
This derives the effective rate from withholding / gross. When gross = 0,
rate is 0 (record would typically be excluded by FIX-10 anyway).

### FIX-8: Add test employee exclusion

**Current:** No `Last_Name != 'Test'` filter in the `#fake` query.

**Requirement:** "Remove any test employees."

**Fix:** Add `AND empm.Last_Name != 'Test'` to the employee selection
query (same pattern as RL-1 script).

### FIX-9: Combine records per Eor_Employee_Id / Corporation

**Current:** Already groups individuals by `Eor_Employee_Id` and
loan-outs by `Eor_Loan_Out_Corp_Id`. Verify this is working correctly
per the requirement to combine records for the corporation, not by
employee name.

### FIX-10: Zero-amount exclusion refinement

**Current (lines 415-416, 495-496):**
```sql
WHERE IIF(f.Eor_Employee_Id IS NOT NULL AND t.Amount = 0, 0, 1) = 1
      AND (emp.Gross != 0)
```

**Requirement:** "If Box 2 Gross = 0 AND Box 7A Withholding = 0, do not
include." (Christopher Maas example: $1000 gross, $0 tax SHOULD appear.)

**Fix:** After removing `#fake` logic:
```sql
WHERE NOT (emp.Gross = 0 AND t.Amount = 0)
```

### FIX-12: Manual deductions (Deduction_Class_Id=13) — INVESTIGATED, NOT NEEDED

**Investigated 2026-03-06:** Only 1 NRA employee has manual deductions —
`tunnssj mkylcvhmc` (test employee, Type=3, 6 deductions totaling $0.00,
no Ps_Eor_Tax rows). Would be excluded by FIX-8 (test name) and FIX-10
(zero amounts). No real NRA employees have manual deductions.

**No action needed** for current data. If manual deductions are used for
NRA FWT in the future, the script would need to also collect from
`Tc_Timecard_Deduction` WHERE `Deduction_Class_Id = 13`.

### FIX-11: Box 13E Recipient TIN — blank (not stored)

**Current (line 371):** `empm.SSN BOX_13E_RECIPIENT_US_TIN`
**Current (line 457):** `loc.Fed_Id BOX_13E_RECIPIENT_US_TIN`

**Requirement:** CAPS does not store TIN for NRA employees. Leave blank.

**Fix (individuals):** Change `empm.SSN` to `''`
**Fix (loan-outs):** Keep `loc.Fed_Id` — corporations do have Fed_Id.

## Hardcoded Values (CONFIRMED)

| Box | Column | Value | Meaning |
|-----|--------|-------|---------|
| 1 | E | '23' | Other Income |
| 3 | G | '3' | Chapter 3 indicator |
| 3B | I | Calculated | `ABS(tax) / gross * 100` — generally 30% |
| 4A | J | '15' | Not subject to Ch.4 withholding |
| 4B | K | 0 | No Ch.4 tax rate |
| 12B | W | '15' | WA Ch.3 status: Corporation |
| 13F | AP | '16' | Individual recipient |
| 13F | AP | '15' | Corporation recipient (loan-out) |
| AMENDED | | 'N' | Not amended |

## Column Mapping Reference

| Column | Box | Source |
|--------|-----|--------|
| E | 1 Income Code | Hardcode '23' |
| F | 2 Gross Income | SUM(Gross) — taxable + non-taxable, US only |
| G | 3 Chapter Indicator | Hardcode '3' |
| H | 3A Exemption Code | W8-Ben dependent — leave blank if not stored |
| I | 3B Tax Rate | Calculated: `ABS(tax) / gross * 100` |
| J | 4A Exemption Code | Hardcode '15' |
| K | 4B Tax Rate | Hardcode 0 |
| L-M | 5-6 | Leave blank |
| N | 7A Federal Tax Withheld | Tax_Type_Id 13181 amount |
| O-U | 7B-11 | Leave blank |
| V | 12A WA EIN | eor.Fed_Id |
| W | 12B WA CH3 Status | Hardcode '15' |
| X | 12C WA CH4 Status | Blank |
| Y | 12D WA Name | eor.Corp_Name |
| Z-AB | 12E-12G | Blank |
| AC-AG | 12H-12I | EOR address |
| AH | 13A Recipient Name | Employee name (individual) or Corp name (loan-out) |
| AI | 13B Country Code | Recipient country |
| AJ-AN | 13C-13D | Recipient address (most current) |
| AO | 13E Recipient US TIN | Blank — CAPS does not store TIN |
| AP | 13F Recipient CH3 Status | '16' individual, '15' corporation |
| AQ+ | 13G+ | Blank |

## File Naming

```
CastCrew_{P/T}CAPS1042s_Data_file{1/2}_{MMDDYYYYHHMM}
```
- P = Production, T = Test (based on DB name)
- File 1 = EOR 1 (CAPS), File 2 = EOR 3 (PAI)

## Tests

TBD — will follow TDD workflow after spec approval.
