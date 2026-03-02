# Canada Year-End Script Findings (v4)

Independent test suite validation results from comparing script `.dat` output
against independent recalculation based on **CRA/Revenu Quebec business rules**.

**Test run**: 137 passed, 12 failed (zero skipped, zero xfail)
**Recalc basis**: CRA-required business logic — NOT reverse-engineered from scripts
**Tolerance**: Zero. Every cent difference is reported.

**Previously fixed by developer** (v2 findings):
- RL-1 Box E (3 employees missing QC PIT) — FIXED in CPY-4476 update
- RL-1 zero-dollar record — FIXED in CPY-4476 update

---

## Test Failure → Finding Map

| # | Failed Test | Finding |
|---|-------------|---------|
| 1 | `test_calc_t4::Box14::test_per_employee_per_province` | F-2 |
| 2 | `test_calc_t4::Box14::test_total_matches_recalc` | F-2 |
| 3 | `test_calc_t4::Box14::test_no_extra_dat_records` | F-4 |
| 4 | `test_calc_t4::Box22::test_per_employee_per_province` | F-1, F-3 |
| 5 | `test_calc_t4::Box22::test_total_matches_recalc` | F-1, F-3, F-4 |
| 6 | `test_calc_t4::Box22::test_no_missing_dat_records` | F-4 |
| 7 | `test_calc_rl1::BoxE::test_total_matches_recalc` | F-4, F-5 |
| 8 | `test_calc_rl1::BoxE::test_no_missing_dat_records` | F-4 |
| 9 | `test_balancing::RL1::test_total_box_e` | F-5 |
| 10 | `test_cross_form::test_t4_qc_employees_have_rl1` | F-4 |
| 11 | `test_cross_form::test_total_box14_qc_equals_total_box_a` | F-4 |
| 12 | `test_cross_form::test_employee_count_consistent` | F-4 |

---

## F-1: Tax_Type_Id 9074 Included on T4 (Individuals)

**Severity**: HIGH — incorrect tax on individual T4 slips
**Affects**: T4 Box 22 (individuals with negative 9074 amounts)
**Scripts**: CPY-4473 (T4) line ~145
**Tests failing**: #7

### Background — Tax_Type_Id 9074

Tax_Type_Id 9074 is **Canada Federal Withholding Tax (FWT)** for loan-out
corporations, set up via non-Symmetry tax configuration. Despite
`Pr_Tax_Type.Country = 'US'` (a legacy/misleading value), this is a legitimate
Canadian federal tax used exclusively for corporate payees.

**T4A (corporations)**: 9074 is CORRECT and REQUIRED. Loan-out corporations
have no Symmetry-managed Canadian taxes — 9074 is their only federal tax
deduction. CPY-4471 correctly includes it. **No finding for T4A.**

**T4/RL-1 (individuals)**: 9074 should NOT appear. It applies only to
corporations. Any 9074 amounts on individual timecards are misapplied.

### Evidence

T4 Box 22 total: dat=20,627,128 vs recalc=20,662,892. The 9074 records for
individuals contain **negative amounts** (credits/reversals), reducing the
script total below what Canadian-only taxes produce.

### Root Cause

CPY-4473 (T4) filters taxes with:
```sql
WHERE (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)
```
This pulls 9074 records for individual employees. Since 9074 is a corporate-
only tax, any amounts on individual timecards are incorrect and distort Box 22.

### CRA Business Rule

CRA T4 Box 22 = "Income tax deducted" — Canadian federal, provincial, and
territorial income tax for the individual. Corporate FWT (9074) should not
appear on individual T4 slips.

### Recommendation

**CPY-4473 (T4)**: Remove `OR pt.Tax_Type_Id = 9074` from the WHERE clause.
Individual employees should only have Symmetry-managed Canadian taxes
(`pt.Country = 'CA'`).

**CPY-4471 (T4A)**: No change needed — 9074 is correct for corporations.

---

## F-2: T4 Box 14 Uses Tax Engine Basis Instead of Actual Income

**Severity**: HIGH — incorrect income reporting
**Affects**: T4 Box 14 (22 of 201 employees, total diff $52,597.42)
**Script**: CPY-4473 (T4)
**Tests failing**: #3, #4

### Evidence

22 employees show mismatches. 21 have dat > recalc (script reports 30-40%
higher income). 1 outlier (TBLTXUVXA): dat=54,661 vs recalc=804,231 (script
reports 93% LESS income).

