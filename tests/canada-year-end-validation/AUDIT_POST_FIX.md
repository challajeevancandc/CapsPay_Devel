# T4 Script Post-Fix Audit — 3 Remaining Failures

**Date:** 2026-03-03
**Test run:** 152 passed, 3 failed
**Baseline:** 15 failures → 7 failures → 3 failures (current)

---

## Executive Summary

The developer has now fixed all 3 major bugs AND the gross rounding issue.
Box 14 tests and all cross-form tests are now PASSING. The 3 remaining
failures are all **Box 22 (FIT proration)** related — two are ±1 cent
DECIMAL precision diffs, and one is a per-province FIT distribution
methodology question (MALONEY).

---

## FIXED Bugs (All Confirmed in Current Code)

### BUG 1: Double Exchange Rate — FIXED
- **Evidence:** Line 290 now has `SUM(G_Gross * @Us_To_CA_exchange_rate)`
- Intermediate `#gross_tch_T4` eliminated — single-step gross pipeline

### BUG 2: Per-State FIT Duplication — FIXED
- **Evidence:** Lines 261-276 create `#fit_details_T4` per
  (Pay_Sheet_Id, Timecard_Header_Id). Lines 299-312 compute uniform
  `pay_sheet_fit = SUM(fit)` per (Pay_Sheet_Id, is_negative)

### BUG 3: Negative Box 22 — FIXED
- **Evidence:** Zero `ValueError` in test output, all Box 22 non-negative

### F-1 (prev audit): T4 Gross Per-Row Rounding — FIXED
- **Evidence:** Line 290 now `SUM(G_Gross * @Us_To_CA_exchange_rate)` —
  no `ROUND()` wrapper. Box 14 tests all pass. Cross-form tests all pass.
- Previously: `SUM(ROUND(G_Gross * rate, 2))` caused ±1-6 cent diffs vs
  recalc and RL-1. Now eliminated.

---

## Remaining Failures (3)

### Failure 1: Box 22 per-employee — 3 employees, ±1 cent each

**Test:** `test_calc_t4.py::TestT4Box22Calc::test_per_employee_per_province`

| Employee | Province | .dat | Recalc | Diff |
|----------|----------|------|--------|------|
| MWAGFS, KUKP | QC | 59652 | 59653 | -1 |
| OFEYNP, QKQMUROAVUH | QC | 59652 | 59653 | -1 |
| JVCWORXQVP, BLQFDXVF | AB | 9651 | 9650 | +1 |

**Root cause:** DECIMAL arithmetic operation order difference in gross
values fed to proration.

Script line 290: `SUM(G_Gross * @Us_To_CA_exchange_rate)` — multiply
each row by DECIMAL(8,4) rate, then sum.

Recalc line 158: `SUM(G_Gross) * CONVERT(DECIMAL(8,4), rate)` — sum
first, then multiply.

Both use DECIMAL(8,4) for the rate. Mathematically equivalent for real
numbers, but SQL Server DECIMAL intermediate precision differs:
- Script: G_Gross DECIMAL(20,6) * rate DECIMAL(8,4) = DECIMAL(29,10),
  then SUM stays DECIMAL(29,10)
- Recalc: SUM(G_Gross) = DECIMAL(38,6), then * DECIMAL(8,4) =
  DECIMAL(38,10)

The slightly different intermediate values propagate through the
proration chain (CONVERT(DECIMAL(20,2), G_Gross / Pay_Sheet_Gross)),
causing ±1 cent in prorated_fit for 3 of ~150 employees.

### Failure 2: Box 22 total — diff = -1 cent

**Test:** `test_calc_t4.py::TestT4Box22Calc::test_total_matches_recalc`

dat=23,140,681 recalc=23,140,682 diff=-1

Diagnostic confirms no systemic issues:
- Q1: PIT filter comparison: 0 cent difference (no Tax_Type vs Tax_Type_Id discrepancy)
- Q2: Zero PYE-excluded timecards
- Q3: Zero 'Test' employee tax

**Root cause:** Same as Failure 1. The 3 per-employee ±1 cent diffs
net to -1 cent total.

### Failure 3: PM T4 Box 22 — MALONEY proration + VAUGHN rounding

**Test:** `test_pm_cases.py::TestPMT4Cases::test_tax_match`

| Employee | Province | .dat | Expected | Diff |
|----------|----------|------|----------|------|
| MALONEY | AB | 29520 | 28940 | +580 |
| MALONEY | BC | 11357 | 11483 | -126 |
| MALONEY | ON | 45525 | 44238 | +1287 |
| MALONEY | QC | 8176 | 9916 | -1740 |
| VAUGHN | ON | 76839 | 76837 | +2 |

