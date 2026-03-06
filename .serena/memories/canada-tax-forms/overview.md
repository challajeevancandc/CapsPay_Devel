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

## RL-1 Slip Number Fixes (SPEC-15 + SPEC-16) — IMPLEMENTED (2026-03-05)
- SPEC-15: Revenue Quebec Modulus 7 check digit: 9th digit = `base8 % 7` (cycles 0-6, never >6)
- SPEC-16: `@P_Starting_Slip_Number` param for cross-EOR continuity; IDENTITY replaced with CTE+computed `slipNumber`; field 69 (mag) = field 77 (ppr); outputs `next_starting_slip_number`
- Tests: `test_rl1_slip_number.py` (9/9), `test_rl1_slip_continuity.py` (6/6) — all passing

## PM Test Status (2026-03-03) — ALL 6/6 PASSING