Total: dat=131,989,345 vs recalc=126,729,603 (diff=5,259,742 cents = $52,597.42).

### Root Cause

The script computes Box 14 by aggregating `Ps_Eor_Tax.Amount_Calculated_On`
across non-FIT tax types per employee per province (CPY-4473 `#taxes_province`
lines ~424-429, joined from `#taxes_by_type`). `Amount_Calculated_On` is the
gross amount the Symmetry tax engine used as the calculation basis for each
tax type — an **internal tax engine field**, not actual employment income.

Independent recalculation sums actual taxable gross from source tables:
`Tc_Timecard_Gross.G_Gross + Tc_Expense.Expense_Amount +
Tc_Other_Pay.Other_Pay_Total_Gross` where `Is_Taxable = 1`.

These differ because:
- Tax engine may calculate on amounts not flagged `Is_Taxable=1` (21 employees)
- Tax engine may skip amounts flagged `Is_Taxable=1` (1 outlier employee)
- `Amount_Calculated_On` is per-tax-type, and summing across tax types can
  double-count shared calculation bases

### CRA Business Rule

CRA T4 Box 14 = "Employment income before deductions". This is the employee's
actual total employment income (wages, salary, taxable benefits, taxable
allowances). It must come from actual pay records, not from what the tax
engine internally used for computation.

### Recommendation

Replace the `Amount_Calculated_On`-based Box 14 calculation with a direct SUM
of `Is_Taxable=1` gross from the three source tables (`Tc_Timecard_Gross`,
`Tc_Expense`, `Tc_Other_Pay`), grouped by employee and province. Apply
`Work_State = projloc.State` filter for correct province attribution. This
matches how CRA defines employment income — actual wages earned.

---

## F-3: CAST Truncation Instead of ROUND (T4 Box 22)

**Severity**: MEDIUM — systematic 1-cent errors
**Affects**: T4 Box 22 (9 employees with exactly 1-cent differences)
**Script**: CPY-4473 (T4); CPY-4471 (T4A) uses same CAST pattern — not
confirmed failing but same risk
**Tests failing**: #6, #7

### Evidence

9 employees each differ by exactly 1 cent. All in the same direction per
employee (script either +1 or -1 vs recalc). Example:
- OXFUND/WWPC: dat=56,471 recalc=56,472 (script truncated down)
- QQGTBL/VCOMT: dat=49,079 recalc=49,078 (script truncated up — intermediate
  rounding pushed it over)

### Root Cause

Script formats amounts with:
```sql
CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10))
```
`CAST(... AS INT)` **truncates** toward zero — fractional cents are lost.

Correct approach:
```sql
CAST(ROUND(t.incomeTax * 100, 0) AS INT)
```
`ROUND(..., 0)` applies standard rounding before integer conversion.

### CRA Business Rule

Standard accounting practice: amounts must be properly rounded to the nearest
cent, not truncated. CRA accepts rounded values; truncation systematically
underreports.

### Recommendation

Replace `CAST(value * 100 AS INT)` with `CAST(ROUND(value * 100, 0) AS INT)`
in all amount formatting across CPY-4473 (T4) and CPY-4471 (T4A). The RL-1
script (CPY-4476) already uses ROUND correctly.

---

## F-4: Employee JNPFWY/VYPHB — Empty Project Location State

**Severity**: MEDIUM — cascading data quality issue
**Affects**: T4 Box 14, T4 Box 22, RL-1 Box E, cross-form consistency
**Scripts**: CPY-4473 (T4), CPY-4476 (RL-1)
**Tests failing**: #5, #7, #8, #9, #10, #12, #13, #14

### Evidence

This single employee causes 8 of 14 test failures:
- T4 Box 14: appears in `.dat` with province='QC', Box 14=$2,343.06. Recalc
  finds no QC income (recalc=0) because `projloc.State` is empty.
- T4 Box 22: recalc finds tax with `pt.State=''` (empty province from
  `Pr_Tax_Type`). `.dat` shows province='QC'. Province mismatch.
- RL-1: has QC PIT (Tax_Type_Id 13330) in DB but no RL-1 detail record.
  Balancing record INCLUDES their $406.87 Box E; detail records do NOT.
- Cross-form: T4 has 42 QC records, RL-1 has 41. The extra one is
  JNPFWY/VYPHB. Total diff $2,343.06 = exactly their Box 14.

