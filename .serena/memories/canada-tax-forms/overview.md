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

## CRITICAL: recalc_queries.py IS BROKEN — MUST BE REWRITTEN
- Current recalc queries MIMIC script SQL logic instead of being independent
- This makes test_calc_*.py tests USELESS — they just verify script == script
- Recalc MUST be derived from CRA BUSINESS RULES, not from script code
- When rewriting: start from "what does CRA require?" not "what does the script do?"

## PM Test Findings (investigated 2026-03-02)
- PM-2: CAMPBELL BC T4 Box 22 3.38x → PM WRONG (gave PIT-only, missing prorated FIT)
- PM-6: T4A 9TWENTYFOUR 4x, ARIKA 5.1x → PM WRONG (used worldwide wages, not CA-only)
- PM-7: RL-1 CARTELLONE 1.4x ≈ exchange rate → INVESTIGATE (possible double conversion)
- PM-7: RL-1 BAKER 1.03x → INVESTIGATE (small overcount)

## Key IDs
- Tax_Type_Id 13319 = Canada FIT (80-000-0000-FIT-000)
- Tax_Type_Id 13330 = Quebec PIT (91-000-0000-PIT-000) - zeroed for T4/T4A
- Tax_Type_Id 9074 = Legacy non-Symmetry Canadian FWT (inactive since 2015)
- Employee_Type_Id 2 = Corporation/loan-out (T4A recipients)
