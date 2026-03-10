# CAPSPay - Canada Year-End Tax Forms

## Project Status: ACTIVE — Report Fix Package Complete, PR #26432 Pending

### Current State
- **Branch:** `feature/canada-year-end-specs`
- **PR #26432:** Manual deductions for all employees + report V03 fix (pending review)
- **All tests passing** (recalc + PM, 2026-03-04)
- **Report fix package:** `tests/canada-year-end-validation/report-fix-package/`

### Outstanding Issues (Main Script CPY-2685 — NOT yet fixed)
1. **ISSUE-A** (CRITICAL) — Recipient BN has payer's PAN instead of corporation's BN
2. **ISSUE-3** (HIGH) — Pr_Invoice JOIN creates duplicate records
3. **ISSUE-1** (HIGH) — T4A generates per-employee instead of per-corporation
4. **ISSUE-9** (MEDIUM) — Missing Is_Deleted=0 on 5 JOINs
5. **ISSUE-10** (MEDIUM) — No test employee exclusion
6. Remaining: 2, B, C, D, E, F, G — see SPEC_13_Issues.md

### Key Architecture
- SQL pipeline: `#timecards -> #tax_timecards -> #gross_details -> #taxes_by_type -> #taxes_province -> #taxes -> output`
- Output: fixed-width .dat files per Equifax FMO23 spec
- Remote: Azure DevOps (`castandcrew.visualstudio.com`), use `az repos` for PRs

### Manual Deduction Handling
- Manual deductions (Deduction_Class_Id=13) now collected for ALL employees (no employee filter)
- `MANUAL_DED_ONLY_EMPLOYEES` config constant still used by test_cra_compliance.py and conftest.py
- 16 employees have deductions without income — known data error, Box 14=0 expected

### Critical Rules
- "Current SQL" in specs = exactly what the main script code is today
- PM tolerance: +/-1 cent per individual value
- Recalc must be independent from scripts (CRA business logic)
- **ALWAYS FOLLOW BUSINESS LOGIC, NOT WHAT CURRENT SCRIPT DOES** ⭐⭐⭐ PLATINUM RULE — Tests and recalc implement CORRECT business logic. Current script may be WRONG. Never copy script behavior into tests.
- **NEVER RIG TESTS TO MATCH THE SCRIPT** ⭐⭐⭐ PLATINUM RULE — Tests must ONLY be based on required business logic. NEVER adjust tests to make a broken script pass. If tests fail, FIX THE SCRIPT, not the tests.
- Azure DevOps for PRs: `az repos pr create/update`

### Hooks
- PostToolUse file-size-guard: blocks file writes over 300 lines
- Quality gate flags T-SQL UPDATE FROM JOIN and DROP TABLE IF EXISTS as false positives — ignore