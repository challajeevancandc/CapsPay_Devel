← [Back to Master TOC](SPEC_00_MASTER.md)

## 15. Other Issues (Not Directly Affecting T4/T4A/RL-1 Output)

These are code quality, dead code, or broader system issues that do not directly change T4/T4A/RL-1 amounts but should be addressed for maintainability or investigated for completeness.

> **Audit 2026-02-28:** All issues in this file verified across all 3 scripts. **ZERO issues fixed.** See also [SPEC_14](SPEC_14_Split_Scripts_Audit.md) for 8 standalone-specific issues (N1-N8).

### ISSUE-4: #CAFIT Table Created But Never Used (Dead Code)
**Severity: LOW**
**Script lines: 483-489**
**Audit 2026-02-28: OPEN** — Present in all 3 scripts: main ln 483-89, T4A standalone ln 435-41, RL-1 standalone ln 344-50.

**Problem:**
```sql
DROP TABLE IF EXISTS #CAFIT;
CREATE TABLE #CAFIT
(
    Eor_Employee_Id INT,
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);
```
This table is created but there is **no INSERT INTO #CAFIT** and **no SELECT FROM #CAFIT** anywhere in the script. It appears to be leftover from an earlier version of the script.

**Proposed Fix:**
Remove the dead code (lines 483-489):
```sql
-- DELETE lines 483-489 (DROP TABLE IF EXISTS #CAFIT; CREATE TABLE #CAFIT ...)
```

---

### ISSUE-5: #taxes_province.rownum Calculated But Never Used (Dead Code)
**Severity: LOW**
**Script line: 473**
**Audit 2026-02-28: OPEN** — Present in all 3 scripts: main ln 473, T4A standalone ln 425, RL-1 standalone ln 334.

**Problem:**
```sql
ROW_NUMBER() OVER (PARTITION BY t.Eor_Employee_Id ORDER BY pt.State) AS rownum
```
This `rownum` is generated in `#taxes_province` but is never referenced downstream. The `#taxes` INSERT only selects `Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax` - it does not use `rownum`.

Note: There IS a meaningful `rownum` in `#gross_tch` (used for FIT proration rounding adjustment at line 396). This `#taxes_province.rownum` is a different, unused field.

**Proposed Fix:**
Remove the unused column from `#taxes_province`:
```sql
-- BEFORE (line 473):
ROW_NUMBER() OVER (PARTITION BY t.Eor_Employee_Id ORDER BY pt.State) AS rownum

-- AFTER: Remove this line entirely
```

---

### ISSUE-6: Non-Symmetry Taxes Calculated on Invoice Total May Not Be Captured
**Severity: MEDIUM** (requires data validation)
**Related SP: `CapsPay.insert_non_symmnetry_taxes_calc_on_invoice_total`**
**Audit 2026-02-28: DEAD CODE** — SP is never called from Java (0 matches in `CapsPay/src/`), never called from SQL (only match is its own CREATE). INSERT is commented out. Even if called, it just returns `1 AS isSuccess` with no side effects. Safe to ignore or delete.

**Problem:**
The stored procedure `insert_non_symmnetry_taxes_calc_on_invoice_total` calculates taxes from the `Pr_Tax_Non_Symmetry` / `Pr_Tax_Non_Symmetry_Location` tables. However:
- The INSERT INTO `Tc_Timecard_Billing_Tax` is **commented out** (lines 176-213)
- The SP only does a SELECT and returns `isSuccess = 1`
- It does NOT write to `Ps_Eor_Tax`

If there are active non-Symmetry Canadian tax rules (beyond the deleted 9074), their calculated amounts may not be persisted anywhere. The year-end script reads from `Ps_Eor_Tax`, so unpersisted non-Symmetry taxes would be **missing from T4/T4A/RL-1**.

**Proposed Fix:**
1. **Verify** whether any active (`Is_Deleted=0`, `Is_Active=1`) non-Symmetry tax rules exist for Country='CA':
```sql
SELECT * FROM CapsPay.Pr_Tax_Non_Symmetry
WHERE Country = 'CA' AND Is_Deleted = 0 AND Is_Active = 1;
```
2. If active CA non-Symmetry rules exist, determine where their calculated amounts are stored and whether the year-end script needs to capture them.
3. If the commented-out INSERT was intentional (e.g., billing taxes not relevant to year-end), document this decision.

---

### ISSUE-7: Exchange Rate Hardcoded, Disconnected from DB, Potential Mismatch
**Severity: MEDIUM** (rate disconnection + precision mismatch + unconditional conversion)
**Script lines: 7 (declaration), 131-132 (tax amounts), 305 (wage amounts)**
**Audit 2026-02-28: OPEN** — Hardcoded in all 3 scripts: main ln 7, T4A standalone ln 6, RL-1 standalone ln 6. All use `1.3978`.