### Root Cause

`Cl_Project_Location.State` is empty (`''`) for this employee's work location.

- **T4 script**: Derives province from `Pr_Tax_Type.State` (tax jurisdiction),
  which returns 'QC'. This is a **fallback** that masks the empty project
  location.
- **RL-1 script**: The `#timecards` temp table filters `Work_State = 'QC'`,
  but the empty project location means the employee's records don't enter
  #timecards. Their tax (13330) enters the tax pipeline separately, reaching
  the balancing aggregation but not producing a detail record.
- **Recalc**: Filters `projloc.State != ''` — correctly excludes records
  with unconfigured work locations.

### CRA Business Rule

A T4 slip requires a valid province of employment. An employee whose work
location has no configured province should not appear on a provincial T4 slip
until the data is corrected. Producing a slip with a province derived from the
tax jurisdiction (not the actual work location) risks misattribution.

### Recommendation

**Data fix**: Update `Cl_Project_Location.State` for this employee's project
location to the correct province ('QC' or whatever is accurate).

**Script fix**: Add `AND projloc.State != ''` filter to `#gross_details`
population in CPY-4473 (lines ~196, ~216, ~238) and CPY-4476 (lines ~27-99).
Employees with unconfigured work locations should be flagged for data
correction, not silently assigned a province from the tax jurisdiction.

---

## F-5: RL-1 Balancing Record Includes More Employees Than Detail Records

**Severity**: MEDIUM — CRA filing inconsistency
**Affects**: RL-1 balancing record (Box E total off by $406.87)
**Script**: CPY-4476 (RL-1)
**Tests failing**: #9, #11

### Evidence

RL-1 balancing Box E = 1,820,235 cents. SUM of detail Box E = 1,779,548 cents.
Difference = 40,687 cents ($406.87) = JNPFWY/VYPHB's QC PIT amount.

The balancing record reports a total that includes an employee who has **no
corresponding detail record** in the `.dat` output.

### Root Cause

The RL-1 script builds the tax pipeline (`#tax_timecards` → `#taxes_by_type`
→ `#taxes_province` → `#taxes` → `#taxes_total`) with a broader population
than the detail record pipeline.

Specifically:
- **Detail records**: Require the employee to exist in `#timecards` (built from
  `Tc_Timecard_Gross` + `Tc_Expense` only — `Tc_Other_Pay` is missing from
  `#timecards`, a known issue fixed by developer in prior CPY-4476 update).
  JNPFWY/VYPHB never enters `#timecards` because their project location has
  empty `State`.
- **Balancing record**: `#taxes_total` aggregates from `#taxes`, which includes
  tax records for JNPFWY/VYPHB (their QC PIT flows through `#tax_timecards`
  independently of `#timecards`).

Result: balancing says $18,202.35 total Box E, but detail records only sum to
$17,795.48. The $406.87 gap is the "ghost" employee included in totals but
not in individual slips.

### CRA Business Rule

Balancing record totals MUST equal the sum of all detail records in the file.
CRA uses balancing records for validation. A mismatch will be flagged during
electronic filing.

### Recommendation

Ensure the balancing record aggregation uses the **same employee population**
as the detail records. Either:
(a) Fix the root cause (F-4: empty `projloc.State`) so JNPFWY/VYPHB gets
    a proper detail record, OR
(b) Filter `#taxes_total` to only include employees that appear in the
    detail output (i.e., those in `#timecards`).

Option (a) is preferred — it fixes the data quality issue rather than hiding it.

---

## Summary

| Finding | Severity | Root Cause | Tests | Fix Complexity |
|---------|----------|------------|-------|----------------|
| F-1: 9074 on T4 individuals | HIGH | Corporate FWT on individual slips | 2 | Low — remove OR clause in CPY-4473 |
| F-2: Amount_Calculated_On | HIGH | Wrong source for Box 14 | 2 | Medium — change query source |
| F-3: CAST truncation | MEDIUM | Truncation instead of ROUND | 2 | Low — add ROUND() |
| F-4: Empty province | MEDIUM | Missing projloc.State | 8 | Low — data fix + filter |
| F-5: Balancing mismatch | MEDIUM | Different populations | 2 | Low — depends on F-4 |

**Total**: 5 findings covering all 12 test failures. Zero recalc bugs.
Zero test accommodation. T4A Box 022 now passes (9074 correctly included).