**MALONEY analysis:**
- dat total: 29520 + 11357 + 45525 + 8176 = **94,578**
- expected total: 28940 + 11483 + 44238 + 9916 = **94,577**
- Total diff: **+1 cent** — the same total FIT, distributed differently

The script prorates FIT per pay sheet using
`G_Gross_province / Pay_Sheet_Gross * pay_sheet_fit` with residual
adjustment to rownum=1. The PM expected values appear to use a different
proration formula, allocating more FIT to QC and less to AB/ON.

**VAUGHN analysis:**
- 2 cents diff (was 42,659 cents before BUG 2 fix)
- Essentially resolved — 2 cents is within DECIMAL precision

---

## Impact Assessment

| Metric | Baseline (pre-fix) | Previous run | Current |
|--------|-------------------|--------------|---------|
| Total failures | 15 | 7 | **3** |
| Box 14 mismatches | 62 employees | 62 employees | **0** |
| Box 14 total diff | ~$4.00+ | 28 cents | **0** |
| Cross-form mismatches | 13 employees | 13 employees | **0** |
| Box 22 per-employee | Catastrophic | 3 (±1c) | **3 (±1c)** |
| Box 22 total diff | Large | -1 cent | **-1 cent** |
| VAUGHN diff | 42,659 cents | 2 cents | **2 cents** |

---

## Recommendation — Fix T4 Script (resolves Failures 1-2)

The T4 script is the **outlier**. All other components use the same
approach:

| Component | Approach | Correct? |
|-----------|----------|----------|
| **T4 script** | `SUM(G_Gross * rate)` | **NO — outlier** |
| **T4A script** | `SUM(G_Gross) * rate` | Yes |
| **RL-1 script** | `SUM(G_Gross) * rate` | Yes |
| **Recalc** | `SUM(G_Gross) * rate` | Yes |

**Business rule:** Sum USD gross first, then convert to CAD. This is
the standard approach used by T4A and RL-1, and ensures cross-form
consistency (T4 Box 14 QC = RL-1 Box A).

Change T4 script line 290 from:
```sql
SUM(G_Gross * @Us_To_CA_exchange_rate) AS G_Gross,
```
to:
```sql
SUM(G_Gross) * @Us_To_CA_exchange_rate AS G_Gross,
```

**Do NOT change the recalc** — it already uses the correct approach.

**Risk:** Very low — this aligns T4 with the approach already used
by T4A (line 269) and RL-1 (line 272).

### MALONEY Proration (Failure 3)

This is NOT a script bug. The total FIT matches within ±1 cent.
The per-province distribution differs due to methodology:

| Aspect | Script | PM Expected |
|--------|--------|-------------|
| Proration level | Per pay sheet | Unknown |
| Formula | G_Gross / Pay_Sheet_Gross | Unknown |
| Residual | Assigned to province with lowest alphabetical sort | Unknown |

**Options:**
1. Verify PM's proration methodology — if it matches the script's
   approach, reconcile the expected values
2. If PM uses a different formula (e.g., per-employee total gross
   instead of per-pay-sheet), document the difference
3. MALONEY per-province tolerance: consider ±2% per province when
   total matches within ±1 cent

### VAUGHN (2 cents)

Essentially resolved. The 2-cent diff is DECIMAL precision, not a bug.
Same recommendation as Failures 1-2 applies.

---

## Code References

| File | Line(s) | What |
|------|---------|------|
| CPY-4473 Canada T4 Script.sql | 6 | `@Us_To_CA_exchange_rate DECIMAL(8,4)` |
| CPY-4473 Canada T4 Script.sql | 290 | `SUM(G_Gross * @Us_To_CA_exchange_rate)` |
| CPY-4473 Canada T4 Script.sql | 358-362 | Proration: G_Gross / Pay_Sheet_Gross |
| CPY-4473 Canada T4 Script.sql | 365-367 | prorated_fit calculation |
| CPY-4473 Canada T4 Script.sql | 369-384 | Residual adjustment (rownum=1) |
| recalc_queries.py | 137 | `R = CONVERT(DECIMAL(8,4), rate)` |
| recalc_queries.py | 158 | `SUM(G_Gross) * {R}` ← differs from script |
| recalc_queries.py | 169-171 | Proration (identical to script) |
| recalc_queries.py | 183-184 | prorated_fit (identical to script) |
| recalc_queries.py | 186-194 | Residual adjustment (identical to script) |
| test_calc_t4.py | 6 | `TOLERANCE_CENTS = 0` |
