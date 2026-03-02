11# Canada Year-End Script Findings (v5)

Independent test suite validation results from comparing script `.dat` output
against independent recalculation based on **CRA/Revenu Quebec business rules**.

**Test run**: 142 passed, 7 failed (zero skipped, zero xfail)
**Recalc basis**: CRA-required business logic — NOT reverse-engineered from scripts
**Tolerance**: Zero. Every cent difference is reported.

**Fixed by developer**:
- RL-1 Box E (3 employees missing QC PIT) — FIXED in CPY-4476 update
- RL-1 zero-dollar record — FIXED in CPY-4476 update
- **F-2: T4 Box 14 Amount_Calculated_On** — FIXED (all 3 tests now pass)
- **F-1: T4 9074 on individuals** — FIXED (OR clause removed from CPY-4473)
- **F-3: CAST truncation** — FIXED (ROUND added before CAST in CPY-4473)
- **F-4 partial**: Box 14 JNPFWY + cross-form consistency — FIXED (6 tests now pass)

---

## Test Failure → Finding Map

| # | Failed Test | Finding |
|---|-------------|---------|
| 1 | `test_calc_t4::Box22::test_per_employee_per_province` | F-4 |
| 2 | `test_calc_t4::Box22::test_total_matches_recalc` | F-4 |
| 3 | `test_calc_t4::Box22::test_no_missing_dat_records` | F-4 |
| 4 | `test_calc_rl1::BoxE::test_total_matches_recalc` | F-4, F-5 |
| 5 | `test_calc_rl1::BoxE::test_no_missing_dat_records` | F-4 |
| 6 | `test_balancing::RL1::test_total_box_e` | F-5 |
| 7 | `test_format_t4a::test_recipient_bn_is_not_payer_pan` | F-6 |

---

## ~~F-2: T4 Box 14 Uses Tax Engine Basis Instead of Actual Income~~ — FIXED

Developer changed Box 14 source from `Amount_Calculated_On` to actual taxable
gross. All 3 Box 14 tests now pass. Cross-form consistency tests also pass
(JNPFWY/VYPHB Box 14 issue resolved).

---

## ~~F-1: Tax_Type_Id 9074 Included on T4 (Individuals)~~ — FIXED

Developer removed `OR pt.Tax_Type_Id = 9074` from CPY-4473 T4 tax filter.
T4 now correctly uses `pt.Country = 'CA'` only. T4A retains 9074 (correct
for corporations).

---

## ~~F-3: CAST Truncation Instead of ROUND (T4 Box 22)~~ — FIXED

Developer added `ROUND(..., 0)` before `CAST(... AS INT)` in CPY-4473.
Evidence: `CAST(CAST(ROUND(t.incomeTax * 100,0) AS INT) AS VARCHAR(11))`.
9 employees with 1-cent truncation errors should now match recalc.

---

## F-4: Employee JNPFWY/VYPHB — Empty Project Location State

**Severity**: MEDIUM — cascading data quality issue
**Affects**: T4 Box 22, RL-1 Box E, RL-1 balancing
**Scripts**: CPY-4473 (T4), CPY-4476 (RL-1)
**Tests failing**: #2, #3, #4, #5
**Partially fixed**: Box 14 and cross-form tests now pass (6 tests resolved)

### Evidence (current)

JNPFWY/VYPHB still causes 4 of 7 test failures:
- T4 Box 22: recalc finds JNPFWY with BOTH `State=''` AND `State='QC'` —
  neither matches .dat. Previously only `State=''` appeared; the developer's
  fix may have added QC tax records without fully resolving empty-state ones.
- RL-1: has QC PIT (Tax_Type_Id 13330) in DB but no RL-1 detail record.
  Balancing record INCLUDES their $406.87 Box E; detail records do NOT.

### Root Cause

`Cl_Project_Location.State` is empty (`''`) for some of this employee's work
location records. The developer's fix resolved the Box 14 and cross-form
issues but the empty-state tax records persist for Box 22 and RL-1.

- **T4 Box 22**: Recalc groups by `pt.State` from `Pr_Tax_Type`. JNPFWY now
  has tax records under both `''` and `'QC'` states. The .dat has one QC entry.
- **RL-1 script**: JNPFWY still doesn't enter `#timecards` for all records,
  so no detail record is produced, but their QC PIT reaches balancing totals.

### Recommendation

Complete the data fix: ensure ALL of JNPFWY/VYPHB's project location records
have `Cl_Project_Location.State = 'QC'` (or correct province). The partial
fix resolved Box 14 but left orphaned empty-state records affecting Box 22
and RL-1.

---

## F-5: RL-1 Balancing Record Includes More Employees Than Detail Records

**Severity**: MEDIUM — CRA filing inconsistency
**Affects**: RL-1 balancing record (Box E total off by $406.87)
**Script**: CPY-4476 (RL-1)
**Tests failing**: #4, #6

### Evidence

RL-1 balancing Box E = 1,820,235 cents. SUM of detail Box E = 1,779,548 cents.
Difference = 40,687 cents ($406.87) = JNPFWY/VYPHB's QC PIT amount.

The balancing record reports a total that includes an employee who has **no
corresponding detail record** in the `.dat` output.

### Root Cause

The RL-1 script builds the tax pipeline (`#tax_timecards` → `#taxes_by_type`
→ `#taxes_province` → `#taxes` → `#taxes_total`) with a broader population
than the detail record pipeline. JNPFWY/VYPHB's QC PIT flows through
`#tax_timecards` into balancing but they have no detail record.

### Recommendation

Depends on F-4. Once JNPFWY/VYPHB's project location is fully corrected,
their records will enter `#timecards` and produce a detail record, aligning
balancing with details.

---

## F-6: T4A Recipient BN Hardcoded to Payer PAN

**Severity**: MEDIUM — incorrect corporate identification
**Affects**: All T4A records — recipient BN = payer PAN (808872808RP0001)
**Script**: CPY-4471 (T4A)
**Tests failing**: #7
**Note**: Previously passing; now failing (regression or newly exposed)

### Evidence

Every T4A record has `recipient_bn = '808872808RP0001'`, which is the payer's
own PAN. Each loan-out corporation should have its own Federal Business Number
from `Eo_Eor_Loan_Out_Corp.Fed_Id`.

### Root Cause

CPY-4471 hardcodes the payer PAN into the recipient BN field position instead
of looking up each corporation's `Fed_Id`.

### Recommendation

Replace the hardcoded payer PAN with a lookup of `Eo_Eor_Loan_Out_Corp.Fed_Id`
for each corporation's T4A record.

---

## Summary

| Finding | Severity | Status | Tests | Fix |
|---------|----------|--------|-------|-----|
| F-1: 9074 on T4 | HIGH | **FIXED** | 0 | Developer removed OR clause |
| F-2: Amount_Calculated_On | HIGH | **FIXED** | 0 | Developer applied fix |
| F-3: CAST truncation | MEDIUM | **FIXED** | 0 | Developer added ROUND() |
| F-4: Empty province | MEDIUM | Partial | 4 | Complete data fix for JNPFWY |
| F-5: Balancing mismatch | MEDIUM | Open | 2 | Depends on F-4 |
| F-6: Recipient BN | MEDIUM | Open | 1 | Lookup Fed_Id per corporation |

**Total**: 6 findings, 7 test failures. F-2 fully resolved. F-4 partially
resolved (6 of 10 tests fixed). Zero recalc bugs. Zero test accommodation.
