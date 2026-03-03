# SPEC: T4 Box 22 Recalc Fix — Match Script's DECIMAL Precision Chain

## Status: DRAFT — awaiting user approval

## Purpose

Fix `_t4_box22_sql()` in `recalc_queries.py` so Box 22 recalculation
matches the T4 script's `.dat` output exactly (0 mismatches, 0-cent
tolerance).

## Current State

- **12 employees** have 1-cent Box 22 mismatches (2 cents net)
- **2 tests failing**: `test_per_employee_per_province`, `test_total_matches_recalc`
- Root cause: the script uses intermediate `DECIMAL(20,2)` storage in
  `#taxes_by_type_T4.Amount` which rounds per (employee, pay_sheet,
  work_state) before final SUM. The recalc does a single continuous
  SUM without intermediate rounding.

## Root Cause: Script DECIMAL Precision Chain

The Claude T4 script (CPY-4473) stores FIT proration through 5 steps,
each with explicit or implicit DECIMAL precision. The recalc must
match ALL of them.

### Script Steps (source: CPY-4473 Claude version)

| Step | Script Code | Precision | Effect |
|------|------------|-----------|--------|
| 1. Gross | `#gross_details_T4.G_Gross` | DECIMAL(20,6) | Raw from timecard tables |
| 2. Aggregate | `#gross_ps_T4.G_Gross` | DECIMAL(20,6) | SUM per (ps, emp, state) |
| 3. Ratio | `CONVERT(D(20,2), G_Gross) / CONVERT(D(20,2), Pay_Sheet_Gross)` → stored in `proration` D(20,6) | Division of two D(20,2) values → D(38,18) → stored as D(20,6) | **Truncates numerator/denominator to 2 decimal places before dividing** |
| 4. Prorated FIT | `CONVERT(D(20,2), proration * pay_sheet_fit)` → `prorated_fit` D(20,6) | D(20,6) × D(20,6) → D(38,9) → CONVERT to D(20,2) | **Rounds result to 2 decimal places** |
| 5. Correction | `prorated_fit - diff` where diff = SUM(prorated_fit) - pay_sheet_fit, applied to rownum=1 | D(20,6) column allows sub-cent correction | Adjusts for rounding remainder |
| 6. INSERT | `#taxes_by_type_T4.Amount` = D(20,2) | Implicit CONVERT on INSERT | **Rounds again to 2 decimal places** |
| 7. Final SUM | `#taxes_T4.incomeTax` = D(36,2) | SUM of D(20,2) amounts | Already rounded to cents |
| 8. Output | `CAST(ROUND(incomeTax * 100, 0) AS INT)` | Integer cents | Box 22 value |

### Current Recalc (approach A — `_t4_box22_sql`)

Single CTE with:
```
SUM(CONVERT(D(20,6), province_gross) / CONVERT(D(20,2), total_gross) * fit_amount)
```
- NO intermediate D(20,2) rounding per pay sheet
- NO correction logic
- NO CONVERT(D(20,6)) around ratio (uses D(20,6) directly)
- Result: 12 one-cent mismatches

### Why Previous Approach C Failed (29 mismatches)

Approach C added the script's DECIMAL chain to a CTE but had a
**SQL Server implicit precision bug** in the correction calculation:

```sql
-- SUM(prorated_fit) is DECIMAL(38,2)
-- pay_sheet_fit is DECIMAL(20,6)
-- DECIMAL(38,2) - DECIMAL(20,6) = DECIMAL(38, max(2,6) - (43-38)) = DECIMAL(38, 1)
```

SQL Server's DECIMAL subtraction rules cap at precision=38 and reduce
scale. `DECIMAL(38,2) - DECIMAL(20,6)` produces **scale=1** (only
1 decimal place), so corrections of 0.01–0.04 cents get truncated
to 0.0. This makes the correction WORSE than no correction at all.

**Fix**: Wrap SUM in CONVERT to reduce precision before subtraction:
```sql
CONVERT(DECIMAL(20,2), SUM(prorated_fit)) - CONVERT(DECIMAL(20,2), MAX(pay_sheet_fit))
```
`DECIMAL(20,2) - DECIMAL(20,2)` → precision = max(2,2) + max(18,18) + 1 = 21, scale = 2.
Full cent-level precision preserved.

## Fix Design

### Changes to `recalc_queries.py` → `_t4_box22_sql()`

Replace the current `prorated_fit` CTE with a 3-step approach:

