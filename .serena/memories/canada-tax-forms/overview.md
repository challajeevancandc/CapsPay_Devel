# Canada Tax Forms T4/T4A/RL-1 - Investigation Summary

## Spec File
`Scripts/Year_End_Scripts/2025/SPEC_T4_T4A_RL1_Calculation_Logic.md`

## Main Script
`Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql` (1,265 lines)

## Business Rules
- T4: One slip per province per employee. Box 14=province wages, Box 22=federal(prorated)+provincial tax (except QC where federal only)
- T4A: One slip per corporation (all provinces combined). Box 048=total fees, Box 022=federal+all PIT except QC
- RL-1: Quebec only. Box A=QC wages, Box E=QC provincial tax

## Critical Issues — ALL FIXED in Claude Scripts
1. ISSUE-1 (T4A per-employee): FIXED — Claude CPY-4471 groups by Eor_Loan_Out_Corp_Id
2. ISSUE-2 (Tax_Type_Id 9074): FIXED — Claude CPY-4471 corrected tax filter
3. ISSUE-3 (Pr_Invoice duplication): FIXED — Zero Pr_Invoice JOINs in all 3 Claude scripts

## Recalc Queries — AUDITED AND INDEPENDENT (2026-03-03)
- `recalc_queries.py` audited against CRA business rules, `is_negative` proration fix applied
- `test_calc_*.py` tests ARE valid — they verify script output against independent recalculation
- All recalc tests passing (Box 14, Box 22, T4A, RL-1)

## PM Test Status (2026-03-03) — ALL 6/6 PASSING
- All PM findings resolved. Excel corrected for MALONEY, T4A corps, RL-1 BAKER/CARTELLONE.
- PR #26396 merged to `devel` with all fixes.
- See `tests/canada-year-end-validation/PM_AUDIT_REPORT.md` for full details.

## Manual Deduction Exception (16 employees)
- 16 employees had Deduction_Class_Id=13 deductions entered without income (known data error).
- Employee list: `specs/canada-year-end/manual_deductions.txt`
- Config: `MANUAL_DED_ONLY_EMPLOYEES` in config.py
- Script (CPY-4473): explicit ID filter in #paysheet_T4 UNION ALL + second INSERT into #tax_pay_sheets_T4
- Recalc: `_manual_ded_tax()` explicitly filters by the 16 IDs from config
- Tests: 5 tests skip these employees via `manual_ded_only_names` fixture

## Key IDs
- Tax_Type_Id 13319 = Canada FIT (80-000-0000-FIT-000)
- Tax_Type_Id 13330 = Quebec PIT (91-000-0000-PIT-000) - zeroed for T4/T4A
- Tax_Type_Id 9074 = Legacy non-Symmetry Canadian FWT (inactive since 2015)
- Employee_Type_Id 2 = Corporation/loan-out (T4A recipients)
