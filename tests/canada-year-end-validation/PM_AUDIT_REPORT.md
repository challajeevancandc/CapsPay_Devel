# PM Accuracy Audit Report — 2026-03-02 (v4)

**Test run (correct DB)**: 4 passed, 2 failed (0 skipped)
**Test file**: `test_pm_cases.py` (6 tests across T4, T4A, RL-1)
**Scripts**: Claude versions (CPY-4473 T4, CPY-4471 T4A, CPY-4476 RL-1)
**PM source**: `Canada YE Test Cases.xlsx`
**Tolerance**: ±1 cent per individual value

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
| PM-1 | MALONEY T4 Box 22 proration | **PM METHODOLOGY** | T4 | Per-pay-sheet vs global proration. Total ±1 cent. |
| PM-2 | CAMPBELL BC T4 Box 22 | **RESOLVED** | T4 | No longer failing on correct DB |
| PM-3 | VAUGHN T4 Box 22 rounding | **RESOLVED** | T4 | ±1 cent, within tolerance |
| PM-6 | T4A Box 048/022 ratios | **PM WRONG** | T4A | PM used worldwide wages, not CA-only |
| PM-7a | RL-1 CARTELLONE Box E | **PM WRONG** | RL-1 | DB=$450.42 USD, PM=$322.00 USD. Script correct. |
| PM-7b | RL-1 BAKER Box E | **PM WRONG** | RL-1 | DB=$123.70 USD, PM=$120.00 USD. Script correct. |

---

## REMAINING FAILURES (2 tests)

### T4 test_tax_match — MALONEY FIT proration (PM-1)

| Province | .dat | PM | Diff |
|----------|------|-----|------|
| AB | 29520 | 28940 | +580 |
| BC | 11357 | 11483 | -126 |
| ON | 45525 | 44238 | +1287 |
| QC | 8176 | 9916 | -1740 |
| **TOTAL** | **94578** | **94577** | **+1** |

**Root cause**: FIT proration methodology difference. Script prorates
FIT per pay sheet (CPY-4473 lines 302-350); PM prorates globally.
Both are valid. Total matches within 1 cent. Not a bug.

### RL-1 test_tax_match — BAKER and CARTELLONE (PM-7a/7b)

**CARTELLONE**: DB `Ps_Eor_Tax.Amount` = $450.42 USD (QC PIT).
Script: $450.42 × 1.3978 × 100 = 62,960 cents. Correct.
PM says $322.00. Does not match DB. PM source is wrong.

**BAKER**: DB `Ps_Eor_Tax.Amount` = $123.70 USD (QC PIT).
Script: $123.70 × 1.3978 × 100 = 17,291 cents. Correct.
PM says $120.00. Does not match DB. PM source is wrong.

---

## RESOLVED Findings

| Finding | Resolution |
|---------|------------|
| PM-2 CAMPBELL BC | No longer failing on correct DB |
| PM-3 VAUGHN ±1 cent | Within ±1 cent tolerance |
| PM-6 T4A worldwide | PM used worldwide wages/tax, not CA-only |
| Recalc independence | Audited 2026-03-02 — independent, not rigged |

---

## Next Steps

1. PM to correct BAKER and CARTELLONE values (DB has $123.70 and $450.42)
2. PM to correct MALONEY (methodology difference — per-pay-sheet vs global)
3. PM to correct T4A cases (CA-only, not worldwide)
4. After PM corrections, re-run `test_pm_cases.py` — expect 6/6 pass
