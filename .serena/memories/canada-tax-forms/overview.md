# Canada Tax Forms T4/T4A/RL-1 - Investigation Summary

## Spec File
`Scripts/Year_End_Scripts/2025/SPEC_T4_T4A_RL1_Calculation_Logic.md`

## Main Script
`Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql` (1,265 lines)

## Business Rules
- T4: One slip per province per employee. Box 14=province wages, Box 22=federal(prorated)+provincial tax (except QC where federal only)
- T4A: One slip per corporation (all provinces combined). Box 048=total fees, Box 022=federal+all PIT except QC
- RL-1: Quebec only. Box A=QC wages, Box E=QC provincial tax

## Critical Issues (No Fixes Applied Yet)
1. ISSUE-1 (HIGH): T4A generates per-employee per-province instead of one per corporation
2. ISSUE-2 (MEDIUM): Tax_Type_Id 9074 (legacy, inactive) may create phantom US state entries
3. ISSUE-3 (HIGH): Pr_Invoice 1:N join duplicates all tax records

## Recommended Fix Order: ISSUE-3 → ISSUE-1 → ISSUE-2

## Key IDs
- Tax_Type_Id 13319 = Canada FIT (80-000-0000-FIT-000)
- Tax_Type_Id 13330 = Quebec PIT (91-000-0000-PIT-000) - zeroed for T4/T4A
- Tax_Type_Id 9074 = Legacy non-Symmetry Canadian FWT (inactive since 2015)
- Employee_Type_Id 2 = Corporation/loan-out (T4A recipients)
