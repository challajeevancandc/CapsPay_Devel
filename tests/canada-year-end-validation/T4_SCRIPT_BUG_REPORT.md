# T4 Script Bug Report — CPY-4473 Refactoring Issues

**Date:** 2026-03-03
**Script:** `Scripts/Year_End_Scripts/2025/Claude/CPY-4473 Canada T4 Script.sql`
**Baseline:** `Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql` (original)
**Test results:** 140 passed, 15 failed (out of 155)
**Root cause:** Refactoring introduced 3 bugs in the gross/FIT pipeline

---

## BUG 1 — Double Exchange Rate on Gross Amounts (CRITICAL)

### Symptom
ALL 205 T4 Box 14 (employment income) values are inflated by exactly
1.3978× (the exchange rate). Every employee, every province.

### Root Cause
The exchange rate `@Us_To_CA_exchange_rate` is applied TWICE to gross
amounts during the pipeline from `#gross_details_T4` to `#gross_ps_T4`.

**Original script (CPY-2685) — correct, ONE application:**
```
#gross_details → #gross_tch (line 305: SUM(G_Gross) * @rate)
```

**Refactored script (CPY-4473) — BUGGY, TWO applications:**
```
#gross_details_T4 → #gross_tch_T4 (line 292: SUM(G_Gross * @rate))
                  → #gross_ps_T4  (line 316: SUM(G_Gross * @rate))  ← BUG
```

### Data Flow Trace
```
Step 1: #gross_details_T4.G_Gross = tcg.G_Gross (line 203)
        → Raw USD from Tc_Timecard_Gross. NO exchange rate.

Step 2: #gross_tch_T4.G_Gross = SUM(G_Gross * @rate) (line 292)
        → USD × 1.3978 = CAD. Correct.

Step 3: #gross_ps_T4.G_Gross = SUM(G_Gross * @rate) (line 316)
        → CAD × 1.3978 = USD × 1.3978² = WRONG!
        → G_Gross is already in CAD from step 2. Second multiply is a bug.

Step 4: #taxes_by_type_T4.Amount_Calculated_On = gt.G_Gross (line 458)
        → Gets the double-converted value from #gross_ps_T4.

Step 5: #taxes_province_T4.grossTaxableForCAFIT = SUM(Amount_Calculated_On)
        (line 478)

Step 6: .dat output: ROUND(grossTaxableForCAFIT * 100, 0) (line 789)
        → Box 14 in .dat is inflated by 1.3978×
```

### Fix

**Line 316** — remove `* @Us_To_CA_exchange_rate`:

```sql
-- BEFORE (line 316, BUGGY):
       SUM(G_Gross * @Us_To_CA_exchange_rate) AS G_Gross,

-- AFTER (line 316, FIXED):
       SUM(G_Gross) AS G_Gross,
```

This is the ONLY change needed for BUG 1. The data from `#gross_tch_T4`
is already in CAD after line 292.

### Proof
```
Observed:  dat total = 206,461,749 cents
Recalc:    recalc total = 147,704,795 cents
Ratio:     206,461,749 / 147,704,795 = 1.3978 (exact exchange rate)
```

### Tests Fixed by This (10 of 15)
- `test_calc_t4::TestT4Box14Calc::test_per_employee_per_province`
- `test_calc_t4::TestT4Box14Calc::test_total_matches_recalc`
- `test_calc_t4::TestT4Box14Calc::test_no_extra_dat_records`
- `test_calc_t4::TestT4Box22Calc::test_tax_does_not_exceed_income`
- `test_pm_cases::test_wages_match` (all 21 T4 wage cases)
- `test_cross_form` T4 QC Box 14 vs RL-1 Box A

---

## BUG 2 — FIT Proration Level Changed (HIGH)

### Symptom
Box 22 (income tax) mismatches for employees with timecards spanning
multiple provinces. Example: VAUGHN ON — dat=119496, expected=76837
(diff=42659 cents, ratio ≈ 1.555).

