# CAPSPay - Canada Year-End Tax Forms

## Project Status: ACTIVE — PM Audit in Progress, Waiting for PM Corrections

### What This Is
Spec documentation for T4, T4A, and RL-1 Canadian tax form generation via Equifax FMO23 fixed-width .dat files.

### Current State
- **Spec version:** 1.6 (split into 14 files under `specs/canada-year-end/`)
- **Master TOC:** `specs/canada-year-end/SPEC_00_MASTER.md`
- **Claude scripts:** `Scripts/Year_End_Scripts/2025/Claude/` (CPY-4473 T4, CPY-4471 T4A, CPY-4476 RL-1)
- **PM audit:** v4, 4 passed / 2 failed. Waiting for PM to correct their values.
- **Recalc queries:** Audited 2026-03-02 — independent, not rigged.

### PM Audit Summary (2026-03-02, v4)
| Finding | Verdict | Action |
|---------|---------|--------|
| PM-1 MALONEY T4 Box 22 | PM methodology diff | PM to correct (per-pay-sheet vs global proration) |
| PM-2 CAMPBELL | RESOLVED | No longer failing on correct DB |
| PM-3 VAUGHN | RESOLVED | Within ±1 cent tolerance |
| PM-6 T4A worldwide | PM WRONG | PM used worldwide, not CA-only |
| PM-7a CARTELLONE RL-1 | PM WRONG | DB=$450.42, PM=$322.00. Script correct. |
| PM-7b BAKER RL-1 | PM WRONG | DB=$123.70, PM=$120.00. Script correct. |

### PM Test Tolerance
- ±1 cent per individual value (all forms)
- Implemented in `pm_helpers.py`: `abs(dat_val - expected) > 1`

### CRITICAL RULE: No Hardcoded Values — Always Calculate
- **NEVER use hardcoded values** — always calculate or derive from data
- If a value can be computed from existing data, it MUST be computed

### CRITICAL RULE: "Current SQL" = De-Facto Current Code
- **"Current SQL" sections in specs must ALWAYS reflect exactly what the code is today**
- Only "Corrected" / "Fix" / "Proposed" sections show the desired state

### Key Architecture
- SQL pipeline: `#timecards → #tax_timecards → #gross_details → #gross_tch → #taxes_by_type → #taxes_province → #taxes → output`
- Java orchestration calls stored procedures for tax calculation
- Output: fixed-width .dat files per Equifax FMO23 spec (T4=1553 bytes, T4A=1447 bytes, RL-1=1884 bytes per record)

### Recalc Queries — Audited Independent (2026-03-02)
- `tests/canada-year-end-validation/recalc_queries.py` — audited against CRA business rules
- **NOT rigged** to match script results. Same data source, different SQL calculation path.
- T4 Box 14: INDEPENDENT (uses gross tables directly, not Amount_Calculated_On)
- T4 Box 22: INDEPENDENT (per-pay-sheet FIT proration via temp tables = correct CRA business logic)
- T4A Box 048: INDEPENDENT (direct gross aggregation by Eor_Loan_Out_Corp_Id)
- T4A Box 022: Uses `(pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)` — data model constraint, NOT script copying. Corporation tax records stored under 9074 which has Country='US' in Pr_Tax_Type. No other path to access them.
- RL-1 Box A: INDEPENDENT (same as T4 Box 14 with QC filter)
- RL-1 Box E: Necessarily similar (only one way to sum QC PIT = Tax_Type_Id 13330)
- Prior-year exclusion (`_pye()`): CRA business requirement — DO NOT REMOVE

### Outstanding Issues (Priority Order)
1. **ISSUE-A** (CRITICAL) — Recipient BN has payer's PAN instead of corporation's BN
2. **ISSUE-3** (HIGH) — Pr_Invoice JOIN creates duplicate records
3. **ISSUE-1** (HIGH) — T4A generates per-employee instead of per-corporation
4. **ISSUE-F** (MEDIUM) — SIN always zeroes on T4/RL-1
5. **ISSUE-2** (MEDIUM) — Legacy Tax_Type_Id 9074 phantom province
6. Remaining: B, C, D, E, G — lower priority

### Hooks
- PostToolUse file-size-guard: blocks file writes over 300 lines