**Problem — Three Concerns:**

**7a. Hardcoded constant, not read from DB:**
The rate `@Us_To_CA_exchange_rate DECIMAL(8,4) = 1.3978` is a hardcoded script parameter. The operator must manually edit it before each year-end run. The system has a proper `CapsPay.Currency_Exchange_Rates` table (managed via UI at System > Currency Exchange, schema: `Iso_Country_Id`, `Exchange_Rate DECIMAL(5,2)`, `Versus_Iso_Country_Id`) but the year-end script does not use it.

**7b. Rate disconnection from pay calc pipeline:**
The Java pay calculation pipeline (`PayCalcServiceImpl.calculateCanadaTaxes`, line 102) reads the rate dynamically from the DB:
- `payCalcDAO.getCurrencyExchangeRate("USD", "CAD")` → queries `Currency_Exchange_Rates` via `payCalcSqlMap.xml`
- Multiplies USD wages by DB rate before sending to GTN/Symmetry (lines 184-280)
- Divides GTN results back by DB rate before storing in `Ps_Eor_Tax` as USD (lines 422-425)

The year-end script then reads `Ps_Eor_Tax` (USD) and multiplies by the hardcoded rate. If the year-end rate differs from the DB rate used during payroll, amounts won't match.

**Precision mismatch:** DB table stores `Exchange_Rate DECIMAL(5,2)` (2 decimal places, e.g., `1.44`). Script uses `DECIMAL(8,4)` (4 decimal places, `1.3978`). These cannot match even if both are set to the "same" rate.

**7c. Unconditional USD assumption:**
All amounts are unconditionally multiplied — no currency check. If any amounts are already in CAD, they would be double-converted.

**Proposed Fix:**
1. **Replace hardcoded parameter** with a lookup from `CapsPay.Currency_Exchange_Rates`:
```sql
DECLARE @Us_To_CA_exchange_rate DECIMAL(8, 4);
SELECT @Us_To_CA_exchange_rate = cer.Exchange_Rate
FROM CapsPay.Currency_Exchange_Rates cer
    JOIN CapsPay.Sys_Iso_Country src ON src.Iso_Country_Id = cer.Iso_Country_Id
    JOIN CapsPay.Sys_Iso_Country vs ON vs.Iso_Country_Id = cer.Versus_Iso_Country_Id
WHERE src.Currency_Code = 'USD' AND vs.Currency_Code = 'CAD';
```
2. **Verify** whether the system stores all amounts in USD (if YES, unconditional conversion is correct; if NO, add currency check)
3. **Consider precision:** If the DB table's DECIMAL(5,2) is insufficient for year-end, either increase the column precision or accept the rounding difference

---

### ISSUE-8: Prior-Year Adjustment Exclusion Relies Only on Timecard Chain, Not Invoice Group Flags
**Severity: MEDIUM** (current logic may work but is fragile)
**Script lines: 64-74, 114-124 (Phase 1 `#timecards` NOT EXISTS subquery)**
**Audit 2026-02-28: OPEN** — No `Is_Prior_Year_W2` filter in any of the 3 scripts.

**Problem:**
The script excludes prior-year adjustments using a `NOT EXISTS` subquery that traces the `Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id` chain:
```sql
AND NOT EXISTS (
    SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
        JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
    WHERE tcho.Is_Deleted = 0
          AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
          AND pso.Pay_Year < @P_Year
);
```

This relies on:
1. `Timecard_Header_Adjusted_From_Id` being correctly set on ALL replacement timecards
2. The original timecard's `Ps_Pay_Sheet.Pay_Year` being from a prior year
3. The original timecard and pay sheet not being soft-deleted

**Available but unused flags on `Pr_Invoice_Group`:**

| Column | Type | Default | Purpose |
|--------|------|---------|---------|
| `Is_Prior_Year_W2` | BIT | 0 | Set to 1 for prior-year W2/tax form reissues |
| `Is_Adjusted_Pre_Close_W2` | BIT | 0 | Set to 1 for pre-close year-end adjustments |
| `Is_Check_Reissue` | BIT | 0 | Set to 1 for any check reissue |

These flags are set during the void/reissue process:
- SP `usp_reissue_check_prior_year_timecards` creates `Tc_Timecard_Header_Adjustment` records with `Is_Check_Reissue = 1` and `Adjustment_Type = 'REISSUE_CHECK_PRIOR'`
- Java `PreInvoiceAuditServiceImpl` backdates `Pr_Invoice_Group.Pay_Date` to Dec 31 of the original year
- `CheckPrintDaoImpl` respects `Is_Prior_Year_W2` (skips pay date update when flag = 1)