### Root Cause
The FIT proration granularity was changed from **per-timecard** to
**per-pay-sheet** during refactoring. This changes Box 22 results for
any employee whose pay sheet contains timecards with different province
distributions.

**Original (CPY-2685):**
```
Proration level:  Per Timecard_Header_Id
FIT variable:     Timecard_fit (lines 365-375)
Proration calc:   proration * Timecard_fit (line 378)
Remainder:        Per Timecard_Header_Id (line 386)
Denominator:      Timecard_Gross (line 337)
```

**Refactored (CPY-4473):**
```
Proration level:  Per Pay_Sheet_Id
FIT variable:     pay_sheet_fit = sum(fit) per state (line 318)   ← PROBLEM
Proration calc:   proration * pay_sheet_fit (line 401)
Remainder:        Per Pay_Sheet_Id (line 409)
Denominator:      Pay_Sheet_Gross (line 355-360)
```

### Why This Is Wrong

The refactored `pay_sheet_fit` is computed per (Pay_Sheet_Id,
Work_State) — NOT per Pay_Sheet_Id alone. This happens because:

1. `#fit_details_T4.fit` = FIT per timecard (correct)
2. JOIN to `#gross_details_T4` by Timecard_Header_Id DUPLICATES the
   FIT to every province row for that timecard
3. In `#gross_tch_T4`, `fit` is in GROUP BY → preserved per state
4. In `#gross_ps_T4`, `sum(fit)` per state sums ALL timecards' FIT
   that have ANY gross in that state

**Result:** If timecard T1 (FIT=$100) has gross in AB and BC:
- AB row: pay_sheet_fit includes $100 (from T1)
- BC row: pay_sheet_fit includes $100 (from T1)
- The FIT is counted in BOTH provinces

**Then the remainder adjustment (lines 404-419) groups by
`pay_sheet_fit`, which varies by state. Each province gets "corrected"
independently to its own inflated pay_sheet_fit. Total prorated FIT
exceeds actual total FIT.**

### Example (Simplified)

Pay sheet has 2 timecards:
- T1: FIT=$100, gross in AB ($70) and BC ($30)
- T2: FIT=$50, gross in AB only ($50)

Original per-timecard proration (correct):
```
T1: AB = (70/100) × 100 = $70, BC = (30/100) × 100 = $30
T2: AB = (50/50) × 50 = $50
Total: AB=$120, BC=$30 → Grand total = $150 ✓
```

Refactored per-pay-sheet proration (broken):
```
pay_sheet_fit: AB = 100+50 = $150, BC = 100 = $100
proration: AB = 120/150, BC = 30/150
prorated: AB = (120/150)×150 = $120, BC = (30/150)×100 = $20
Before remainder: Total = $140
Remainder adj: AB corrected to 150, BC corrected to 100
After remainder: Total = $250 ← WRONG (should be $150)
```

### Fix Options

**Option A (Recommended): Revert to per-timecard proration**

Match the original script's approach. Replace the
`#gross_ps_T4`-level proration with `#gross_tch_T4`-level (per
timecard). This is the safest fix — proven behavior.

**Option B: Fix per-pay-sheet proration**

If per-pay-sheet is preferred, the `pay_sheet_fit` must be computed
as a UNIFORM value per pay sheet (total FIT across all timecards),
not per-state. Compute it separately:
```sql
-- Compute total FIT per pay sheet
DROP TABLE IF EXISTS #fit_ps_T4;
SELECT Pay_Sheet_Id, SUM(Amount) AS fit
INTO #fit_ps_T4
FROM #tax_pay_sheets_T4
WHERE Tax_Type_Id = 13319
GROUP BY Pay_Sheet_Id;

-- Set uniform pay_sheet_fit
UPDATE g SET g.pay_sheet_fit = f.fit
FROM #gross_ps_T4 g
JOIN #fit_ps_T4 f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id;
```
And remove `sum(fit)` from the INSERT at line 318, replacing with 0
or NULL as placeholder.

### Tests Fixed by This
- `test_calc_t4::TestT4Box22Calc::test_per_employee_per_province`
  (VAUGHN and any other multi-province employees)

---

