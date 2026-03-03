← [Back to Master TOC](SPEC_00_MASTER.md)

## 13. Issues Affecting T4, T4A, and RL-1 Output

These issues directly affect the correctness of T4, T4A, and/or RL-1 data.

> **Audit 2026-02-28:** All 3 scripts verified (main `CPY-2685`, T4A standalone `cpy-4471`, RL-1 standalone `cpy-4476`). **ZERO existing issues have been fixed.** 3 new issues found in standalone scripts (ISSUE-13, 14, 15).

### ISSUE-1: T4A Generates Multiple Slips Per Corporation Instead of One Combined Slip
**Severity: HIGH | Affects: T4A**
**Script lines: 453-536 (#taxes_province, #taxes), 1055-1057 (T4A output JOIN)**
**Audit 2026-02-28: OPEN** — Main ln 1055-57, T4A standalone ln 790-92: both still JOIN on `Eor_Employee_Id`

**Problem:**
The `#taxes` table groups by `Eo_Eor_Employee.Eor_Employee_Id` and `Pr_Tax_Type.State` (province). For T4A, the output JOIN is:
```sql
FROM #commonfields c
    JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id
```
This produces one output row per `(Eor_Employee_Id, State)` combination. If a corporation (loan-out) has:
- Employee A worked in ON and BC → 2 rows
- Employee B worked in ON → 1 row
- Result: **3 T4A slips** instead of 1

Per Felicia's CRA confirmation and CRA T4A guide: **T4A should be 1 form per corporation, all provinces combined.**

**Root Cause:**
- The entire pipeline uses `Eo_Eor_Employee.Eor_Employee_Id` as the grouping key
- There is no aggregation by `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id` (the corporation identifier from `Eo_Eor_Loan_Out_Corp`)
- Province-level grouping (appropriate for T4) is also applied to T4A where it shouldn't be

**Proposed Fix:**
For T4A format only, introduce a corporation-level aggregation step:

1. **After `#taxes` is populated**, add a new temp table `#taxes_t4a_corp` that aggregates by corporation:
```sql
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #taxes_t4a_corp;

    SELECT tmp.Eor_Loan_Out_Corp_Id,
           t.pan,
           -- No State grouping for T4A
           SUM(t.grossTaxableForCAFIT) AS grossTaxableForCAFIT,
           SUM(t.incomeTax) AS incomeTax
    INTO #taxes_t4a_corp
    FROM #taxes t
        JOIN #tmp tmp
            ON tmp.Eor_Employee_Id = t.Eor_Employee_Id
    GROUP BY tmp.Eor_Loan_Out_Corp_Id,
             t.pan;
END
```

2. **Modify the `#commonfields` query** for T4A to use `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id` as the key instead of `Eo_Eor_Employee.Eor_Employee_Id`. Use `SELECT DISTINCT` on corporation fields (`Eo_Eor_Loan_Out_Corp.Fed_Id` as BN, `Eo_Eor_Loan_Out_Corp.Corp_Name`, `Eo_Eor_Loan_Out_Corp.Addr_Line_1` etc.).

3. **Modify the T4A output section** (lines 923-1084) to JOIN on `Eo_Eor_Loan_Out_Corp.Eor_Loan_Out_Corp_Id` instead of `Eo_Eor_Employee.Eor_Employee_Id`:
```sql
FROM #commonfields_t4a c   -- corporation-level common fields
    JOIN #taxes_t4a_corp t
        ON t.Eor_Loan_Out_Corp_Id = c.Eor_Loan_Out_Corp_Id
```

4. **Modify the T4A summary** (lines 1058-1084) to use `#taxes_t4a_corp` totals.

**Impact:** T4A fixed-width output and raw data output sections both need updating.

---

### ISSUE-2: Tax_Type_Id 9074 (Legacy Canadian FWT) Causes Incorrect Province Allocation
**Severity: MEDIUM | Affects: T4, T4A, RL-1** (depends on whether 9074 records exist for 2025 tax year)
**Script lines: 182-184 (inclusion), 451-480 (#taxes_province grouping)**
**Audit 2026-02-28: OPEN** — Main ln 182-83, T4A standalone ln 146-47: `OR pt.Tax_Type_Id = 9074` still present. RL-1 standalone N/A (uses `pt.Tax_Type_Id = 13330` only).

**Problem:**
Tax_Type_Id 9074 is a **legacy non-Symmetry Canadian Federal Withholding Tax**:
- In `Pr_Tax_Type`: Country = `'US'` (set by mass update script `#15902_1`)
- In `Pr_Tax_Type`: State = likely a **US state code** (not a Canadian province)
- In `Pr_Tax_Non_Symmetry`: `Is_Deleted = 1` (inactive since September 2015)
- Tax_Type code is NOT `'80-000-0000-FIT-000'` (it's a US SIT-format code)

The script explicitly includes it:
```sql
WHERE (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)
```

In `#taxes_province`, 9074 rows join to `Pr_Tax_Type` and get 9074's State value (a US state). Since the WHERE clause only excludes `'80-000-0000-FIT-000'`, 9074 passes through and creates a **phantom province entry with a US state code** in the output.

**Scenarios:**
1. If NO `Ps_Eor_Tax` records exist with Tax_Type_Id=9074 for 2025: No impact (non-Symmetry rule deleted in 2015)
2. If historical records DO exist: Incorrect province entries with US state codes would appear on T4/T4A/RL-1

**Proposed Fix:**
**Option A (Recommended - Remove 9074):** Since the non-Symmetry rule is deleted/inactive since 2015 and replaced by Symmetry's 13319 (`80-000-0000-FIT-000`), remove the `OR pt.Tax_Type_Id = 9074` clause:
```sql
-- BEFORE (line 182-184):
AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)

-- AFTER:
AND pt.Country = 'CA'
```

**Option B (Conservative - Validate first):**
Before removing, run a validation query to check if any 2025 records exist:
```sql
SELECT COUNT(*)
FROM CapsPay.Ps_Eor_Tax tax
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE tax.Tax_Type_Id = 9074
      AND ps.Pay_Year = YEAR(GETDATE()) - 1
      AND tax.Is_Deleted = 0;
```
If count = 0, proceed with Option A. If count > 0, investigate WHY records exist for a deleted non-Symmetry rule and handle them appropriately (likely by mapping them to the Symmetry FIT 13319 or excluding them).

---

### ISSUE-3: Potential Duplicate Tax Records Due to Pr_Invoice Join
**Severity: HIGH | Affects: T4, T4A, RL-1** (if multiple invoices per invoice group exist)
**Script lines: 126-184 (`#tax_timecards` query)**
**Audit 2026-02-28: OPEN** — Main ln 162-64, T4A standalone ln 137-39, RL-1 standalone ln 138-40: `Pr_Invoice` JOIN still present in all 3 scripts.

**Problem:**
The `#tax_timecards` query includes this join:
```sql
JOIN CapsPay.Pr_Invoice inv
    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
       AND inv.Is_Deleted = 0
```

`Pr_Invoice` has a **1:N relationship** with `Pr_Invoice_Group` (confirmed by FK definition and table schema). If an invoice group has N active invoices, **every tax record is duplicated N times**.

The query does NOT use `SELECT DISTINCT` and there is no deduplication. Downstream aggregations (`SUM`) would multiply tax amounts by the number of invoices.

Example: If Invoice_Group_Id=100 has 2 invoices:
- Each `Ps_Eor_Tax` row for that group's timecards appears twice
- `#taxes_by_type` SUM would double the amounts
- Box 14 and Box 22 would be inflated by 2x

**Proposed Fix:**
**Option A (Recommended - Remove unnecessary join):** The `Pr_Invoice` table is not needed in the `#tax_timecards` query. None of its columns are used in the SELECT. Remove it:
```sql
-- REMOVE these lines (162-164):
-- JOIN CapsPay.Pr_Invoice inv
--     ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
--        AND inv.Is_Deleted = 0
```

**Option B (If Invoice is needed for filtering):** If the join was intentional (e.g., to ensure only invoice groups with invoices are included), change to `EXISTS`:
```sql
AND EXISTS (
    SELECT 1 FROM CapsPay.Pr_Invoice inv
    WHERE inv.Invoice_Group_Id = ig.Invoice_Group_Id
          AND inv.Is_Deleted = 0
)
```

**Validation query** to check if duplicates currently exist:
```sql
SELECT Timecard_Header_Id, Tax_Type_Id, COUNT(*) AS cnt
FROM (
    -- paste the full #tax_timecards query here
) t
GROUP BY Timecard_Header_Id, Tax_Type_Id
HAVING COUNT(*) > 1;
```

---

### ISSUE-9: Missing Is_Deleted = 0 Filters on 5 Table JOINs
**Severity: MEDIUM | Affects: T4, T4A, RL-1**
**Script lines: 32, 82, 443-445, 476-478, 500-501**
**Audit 2026-02-28: OPEN** — All 5 gaps remain in main script. T4A standalone: 3 gaps (Ps_Pay_Sheet in Phase 1, ln 428 Pr_Tax_Type, ln 452 Eo_Eor_Employee). RL-1 standalone: 3 gaps (Ps_Pay_Sheet in Phase 1, ln 337 Pr_Tax_Type, ln 361 Eo_Eor_Employee).

**Problem:**
Five JOINs to CapsPay tables with `Is_Deleted` columns are missing the `AND [alias].Is_Deleted = 0` filter. Soft-deleted records could be included in tax calculations and output.

| Gap | Phase | Line(s) | Table (alias) | Risk |
|-----|-------|---------|---------------|------|
| D1 | Phase 1 INSERT #1 | 32 | `Ps_Pay_Sheet` (ps) | Deleted pay sheets included in #timecards |
| D2 | Phase 1 INSERT #2 | 82 | `Ps_Pay_Sheet` (ps) | Same as D1 for expense timecards |
| D3 | Phase 5 Part 2 | 443-445 | `Pr_Tax_Type` (pt) | Deleted tax types matched in FIT proration |
| D4 | Phase 6 | 476-478 | `Pr_Tax_Type` (pt) | Deleted tax types in province mapping |
| D5 | Phase 7 (#tmp) | 500-501 | `Eo_Eor_Employee` (emp) | Deleted employees in #tmp → #commonfields |

**Note:** All other JOINs in the script (22 total) correctly include `Is_Deleted = 0`. These 5 are the exceptions.

**Proposed Fix:**
Add the missing filter to each JOIN:
```sql
-- D1 (line 32): FROM CapsPay.Ps_Pay_Sheet ps → add:
    AND ps.Is_Deleted = 0
-- D2 (line 82): same pattern
    AND ps.Is_Deleted = 0
-- D3 (lines 443-445): JOIN Pr_Tax_Type pt ON ... AND pt.Country = 'CA' → add:
    AND pt.Is_Deleted = 0
-- D4 (lines 476-478): JOIN Pr_Tax_Type pt ON pt.Tax_Type_Id = t.Tax_Type_Id → add:
    AND pt.Is_Deleted = 0
-- D5 (lines 500-501): JOIN Eo_Eor_Employee emp ON ... → add:
    AND emp.Is_Deleted = 0
```

---

### ISSUE-10: No Test Employee Exclusion
**Severity: MEDIUM | Affects: T4, T4A, RL-1**
**Script lines: entire script (no filter exists)**
**Audit 2026-02-28: OPEN** — No test employee filtering in any of the 3 scripts.

**Problem:**
The script has **zero test employee filtering**. Any employee with `Eo_Eor_Employee_Master.Last_Name = 'TEST'` would appear on tax forms as a real recipient.

**Why Phase 2 alone is NOT sufficient:**
The pipeline has two parallel data paths that both feed into `#taxes`:
1. **Tax path:** `#timecards` → Phase 2 (`#tax_timecards`) → `#taxes_by_type` Part 1
2. **Gross path:** `#timecards` → `#tch` → `#gross_tch` → `#taxes_by_type` Part 2 (UNION ALL)

Filtering only Phase 2 blocks the tax path but the gross path bypasses Phase 2 entirely. A test employee would still flow through `#gross_tch` into Phase 5 Part 2 with `prorated_fit = NULL`, producing `#taxes` rows with `grossTaxableForCAFIT = Timecard_Gross` (non-zero) and `incomeTax = 0`. Combined with `#commonfields` (also unfiltered), the test employee appears on a real T4 form.

**Proposed Fix:**
Filter at **Phase 1** (`#timecards`, lines 26-74 and 76-124) — the single entry point for BOTH paths. Requires adding a JOIN to `Eo_Eor_Employee_Master` in both INSERT blocks:
```sql
-- Add to both Phase 1 INSERT blocks (after the Eo_Eor_Employee JOIN):
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
-- Add to both WHERE clauses:
    AND UPPER(empm.Last_Name) != 'TEST'
```
Phase 2 should ALSO have the filter (belt-and-suspenders) since it already joins `empm`.

---

## 14. Issues Summary (T4/T4A/RL-1) — Main Script

| # | Issue | Severity | Affects | Lines | Status |
|---|-------|----------|---------|-------|--------|
| A | T4A Recipient BN = payer's PAN | **CRITICAL** | T4A | 1015 | **OPEN** |
| 1 | T4A multi-slip per corp instead of one | HIGH | T4A | 453-536, 1055-1057 | **OPEN** |
| 3 | Pr_Invoice join causing duplicates | HIGH | T4, T4A, RL-1 | 126-184 | **OPEN** |
| 9 | Missing Is_Deleted=0 on 5 JOINs | MEDIUM | T4, T4A, RL-1 | 32, 82, 443, 476, 500 | **OPEN** |
| 10 | No test employee exclusion | MEDIUM | T4, T4A, RL-1 | 26-74, 76-124 | **OPEN** |
| F | SIN always zeroes on T4/RL-1 | MEDIUM | T4, RL-1 | 825, 1192 | **OPEN** |
| 2 | Tax_Type_Id 9074 phantom province | MEDIUM | T4, T4A, RL-1 | 182-184, 451-480 | **OPEN** |
| B | Individual names on T4A | MEDIUM | T4A | data issue | **OPEN** |
| D | T4A/RL-1 missing ISO country JOIN | LOW | T4A, RL-1 | 1055, 1225 | **OPEN** |
| E | Payer Foreign Country blank (FMO23 req) | LOW | All | 987, 802, 1150 | **OPEN** |
| G | CPP/EI exempt hardcoded 'X' on T4 | LOW | T4 | 826-827 | **OPEN** |
| C | Zero-dollar T4A slip | LOW | T4A | data issue | **OPEN** |

### Recommended Fix Order
1. **ISSUE-A** first (Recipient BN) — CRITICAL CRA compliance, simplest fix
2. **ISSUE-N2** (T4A standalone Box 048 = $0) — CRITICAL, standalone unusable
3. **ISSUE-3** third (Pr_Invoice duplicate) — highest data accuracy impact, simple fix
4. **ISSUE-9** fourth (Is_Deleted gaps) — 5+ missing filters, all one-line additions
5. **ISSUE-10** fifth (test employee) — prevents test data in forms
6. **ISSUE-1** sixth (T4A grouping) — CRA compliance, most complex fix
7. **ISSUE-N5/N6** (RL-1 standalone Box A source) — data consistency
8. **ISSUE-F** eighth (SIN) — verify data source, then populate
9. **ISSUE-2** ninth (9074 legacy tax) — validate data first, then remove
10. Remaining issues (B, C, D, E, G) — as time permits

Continued in:
- [SPEC_13b — Other Issues & Overview](SPEC_13b_Issues_Other.md)
- [SPEC_14 — Split Scripts Audit](SPEC_14_Split_Scripts_Audit.md) (ISSUE-N1 through N8 — standalone-specific issues)

---
