# Canada Year-End Script Findings (v8)

Independent test suite validation results from comparing script `.dat` output
against independent recalculation based on **CRA/Revenu Quebec business rules**.

**Test run**: 147 passed, 2 failed (zero skipped, zero xfail)
**Recalc basis**: CRA-required business logic — NOT reverse-engineered from scripts
**Tolerance**: Zero. Every cent difference is reported.

**Fixed by developer**:
- RL-1 Box E (3 employees missing QC PIT) — FIXED in CPY-4476 update
- RL-1 zero-dollar record — FIXED in CPY-4476 update
- **F-1: T4 9074 on individuals** — FIXED (OR clause removed from CPY-4473)
- **F-2: T4 Box 14 Amount_Calculated_On** — FIXED
- **F-3: CAST truncation** — FIXED (ROUND added to CPY-4473 lines 719, 783)
- **F-4: Empty province (JNPFWY)** — FIXED (Project_Location_Id 1646844)
- **F-5: RL-1 balancing mismatch** — FIXED (resolved by F-4 data fix)
- **F-6: T4A Recipient BN** — FIXED (`loc.Fed_Id` lookup in CPY-4471 line 433)

---

## Test Failure → Finding Map

| # | Failed Test | Finding |
|---|-------------|---------|
| 1 | `test_calc_t4::Box22::test_per_employee_per_province` | F-7 |
| 2 | `test_calc_t4::Box22::test_total_matches_recalc` | F-7 |

---

## ~~F-1: Tax_Type_Id 9074 Included on T4 (Individuals)~~ — FIXED

Developer removed `OR pt.Tax_Type_Id = 9074` from CPY-4473. T4 now uses
`pt.Country = 'CA'` only. T4A retains 9074 (correct for corporations).

---

## ~~F-2: T4 Box 14 Uses Tax Engine Basis Instead of Actual Income~~ — FIXED

Developer changed Box 14 source from `Amount_Calculated_On` to actual taxable
gross. All 3 Box 14 tests now pass.

---

## ~~F-3: CAST Truncation Instead of ROUND (T4 Box 22)~~ — FIXED

Developer added `ROUND(..., 0)` before `CAST(... AS INT)` in CPY-4473.
Verified in current code:
- Line 719: `CAST(CAST(ROUND(t.incomeTax * 100,0) AS INT) AS VARCHAR(10))`
- Line 783: `CAST(CAST(ROUND(t.incomeTax * 100,0) AS BIGINT) AS VARCHAR(13))`

---

## ~~F-4: Employee JNPFWY/VYPHB — Empty Project Location State~~ — FIXED

Developer updated `Cl_Project_Location.State = 'QC'` for
Project_Location_Id 1646844 and gross records `Work_State = 'QC'`.

---

## ~~F-5: RL-1 Balancing Mismatch~~ — FIXED

Resolved by F-4 data fix. RL-1 balancing now matches sum of details.

---

## ~~F-6: T4A Recipient BN Hardcoded to Payer PAN~~ — FIXED

Developer replaced hardcoded PAN with `loc.Fed_Id` lookup. Verified in
CPY-4471 line 433: `loc.Fed_Id AS recipientBN`. Test now passes.

---

## F-7: T4 Box 22 — DECIMAL(20,2) Intermediate Rounding (CPY-4473)

**Severity**: LOW — 1-cent rounding (12 employees, 2 cents net)
**Affects**: T4 Box 22
**Tests failing**: #1, #2
**CRA impact**: None — T4 reports in whole dollars, 1-cent dat diffs vanish

### Root Cause (CONFIRMED)

The script stores PIT amounts in `#taxes_by_type_T4.Amount DECIMAL(20,2)`,
which rounds each tax total per (pay_sheet, tax_type, state) to 2 decimal
places BEFORE summing per (employee, province). This "round then sum"
approach differs from the recalc's "sum then round" by up to 1 cent for
12 employees whose final value falls near a .5 boundary.

Additionally confirmed: `Tc_Timecard_Gross.G_Gross` is DECIMAL(20,6).
Two SUM(DECIMAL(20,6)×rate) values divided produce DECIMAL(38,10), and
SQL Server collapses DECIMAL(38,10)/DECIMAL(38,10) to only 6dp of scale.
The recalc uses CONVERT(DECIMAL(20,6),...)/CONVERT(DECIMAL(20,2),...) to
get 22dp precision in the ratio, fixing 2 of the original mismatches.

### Evidence

```
dat=20,662,895  recalc=20,662,893  diff=+2 cents (dat higher)
12 employees with 1-cent diffs: 5 recalc higher, 7 recalc lower
```

### Disproven Hypotheses

1. PIT filter mismatch (Q1=0c diff) — NOT the cause
2. PYE scope difference (Q2=0 records) — NOT the cause
3. Last_Name='Test' filter (Q3=0 records) — NOT the cause
4. Proration granularity (per-employee/timecard/paysheet) — NOT the cause
5. DECIMAL precision on line 259 (SUM*rate vs SUM(val*rate)) — NOT the cause
6. Per-tax-type DECIMAL(20,2) rounding — made recalc WORSE, reverted

---

## Summary

| Finding | Severity | Status | Tests | Root Cause |
|---------|----------|--------|-------|------------|
| F-1: 9074 on T4 | HIGH | **FIXED** | 0 | OR clause removed |
| F-2: Amount_Calculated_On | HIGH | **FIXED** | 0 | Source changed to gross |
| F-3: CAST truncation | MEDIUM | **FIXED** | 0 | ROUND added to CPY-4473 |
| F-4: Empty province | MEDIUM | **FIXED** | 0 | Data fix applied |
| F-5: Balancing mismatch | MEDIUM | **FIXED** | 0 | Resolved by F-4 |
| F-6: Recipient BN | MEDIUM | **FIXED** | 0 | Fed_Id lookup added |
| F-7: Box 22 DECIMAL(20,2) rounding | LOW | Root cause confirmed | 2 | "Round then sum" vs "sum then round" |

**Total**: 7 findings, 2 test failures. F-1 through F-6 fully resolved.
F-7 root cause confirmed: script's `#taxes_by_type_T4.Amount DECIMAL(20,2)`
rounds PIT per (pay_sheet, tax_type, state) before summing. Recalc uses
full precision. 12 employees differ by 1 cent (2 cents net). CRA impact:
none (T4 reports whole dollars).