**Step 1: prorated_raw** — per (pay_sheet, employee, work_state):
```sql
prorated_raw AS (
    SELECT g.Pay_Sheet_Id, g.Eor_Employee_Id, g.Work_State,
        ROW_NUMBER() OVER (
            PARTITION BY g.Pay_Sheet_Id ORDER BY g.Work_State
        ) AS rn,
        IIF(ISNULL(t.total_gross,0)=0, 0.0,
            CONVERT(DECIMAL(20,2),
                CONVERT(DECIMAL(20,6),
                    CONVERT(DECIMAL(20,2), g.province_gross)
                    / CONVERT(DECIMAL(20,2), t.total_gross))
                * f.fit_amount
            )
        ) AS prorated_fit,
        f.fit_amount AS ps_fit
    FROM gross_by_ps g
    JOIN gross_ps_total t ON t.Pay_Sheet_Id = g.Pay_Sheet_Id
    JOIN fit_per_ps f ON f.Pay_Sheet_Id = g.Pay_Sheet_Id
),
```

Matches script steps 3+4: D(20,2)/D(20,2) ratio stored as D(20,6),
then CONVERT(D(20,2), ratio × fit).

**Step 2: fit_correction** — per pay sheet:
```sql
fit_correction AS (
    SELECT Pay_Sheet_Id,
        CONVERT(DECIMAL(20,2), SUM(prorated_fit))
        - CONVERT(DECIMAL(20,2), MAX(ps_fit)) AS diff
    FROM prorated_raw GROUP BY Pay_Sheet_Id
),
```

Explicit CONVERT prevents SQL Server precision loss.
Matches script step 5.

**Step 3: prorated_fit** — apply correction, round, SUM:
```sql
prorated_fit AS (
    SELECT r.Eor_Employee_Id, r.Work_State,
        SUM(CONVERT(DECIMAL(20,2),
            r.prorated_fit - IIF(r.rn=1, ISNULL(c.diff,0), 0)
        )) AS prorated_fit
    FROM prorated_raw r
    LEFT JOIN fit_correction c ON c.Pay_Sheet_Id = r.Pay_Sheet_Id
    GROUP BY r.Eor_Employee_Id, r.Work_State
)
```

CONVERT(D(20,2)) after correction matches script step 6 (INSERT
into `#taxes_by_type_T4.Amount` D(20,2)).

### No Other Changes Required

- PIT CTE: unchanged (same as current)
- Gross CTEs: unchanged (same sources, same filters)
- Final SELECT: unchanged (CAST(ROUND(...*100,0) AS INT))
- All other box functions: unchanged

## Issue 2: EHJVJB (Pending Investigation)

EHJVJB appears in diagnostics as box22=0 vs dat=1087494. Hypothesis:
**name collision** in diagnostic comparison scripts (two employees
sharing name "EHJVJB" — diagnostic picks the wrong eid).

The actual test (`test_calc_t4.py`) uses a different comparison path
(`_recalc_to_name_keys`) which may not be affected.

**Status**: Updated `diag_ehjvjb.py` v2 to check. Awaiting results.

If EHJVJB IS a test issue:
- Fix `_recalc_to_name_keys` to handle duplicate names
- Or use unique employee identifiers instead of name-based matching

If EHJVJB is diagnostic-only:
- No test changes needed
- Document as known diagnostic limitation

## Test Strategy

### Existing tests (already failing — these ARE the failing tests):
- `TestT4Box22Calc::test_per_employee_per_province` — 12 mismatches
- `TestT4Box22Calc::test_total_matches_recalc` — 2 cents net diff

### Expected outcome after fix:
- Both tests PASS with TOLERANCE_CENTS = 0
- No other tests affected (PIT, gross CTEs unchanged)

## Verification

1. Apply fix to `_t4_box22_sql()` in `recalc_queries.py`
2. Run: `pytest tests/canada-year-end-validation/test_calc_t4.py -v -k box22`
3. All Box 22 tests must pass
4. Run full suite to verify no regressions

## Files Modified

| File | Change |
|------|--------|
| `recalc_queries.py` | Replace `prorated_fit` CTE in `_t4_box22_sql()` with 3-step approach |

## Risks

- SQL Server precision rules may differ between CTE and temp table
  storage in edge cases. If the fix doesn't achieve 0 mismatches,
  further investigation of the materialization behavior is needed.
- The correction scale fix (CONVERT wrapping) is the KEY insight.
  Without it, the CTE correction is worse than no correction.
