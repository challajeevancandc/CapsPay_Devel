# CAPSPay - Canada Year-End Tax Forms

## Project Status: ACTIVE — Script Fixes Done, Next: Other System Discrepancies

### Current State
- **Spec version:** 1.8 (14 files under `specs/canada-year-end/`)
- **Master TOC:** `specs/canada-year-end/SPEC_00_MASTER.md`
- **Claude scripts:** `Scripts/Year_End_Scripts/2025/Claude/` (CPY-4473 T4, CPY-4471 T4A, CPY-4476 RL-1)
- **PR #26396:** `feature/canada-year-end-specs` → `devel` (all fixes + test suite)
- **PM audit:** v5, 6/6 passing. All findings resolved.
- **Recalc queries:** Audited, independent, `is_negative` fix applied 2026-03-03.

### Outstanding Issues (Main Script CPY-2685 — NOT yet fixed)
1. **ISSUE-A** (CRITICAL) — Recipient BN has payer's PAN instead of corporation's BN
2. **ISSUE-3** (HIGH) — Pr_Invoice JOIN creates duplicate records
3. **ISSUE-1** (HIGH) — T4A generates per-employee instead of per-corporation
4. **ISSUE-9** (MEDIUM) — Missing Is_Deleted=0 on 5 JOINs
5. **ISSUE-10** (MEDIUM) — No test employee exclusion
6. Remaining: 2, B, C, D, E, F, G — see SPEC_13_Issues.md

### Key Architecture
- SQL pipeline: `#timecards → #tax_timecards → #gross_details → #gross_tch → #taxes_by_type → #taxes_province → #taxes → output`
- Output: fixed-width .dat files per Equifax FMO23 spec
- Remote: Azure DevOps (`castandcrew.visualstudio.com`), use `az repos` for PRs

### Manual Deduction Exception (16 employees)
- 16 employees had tax deductions (Deduction_Class_Id=13) entered without income — known data error.
- Their deductions must still appear on T4 Box 22, but Box 14=0 is expected (no income).
- Employee list: `specs/canada-year-end/manual_deductions.txt`
- Config constant: `MANUAL_DED_ONLY_EMPLOYEES` in `tests/canada-year-end-validation/config.py`
- **Script** (CPY-4473): explicit employee ID filter in `#paysheet_T4` UNION ALL and second INSERT into `#tax_pay_sheets_T4`; `#tmp_T4` includes these employees via UNION with `#tax_pay_sheets_T4`.
- **Recalc** (`recalc_queries.py`): `_manual_ded_tax()` explicitly filters by `MANUAL_DED_ONLY_EMPLOYEES`.
- **Tests** (`test_calc_t4.py`): 5 tests skip/exclude these employees via `manual_ded_only_names` fixture.

### Critical Rules
- "Current SQL" in specs = exactly what the main script code is today
- PM tolerance: ±1 cent per individual value
- Recalc must be independent from scripts (CRA business logic, not script mimicking)
- No hardcoded values — always calculate or derive from data

### Hooks
- PostToolUse file-size-guard: blocks file writes over 300 lines