**The script does NOT check any of these flags.** Adding `Is_Prior_Year_W2` as a filter on `Pr_Invoice_Group` would provide a more direct and reliable exclusion that doesn't depend on the timecard adjustment chain being intact.

**Proposed Fix:**
Add to the Phase 1 WHERE clause (both INSERT blocks):
```sql
AND ISNULL(ig.Is_Prior_Year_W2, 0) = 0
```

This should be used IN ADDITION to the existing `NOT EXISTS` (belt-and-suspenders approach), not as a replacement. The `NOT EXISTS` catches adjustments based on the timecard chain; `Is_Prior_Year_W2` catches them based on the invoice group flag.

**Validation query** (check if any 2025 invoice groups have the flag set):
```sql
SELECT ig.Invoice_Group_Id, ig.Pay_Date, ig.Is_Prior_Year_W2, ig.Is_Check_Reissue,
       ig.Is_Adjusted_Pre_Close_W2
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Deleted = 0
      AND ig.Eor_Id IN (1, 3)
      AND ig.Is_Prior_Year_W2 = 1
      AND EXISTS (
          SELECT 1 FROM CapsPay.Ps_Pay_Sheet ps
          WHERE ps.Invoice_Group_Id = ig.Invoice_Group_Id
                AND ps.Pay_Year = YEAR(GETDATE()) - 1 AND ps.Is_Deleted = 0
      );
```

---

### ISSUE-11: Box 14/048/A Sourced from Tax Engine Base, Not Raw Gross Wages
**Severity: LOW** (spec documentation accuracy — no expected data impact)
**Affects: SPEC_04 section 4.3, SPEC_05 section 5.2, SPEC_06 section 6.2**
**Audit 2026-02-28: RESOLVED** — Spec documentation corrected. No code change needed.

**Problem:**
The spec sections for Box 14 (T4), Box 048 (T4A), and Box A (RL-1) originally described these fields as sourced from the raw gross wage tables (`Tc_Timecard_Gross.G_Gross`, `Tc_Expense.Expense_Amount`, `Tc_Other_Pay.Other_Pay_Total_Gross`). This was **incorrect**.

The actual primary source is `Ps_Eor_Tax.Amount_Calculated_On` — the taxable base the Symmetry tax engine calculated on:

**Phase 2** (lines 126-184) — the primary source:
```sql
tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On  -- line 131
```

**Phase 5 Part 1** (lines 421-431) — passes it through to `#taxes_by_type`:
```sql
SELECT Eor_Employee_Id, t.Tax_Type_Id,
       Amount_Calculated_On AS Amount_Calculated_On,   -- ← from #tax_timecards
       CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00 ELSE t.Amount END AS Amount
FROM #tax_timecards t
```

**Phase 5 Part 2** (lines 433-446) — FALLBACK, only contributes when `prorated_fit IS NULL`:
```sql
SELECT gt.Eor_Employee_Id, pt.Tax_Type_Id,
       CASE WHEN gt.prorated_fit IS NULL THEN gt.Timecard_Gross ELSE 0 END,  -- ← Fallback only
       ISNULL(gt.prorated_fit, 0.00) AS prorated_fit
FROM #gross_tch gt JOIN CapsPay.Pr_Tax_Type pt ON gt.Work_State = pt.State AND pt.Country = 'CA'
WHERE @P_format != 'RL-1'   -- ← EXCLUDED for RL-1 (so Box A = 100% from Ps_Eor_Tax)
```

**Phase 6** (line 471) — final aggregation:
```sql
SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT   -- ← This becomes Box 14 / Box 048 / Box A
```

**Risk:** `Ps_Eor_Tax.Amount_Calculated_On` went through a USD→CAD→USD round-trip in Java pay calc (multiply by DB rate, send to Symmetry, divide result by DB rate). Rounding during this conversion could cause minor differences vs. original gross wages. In practice, expected to be negligible.

**Fix:** Spec sections corrected to reflect the actual data source. No code change proposed.

---

### ISSUE-12: Output Uses CAST AS INT (Truncation) Instead of ROUND
**Severity: LOW** (no practical impact for DECIMAL(36,2) data, but not best practice)
**Script lines: 829, 830, 1011, 1013, 1171, 1175**
**Affects: SPEC_04 sections 4.3/4.4, SPEC_05 sections 5.2/5.3, SPEC_06 sections 6.2/6.3**
**Audit 2026-02-28: OPEN** — CAST pattern present in all 3 scripts. Spec corrected to show actual code.

**Problem:**
All 6 monetary output fields in the .dat file convert dollars-and-cents to integer cents using `CAST(CAST(value * 100 AS INT) AS VARCHAR(N))`. This truncates toward zero rather than rounding to nearest integer.

