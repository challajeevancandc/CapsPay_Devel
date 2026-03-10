# 1042-S Gap Analysis — CPY-3552

**Status:** PAUSED — waiting to resume after sequence number fix
**Script:** `Scripts/Year_End_Scripts/2025/CPY-3552 Generate 1042 data export.sql`
**Date:** 2026-03-05

## 10 Findings

| # | Severity | Finding | Action |
|---|----------|---------|--------|
| 1 | CRITICAL | SSN pattern to Employee_Type_Id | Replace SSN LIKE with Employee_Type_Id IN (3, 13) (NRAWV, NRA30) |
| 2 | CRITICAL | Unique Form ID format wrong | Current has hyphens, 15 chars. IRS requires exactly 10 digits numeric only |
| 3 | BUG | Box 13C uses eor.Addr_Line_2 instead of addr.Addr_Line_2 | Mix of recipient/EOR address |
| 4 | MODERATE | #fake table obsolete with Employee_Type_Id approach | Remove, simplify zero-tax filter |
| 5 | MODERATE | Fake SSNs in Box 13E | Clarify handling |
| 6 | VERIFY | Box 12B WA code = 15 (Corporation) | Confirm with tax team |
| 7 | VERIFY | Box 13F codes 16 (Individual) / 15 (Corp) | Already correct |
| 8 | VERIFY | Income Code 23 (Other Income) | IRS warns overuse; confirm intentional |
| 9 | INFO | Hardcoded 2025 in identifier string | Use @P_Pay_Year instead |
| 10 | INFO | No amended return support | OK for now |

## Key Facts
- Employee_Type_Id: NRAWV=3, NRA30=13 (from EmployeeType.java)
- Tax_Type_Id 13181 = 30% NRA federal withholding
- Script splits into individuals (Box 13F=16) vs loan-out corps (Box 13F=15)
- Gross from 3 sources: Tc_Timecard_Gross, Tc_Expense, Tc_Other_Pay (US only)
- IRS Unique Form Identifier: exactly 10 digits, numeric, not recipient TIN

## Next Steps (when resumed)
1. Get user decisions on VERIFY items (5, 6, 8)
2. Write SPEC for 1042-S changes
3. TDD workflow