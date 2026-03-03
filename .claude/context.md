# CAPSPay - Canada Year-End Tax Forms

## Project Status: ACTIVE - Investigation Complete, No Fixes Applied

### What This Is
Spec documentation for T4, T4A, and RL-1 Canadian tax form generation via Equifax FMO23 fixed-width .dat files.

### Current State
- **Spec version:** 1.6 (split into 14 files under `specs/canada-year-end/`)
- **Master TOC:** `specs/canada-year-end/SPEC_00_MASTER.md`
- **Main SQL script:** `Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql` (1,265 lines)
- **No code fixes applied yet** — all issues documented in spec only

### CRITICAL RULE: No Hardcoded Values — Always Calculate
- **NEVER use hardcoded values** — always calculate or derive from data
- If a value can be computed from existing data, it MUST be computed
- This applies to SQL scripts, Java code, and all spec proposals
- Examples: tax year boundaries, date ranges, thresholds — all must be derived from parameters or data

### CRITICAL RULE: "Current SQL" = De-Facto Current Code
- **"Current SQL" sections in specs must ALWAYS reflect exactly what the code is today** — never what it should be
- Only "Corrected" / "Fix" / "Proposed" sections show the desired state
- If a convention (e.g., `Is_Deleted = 0`, test employee exclusion) is missing from the current code, that is documented as a gap — the "Current SQL" is NOT modified to include it
- This rule applies to ALL spec files without exception

### Key Architecture
- SQL pipeline: `#timecards → #tax_timecards → #gross_details → #gross_tch → #taxes_by_type → #taxes_province → #taxes → output`
- Java orchestration calls stored procedures for tax calculation
- Output: fixed-width .dat files per Equifax FMO23 spec (T4=1553 bytes, T4A=1447 bytes, RL-1=1884 bytes per record)

### Outstanding Issues (Priority Order)
1. **ISSUE-A** (CRITICAL) — Recipient BN has payer's PAN instead of corporation's BN
2. **ISSUE-3** (HIGH) — Pr_Invoice JOIN creates duplicate records
3. **ISSUE-1** (HIGH) — T4A generates per-employee instead of per-corporation
4. **ISSUE-F** (MEDIUM) — SIN always zeroes on T4/RL-1
5. **ISSUE-2** (MEDIUM) — Legacy Tax_Type_Id 9074 phantom province
6. Remaining: B, C, D, E, G — lower priority

### Hooks
- PostToolUse file-size-guard: blocks file writes over 300 lines