**Actual code (all 6 output fields):**
```sql
-- T4 Box 14 (line 829), Box 22 (line 830):
RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10)
RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10)
-- T4A Box 048 (line 1013), Box 022 (line 1011):
RIGHT(REPLICATE('0', 11) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(11)), 11)
RIGHT(REPLICATE('0', 11) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(11)), 11)
-- RL-1 Box A (line 1171), Box E (line 1175):
RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10)
RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10)
```

**Why no practical impact currently:** The source columns (`grossTaxableForCAFIT`, `incomeTax`) are stored in `#taxes` as DECIMAL(36,2). Multiplying DECIMAL(36,2) by 100 produces an exact integer — no fractional part to truncate. So `CAST AS INT` and `ROUND` yield identical results.

**Why still worth noting:** If upstream precision ever changes (e.g., exchange rate multiplication produces >2 decimal places before the final `#taxes` INSERT), `CAST AS INT` would silently truncate rather than round. Using `ROUND` is safer practice.

**Proposed Fix:**
Replace `CAST(CAST(value * 100 AS INT) AS VARCHAR(N))` with `CAST(ROUND(value * 100, 0) AS INT)` wrapped in the same `RIGHT(REPLICATE(...) + CAST(... AS VARCHAR(N)), N)` pattern on all 6 output lines.

**Fix:** Spec Output .dat lines corrected to show actual code (CAST, not ROUND). ISSUE-12 markers added to SPEC_04, SPEC_05, SPEC_06.

---

## 16. All Issues Overview (Audited 2026-02-28)

### Main Script Issues

| # | Issue | Severity | Affects | Status |
|---|-------|----------|---------|--------|
| **A** | **T4A Recipient BN = payer's PAN** | **CRITICAL** | T4A | **OPEN** |
| **1** | T4A multi-slip per corp | HIGH | T4A | **OPEN** |
| **3** | Pr_Invoice join causing duplicates | HIGH | T4, T4A, RL-1 | **OPEN** |
| **9** | Missing Is_Deleted=0 on 5+ JOINs | MEDIUM | T4, T4A, RL-1 | **OPEN** |
| **10** | No test employee exclusion | MEDIUM | T4, T4A, RL-1 | **OPEN** |
| **F** | SIN always zeroes on T4/RL-1 | MEDIUM | T4, RL-1 | **OPEN** |
| **2** | Tax_Type_Id 9074 phantom province | MEDIUM | T4, T4A, RL-1 | **OPEN** |
| **B** | Individual names on T4A | MEDIUM | T4A | **OPEN** |
| 6 | Non-Symmetry taxes not persisted | MEDIUM | No (dead code) | **DEAD CODE** |
| 7 | Exchange rate hardcoded | MEDIUM | T4, T4A, RL-1 | **OPEN** |
| 8 | Prior-year exclusion fragile | MEDIUM | Possibly | **OPEN** |
| **D** | T4A/RL-1 missing ISO country JOIN | LOW | T4A, RL-1 | **OPEN** |
| **E** | Payer Foreign Country blank | LOW | All | **OPEN** |
| **G** | CPP/EI exempt hardcoded 'X' on T4 | LOW | T4 | **OPEN** |
| **C** | Zero-dollar T4A slip | LOW | T4A | **OPEN** |
| 4 | #CAFIT dead code | LOW | No | **OPEN** |
| 5 | #taxes_province.rownum dead code | LOW | No | **OPEN** |
| 12 | Output uses CAST not ROUND | LOW | No (exact) | **OPEN** |
| 11 | Box 14/048/A source documentation | LOW | Spec only | **RESOLVED** |

### Standalone Script Issues (see [SPEC_14](SPEC_14_Split_Scripts_Audit.md))

| # | Issue | Severity | Script | Status |
|---|-------|----------|--------|--------|
| **N2** | `Amount_Calculated_On = 0` → Box 048 = $0 | **CRITICAL** | T4A | **OPEN** |
| **N5** | `Amount_Calculated_On = 0` → Box A wrong source | **CRITICAL** | RL-1 | **OPEN** |
| **N1** | `Work_State = ''` kills Part 2 JOIN | HIGH | T4A | **OPEN** |
| **N6** | Part 2 included (was excluded for RL-1) | HIGH | RL-1 | **OPEN** |
| **N3** | Hardcoded `9074 AS Tax_Type_Id` | MEDIUM | T4A | **OPEN** |
| N4 | Duplicate `recipientLastName` column | LOW | T4A | **OPEN** |
| N7 | Commented-out debug code | LOW | RL-1 | **OPEN** |
| N8 | Duplicate `recipientLastName` column | LOW | RL-1 | **OPEN** |

**Totals:** 25 OPEN (17 main + 8 standalone), 1 RESOLVED (ISSUE-11 spec-only), 1 DEAD CODE (ISSUE-6).

---