## BUG 3 — Negative Box 22 in .dat Output (HIGH)

### Symptom
At least one .dat record has a negative Box 22 value. The .dat field
contains `00000000-1` (-1 cent), causing `ValueError` in tests that
parse it with `int()`.

### Root Cause
This is a downstream effect of BUG 2. The broken FIT proration
remainder adjustment (lines 404-419) can push `prorated_fit` negative
for a province. When `prorated_fit < 0` and PIT for that province is
zero or very small, Box 22 (= PIT + prorated_fit) becomes negative.

**CRA Rule:** Box 22 "Income tax deducted" must never be negative.
A negative tax deduction is invalid on a T4 slip.

### Where It Appears in the .dat
Line 790:
```sql
RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(t.incomeTax * 100, 0)
      AS INT) AS VARCHAR(10)), 10)
```
When `incomeTax = -0.01`:
→ `ROUND(-1, 0)` = -1 → `CAST AS VARCHAR` = '-1'
→ `RIGHT('0000000000-1', 10)` = `00000000-1`

### Fix

After fixing BUG 2, the negative values should disappear. However,
as a safety net, add a floor of zero:

```sql
-- Line 790, defensive fix:
RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(
    IIF(t.incomeTax < 0, 0, t.incomeTax) * 100, 0
) AS INT) AS VARCHAR(10)), 10),
```

Or apply the floor earlier in the pipeline at the `#taxes_T4` INSERT.

### Tests Fixed by This
- `test_calc_t4::TestT4Box22Calc::test_all_non_negative`
- `test_calc_t4::TestT4Box22Calc::test_per_employee_per_province`
  (no more ValueError crash)
- `test_calc_t4::TestT4Box22Calc::test_total_matches_recalc`

---

## Side-by-Side: Original vs Refactored

| Aspect | Original (CPY-2685) | Refactored (CPY-4473) |
|--------|---------------------|----------------------|
| Exchange rate on gross | **1× at line 305** | **2× at lines 292+316** ← BUG |
| FIT proration level | Per Timecard | Per Pay Sheet ← Changed |
| FIT per-state duplication | No (per-timecard FIT is uniform) | Yes (FIT duplicated to each state) ← BUG |
| Remainder adjustment key | Timecard_Header_Id | Pay_Sheet_Id ← Changed |
| Negative Box 22 possible | No (per-timecard is self-consistent) | Yes (broken proration) ← BUG |

---

## Fix Priority and Order

| Order | Bug | Severity | Effort | Impact |
|-------|-----|----------|--------|--------|
| 1 | BUG 1 (double exchange rate) | CRITICAL | 1 line | Fixes 10 of 15 failures |
| 2 | BUG 2 (FIT proration level) | HIGH | ~20 lines | Fixes remaining failures |
| 3 | BUG 3 (negative Box 22) | HIGH | 1 line | Safety net (mostly fixed by BUG 2) |

### Recommended Fix Sequence
1. Fix line 316: remove `* @Us_To_CA_exchange_rate`
2. Either revert FIT proration to per-timecard (Option A) or fix
   pay_sheet_fit to be uniform per pay sheet (Option B)
3. Add `IIF(incomeTax < 0, 0, incomeTax)` as safety net

---

## Test Reproduction

All failures reproduce with the existing test suite:
```bash
cd tests/canada-year-end-validation
python -m pytest test_calc_t4.py test_pm_cases.py test_cross_form.py -v
```

After fixing, all 155 tests should pass (140 currently passing + 15
that these bugs cause to fail).

---

## Files Affected

| File | Lines | What to Change |
|------|-------|----------------|
| `CPY-4473 Canada T4 Script.sql` | 316 | Remove `* @Us_To_CA_exchange_rate` |
| `CPY-4473 Canada T4 Script.sql` | 304-323 | Fix pay_sheet_fit computation |
| `CPY-4473 Canada T4 Script.sql` | 404-419 | Verify remainder logic after fix |
| `CPY-4473 Canada T4 Script.sql` | 790 | Add `IIF(incomeTax < 0, 0, ...)` |
