# T4, T4A, and RL-1 Calculation Logic Specification

**Version:** 1.8
**Date:** 2026-03-03
**Status:** DRAFT - ISSUES IDENTIFIED (Main script: 0 of 18 fixed. Claude standalone scripts: fixes applied, PR #26396)
**Script:** `CPY-2685_Canada_Data_Extracts.sql`
**Claude Scripts:** `Scripts/Year_End_Scripts/2025/Claude/` (CPY-4473 T4, CPY-4471 T4A, CPY-4476 RL-1)
**Equifax FMO:** `FMO23_Dec2023v2 1.xlsx`

---

## Table of Contents

| Document | Sections | Description |
|----------|----------|-------------|
| [Overview & Definitions](SPEC_01_Overview_And_Definitions.md) | 1, 2, 3 | Plain-language overview, regulatory sources, form definitions |
| [T4 Calculation Logic](SPEC_04_T4_Calculation.md) | 4 | Per-province T4 logic: Box 10, Box 14, Box 22, FIT proration, Quebec PIT zeroing |
| [T4A Calculation Logic](SPEC_05_T4A_Calculation.md) | 5 | Single-slip-per-corporation T4A: Box 048, Box 022, PAN, ISSUE-1 corrected SQL |
| [RL-1 Calculation Logic](SPEC_06_RL1_Calculation.md) | 6 | Quebec-only RL-1: Box A, Box E, T4/RL-1 relationship, data sourcing differences |
| [Implementation: Architecture & Java](SPEC_07a_Architecture_And_Java.md) | 7.1-7.2 | System architecture, Java tax calculation pipeline, stored procedures |
| [Implementation: SQL Pipeline P1-P5](SPEC_07b_SQL_Pipeline_P1_P5.md) | 7.3 (P1-P5) | Timecard selection, tax collection, gross details, FIT proration, tax aggregation |
| [Implementation: SQL Pipeline P6-P9](SPEC_07c_SQL_Pipeline_P6_P9.md) | 7.3 (P6-P9) | Province mapping, final grouping, common fields, output generation |
| [Implementation: Gap Analysis & Refs](SPEC_07d_Gap_Analysis_And_References.md) | 7.4-7.8 | T4A gap analysis (ISSUE-1), tax collection issues, DB/SP/Java references |
| [FMO23: Common & T4 Fields](SPEC_08a_Common_And_T4_Fields.md) | 8.1-8.3 | FMO23 rules, common fields (pos 1-800), T4 form-specific fields (pos 801-1553) |
| [FMO23: T4A, RL-1 & Balancing](SPEC_08b_T4A_RL1_Balancing.md) | 8.4-8.6 | T4A form-specific fields, RL-1 form-specific fields, balancing records |
| [FMO23: Cross-Ref & Validation](SPEC_08c_CrossRef_Validation.md) | 8.7-8.9 | T4/RL-1 cross-references, filing deadlines, T4A .dat file validation results |
| [FMO23: Code-to-Field Mapping](SPEC_08d_Field_Mapping.md) | 8.10.1-8.10.5 | Per-field SQL line mapping for common, T4, T4A, RL-1 fields and balancing records |
| [FMO23: Data Flow & Issues](SPEC_08e_Field_Mapping_Issues.md) | 8.10.6-8.10.8 | Pipeline-to-output data flow, issues found in .dat generation, corrections |
| [Reference](SPEC_09_Reference.md) | 9, 10, 11, 12, 17 | Summary tables, verification, data flow, tax type IDs, filing deadlines |
| [Issues: T4/T4A/RL-1](SPEC_13_Issues.md) | 13, 14 | Issues directly affecting T4/T4A/RL-1 output (ISSUE-A, 1, 2, 3, 9, 10, B, C, D, E, F, G), audit status, recommended fix order |
| [Issues: Other & Overview](SPEC_13b_Issues_Other.md) | 15, 16 | Other issues (ISSUE-4 through ISSUE-12), all-issues overview table with audit status (main + standalone) |
| [Split Scripts Audit](SPEC_14_Split_Scripts_Audit.md) | 17 | Audit of T4A (`cpy-4471`) and RL-1 (`cpy-4476`) split scripts — carried-over issues, new regressions (N1-N8) |
| [RL-1 Slip Number Check Digit](SPEC_15_RL1_Slip_Number_CheckDigit.md) | 18 | Revenue Quebec Modulus 7 check digit for RL-1 slip numbers — IDENTITY seed fix + computed 9th digit |
| [RL-1 Continuous Slip Numbering](SPEC_16_RL1_Dual_EOR_Sequential_Slips.md) | 19 | Parameterized starting slip number so EOR 3 continues from EOR 1's last number |

---

## Key Tax Type IDs

| ID | Code | Description |
|----|------|-------------|
| 13319 | `80-000-0000-FIT-000` | Canada Federal Income Tax |
| 13330 | `91-000-0000-PIT-000` | Quebec Provincial Income Tax |
| 13320-13332 | `81-93-*-PIT-000` | Provincial Income Taxes (AB, BC, MB, NB, NL, NT, NS, NU, ON, PE, SK, YT) |

## PANs (Payroll Account Numbers)

| EOR | T4/RL-1 | T4A |
|-----|---------|-----|
| CAPS (Eor_Id=1) | `808872808RP0002` | `808872808RP0001` |
| PAI (Eor_Id=3) | `808871404RP0002` | `808871404RP0001` |

## Script Pipeline

```
#timecards → #tax_timecards → #gross_details → #gross_tch → #taxes_by_type → #taxes_province → #taxes → output
```
