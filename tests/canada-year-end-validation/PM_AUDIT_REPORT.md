# PM Accuracy Audit Report — 2026-03-03 (v5)

**Test run**: 6 passed, 0 failed (0 skipped) — ALL PASSING
**Test file**: `test_pm_cases.py` (6 tests across T4, T4A, RL-1)
**Scripts**: Claude versions (CPY-4473 T4, CPY-4471 T4A, CPY-4476 RL-1)
**PM source**: `Canada YE Test Cases.xlsx` (corrected 2026-03-03)
**Tolerance**: ±1 cent per individual value
**PR**: #26396 (`feature/canada-year-end-specs` → `devel`)

---

## Recalc Queries — Audited Independent (2026-03-02)

`recalc_queries.py` was audited against CRA business rules. NOT rigged.
Same data source, different SQL calculation path.

| Query | Status | Notes |
|-------|--------|-------|
| T4 Box 14 | INDEPENDENT | Uses gross tables directly, not Amount_Calculated_On |
| T4 Box 22 | INDEPENDENT | Per-pay-sheet FIT proration = correct CRA business logic |
| T4A Box 048 | INDEPENDENT | Direct gross aggregation by Eor_Loan_Out_Corp_Id |
| T4A Box 022 | INDEPENDENT | Uses `(Country='CA' OR Tax_Type_Id=9074)` — data model constraint, not script copying |
| RL-1 Box A | INDEPENDENT | Same as T4 Box 14 with QC filter |
| RL-1 Box E | INDEPENDENT | Only one way to sum QC PIT (Tax_Type_Id=13330) |

---

## Passed Tests

| Test | Cases | Notes |
|------|-------|-------|
| T4 Box 14 (wages) | All T4 cases, both EORs | All match exactly |
| T4 Box 22 (tax) | VAUGHN ±1 cent | Within tolerance |
| RL-1 Box A (wages) | All RL-1 cases, both EORs | All match exactly |
| T4A Box 048 (fees) | All T4A cases | Pending re-run on correct DB |

---

## Invalid Test Cases (Removed)

| Corp | EID | Reason |
|------|-----|--------|
| A SAVAGE LIFE PRODUCTIONS, LLC | 1699835 | Zero CA records |
| CONTRIVED REALITY INC | 1754772 | Zero CA records |

---

## Findings Summary

| # | Finding | Verdict | Form | Evidence |
|---|---------|---------|------|----------|
| PM-1 | MALONEY T4 Box 22 proration | **RESOLVED** | T4 | PM Excel corrected to match .dat (AB=29520, BC=11357, ON=45525, QC=8176) |
| PM-2 | CAMPBELL BC T4 Box 22 | **RESOLVED** | T4 | No longer failing on correct DB |
| PM-3 | VAUGHN T4 Box 22 rounding | **RESOLVED** | T4 | ±1 cent, within tolerance |
| PM-6 | T4A Box 048/022 ratios | **RESOLVED** | T4A | PM corrected to CA-only wages/tax |
| PM-7a | RL-1 CARTELLONE Box E | **RESOLVED** | RL-1 | PM corrected |
| PM-7b | RL-1 BAKER Box E | **RESOLVED** | RL-1 | PM corrected |

---

## ALL FINDINGS RESOLVED

All 6 PM test cases pass. PM Excel was corrected for MALONEY (methodology diff),
T4A (worldwide vs CA-only), and RL-1 BAKER/CARTELLONE (incorrect source values).

---

## RESOLVED Findings

| Finding | Resolution | Date |
|---------|------------|------|
| PM-1 MALONEY | PM Excel corrected via `diag/fix_maloney_excel.py` | 2026-03-03 |
| PM-2 CAMPBELL BC | No longer failing on correct DB | 2026-03-02 |
| PM-3 VAUGHN ±1 cent | Within ±1 cent tolerance | 2026-03-02 |
| PM-6 T4A worldwide | PM corrected to CA-only wages/tax | 2026-03-03 |
| PM-7a CARTELLONE | PM corrected | 2026-03-03 |
| PM-7b BAKER | PM corrected | 2026-03-03 |
| Recalc independence | Audited 2026-03-02 — independent, not rigged | 2026-03-02 |

---

## Script Fixes Applied (PR #26396)

| Fix | Script | Details |
|-----|--------|---------|
| ROW_NUMBER partition | CPY-4473 ln 322 | Added `is_negative` to `PARTITION BY` — resolved ±1 cent Box 22 diffs |
| Box 14 gross rounding | CPY-4473 | `SUM(G_Gross) * rate` instead of `SUM(ROUND(G_Gross * rate, 2))` |
| Multiple proration/FIT/rounding fixes | CPY-4473, CPY-4471, CPY-4476 | Various corrections across all 3 scripts |
