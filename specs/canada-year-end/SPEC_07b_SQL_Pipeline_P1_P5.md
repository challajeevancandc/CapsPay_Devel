← [Back to Master TOC](SPEC_00_MASTER.md)

### 7.3 Year-End Data Extract Pipeline (SQL Script)

**File:** `Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql` (1,265 lines)

**Parameters (lines 4-8):**

| Parameter | Type | Default | Purpose |
|-----------|------|---------|---------|
| `@P_Year` | INT | 2025 | Tax year |
| `@P_format` | VARCHAR(10) | 'RL-1' | Form type: 'T4', 'T4A', or 'RL-1' |
| `@P_Eor_Id` | INT | 3 | EOR company (1=CAPS, 3=PAI) |
| `@Us_To_CA_exchange_rate` | DECIMAL(8,4) | 1.3978 | Annual USD→CAD rate — see ISSUE-7 |
| `@P_Raw_Data` | BIT | 1 | 1=return raw data, 0=return .dat file |

**Exchange Rate (`@Us_To_CA_exchange_rate`):** **Hardcoded constant** manually edited before each run — NOT read from the DB. The system has `CapsPay.Currency_Exchange_Rates` (UI: System > Currency Exchange) used by Java pay calc at runtime, but the year-end script ignores it. Script rate and DB rate are independent — see ISSUE-7 (Section 15) for full analysis: conversion flow, precision mismatch (DB DECIMAL(5,2) vs script DECIMAL(8,4)), rate disconnection risk.
#### Phase 1: Timecard Selection (lines 20-124) → `#timecards`

**Purpose:** Collect all `Timecard_Header_Id` values for the given year, EOR, and employee type.

**Two INSERT blocks:**
1. **Lines 26-74:** Timecards with `Tc_Timecard_Gross` (taxable wages)
2. **Lines 76-124:** Timecards with `Tc_Expense` (expenses)

**Join chain (with DB table names):**
```
Ps_Pay_Sheet (ps)
  → Pr_Invoice_Group (ig)       ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    → Tc_Timecard_Header (tch)  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
      → Tc_Timecard_Gross (tcg) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  [Block 1]
      → Tc_Expense (tcg)        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  [Block 2]
        → Cl_Project_Location (projloc) ON projloc.Project_Location_Id = tcg.Project_Location_Id
  ← Eo_Eor_Employee (emp)       ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
```

**Key filters:**
- `ps.Pay_Year = @P_Year` — `Ps_Pay_Sheet.Pay_Year` — Only current tax year
- `ig.Eor_Id = @P_Eor_Id` — `Pr_Invoice_Group.Eor_Id` — Specific EOR
- `ig.Is_Sent_To_Accounting = 1` — `Pr_Invoice_Group.Is_Sent_To_Accounting` — Only finalized invoices
- `projloc.Country = 'CA'` — `Cl_Project_Location.Country` — Only Canadian work locations
- `emp.Employee_Type_Id = 2` / `!= 2` — `Eo_Eor_Employee.Employee_Type_Id` — T4A vs T4/RL-1
- `NOT EXISTS` subquery (lines 64-74): Excludes prior-year adjustments (see detail below)

**Prior-Year Adjustment Exclusion (NOT EXISTS, lines 64-74):**

The `NOT EXISTS` subquery prevents prior-year reissue timecards from appearing in the current year's data. Logic:
```
For each 2025 timecard (tch):
  1. Check if tch.Timecard_Header_Adjusted_From_Id is set (non-NULL = this is an adjustment)
  2. Look up the ORIGINAL timecard (tcho) via that FK
  3. Check if the original's Ps_Pay_Sheet.Pay_Year < @P_Year (i.e., prior year)
  4. If yes → EXCLUDE this timecard from #timecards
```

| Scenario | Adjusted_From_Id | Original Pay_Year | Result |
|----------|-----------------|-------------------|--------|
| Regular timecard (not an adjustment) | NULL | N/A | INCLUDED (no match in subquery) |
| Same-year adjustment (2025 → 2025) | Set | 2025 | INCLUDED (Pay_Year not < @P_Year) |
| Prior-year reissue (2024 → 2025) | Set | 2024 | EXCLUDED (Pay_Year < @P_Year) |

**Gap:** This logic relies solely on `Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id`. It does NOT use `Pr_Invoice_Group.Is_Prior_Year_W2` which is a purpose-built flag for this exact scenario. See ISSUE-8 in Section 15 and Section 3.6 of SPEC_01.

**Gap:** `Ps_Pay_Sheet` (ps) is missing `AND ps.Is_Deleted = 0` in both Phase 1 INSERT blocks (lines 32, 82). All other JOINed tables have the filter. See ISSUE-9.

**Gap:** No test employee exclusion. Phase 1 does not join `Eo_Eor_Employee_Master` and has no `Last_Name != 'TEST'` filter. Since Phase 1 is the single entry point for both the tax path AND the gross path, the filter MUST be here — Phase 2 alone is insufficient. See ISSUE-10.

**Current SQL** (Block 1 — taxable wages, lines 26-74):
```sql
-- Lines 26-74: Timecards with Tc_Timecard_Gross (taxable wages)
INSERT INTO #timecards (Timecard_Header_Id)
SELECT DISTINCT tch.Timecard_Header_Id
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND ((@P_format = 'T4A' AND emp.Employee_Type_Id = 2)
        OR (@P_format != 'T4A' AND emp.Employee_Type_Id != 2))
      AND ig.Is_Sent_To_Accounting = 1
      AND projloc.Country = 'CA'
      AND NOT EXISTS (
          SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
              JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tcho.Is_Deleted = 0
                AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                AND pso.Pay_Year < @P_Year);
```
Block 2 (lines 76-124) is identical but joins `Tc_Expense` instead of `Tc_Timecard_Gross`.

**Note:** `Tc_Other_Pay` timecards are NOT collected in Phase 1 but ARE collected later in Phase 3 (gross details). This means a timecard that ONLY has Other Pay (no Gross and no Expense) would be missed entirely.

#### Phase 2: Tax Collection (lines 126-184) → `#tax_timecards`

**Purpose:** Collect all tax amounts from `Ps_Eor_Tax` for the timecards, converting USD to CAD.

**Schema:** `(Eor_Employee_Id, Employee_Type_Id, Timecard_Header_Id, Tax_Type_Id, Amount_Calculated_On, Amount)`

**Key fields:**
- `tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` — Taxable base in CAD
- `tax.Amount * @Us_To_CA_exchange_rate` — Tax amount in CAD

**Join chain (lines 134-164, with DB table names):**
```
#timecards (t)
  → Tc_Timecard_Header (tch)         ON tch.Timecard_Header_Id = t.Timecard_Header_Id
    → Ps_Pay_Sheet (ps)              ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
      → Pr_Invoice_Group (ig)        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        → Ps_Eor_Tax (tax)           ON tax.Timecard_Header_Id = tch.Timecard_Header_Id  ← PRIMARY DATA
          → Pr_Tax_Type (pt)         ON pt.Tax_Type_Id = tax.Tax_Type_Id
        → Cl_Client (cl)             ON cl.Client_Id = ig.Client_Id        ← UNUSED (cleanup candidate)
        → Pr_Invoice (inv)           ON inv.Invoice_Group_Id = ig.Invoice_Group_Id ← ⚠️ ISSUE-3 (UNUSED, causes duplicates)
      ← Eo_Eor_Employee (emp)        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        → Eo_Eor_Employee_Master (empm) ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
      ← Aa_Employee_Type (emptype)   ON emptype.Employee_Type_Id = ps.Employee_Type_Id ← UNUSED (cleanup candidate)
```

**Current SQL** (lines 126-184):
```sql
-- Lines 126-184: Collect taxes from Ps_Eor_Tax, convert USD→CAD
SELECT emp.Eor_Employee_Id,                                          -- Eo_Eor_Employee.Eor_Employee_Id
       emp.Employee_Type_Id,                                          -- Eo_Eor_Employee.Employee_Type_Id
       tax.Timecard_Header_Id,                                        -- Ps_Eor_Tax.Timecard_Header_Id
       pt.Tax_Type_Id,                                                -- Pr_Tax_Type.Tax_Type_Id
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,  -- USD→CAD
       tax.Amount * @Us_To_CA_exchange_rate AS Amount                               -- USD→CAD
INTO #tax_timecards
FROM #timecards t
    JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted = 0         -- ⚠️ UNUSED
    JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = ps.Employee_Type_Id AND emptype.Is_Deleted = 0  -- ⚠️ UNUSED
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0  -- ⚠️ ISSUE-3: CAUSES DUPLICATES
WHERE ps.Pay_Year = @P_Year AND ig.Eor_Id = @P_Eor_Id
      AND ((@P_format = 'T4A' AND emp.Employee_Type_Id = 2)
        OR (@P_format != 'T4A' AND emp.Employee_Type_Id != 2))
      AND ig.Is_Sent_To_Accounting = 1
      AND UPPER(empm.Last_Name) != 'TEST'                 -- Exclude test employees (Section 3.5)
      AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074);   -- ⚠️ ISSUE-2: 9074 = legacy US tax type
```

**⚠️ ISSUE-3 (lines 162-164): `Pr_Invoice` JOIN causes duplicates**
```sql
-- Lines 162-164 (CURRENT — PROBLEM):
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
           AND inv.Is_Deleted = 0
```
`Pr_Invoice` has a 1:N relationship with `Pr_Invoice_Group` (`Pr_Invoice.Invoice_Group_Id` is FK, not unique). No columns from `Pr_Invoice` are used in the SELECT. This join multiplies every row by the number of active invoices per group.

**Fix:** Remove lines 162-164 entirely. Also remove unused joins:
```sql
-- REMOVE lines 150-152 (Cl_Client — unused):
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0

-- REMOVE lines 159-161 (Aa_Employee_Type — unused):
    JOIN CapsPay.Aa_Employee_Type emptype
        ON emptype.Employee_Type_Id = ps.Employee_Type_Id
           AND emptype.Is_Deleted = 0

-- REMOVE lines 162-164 (Pr_Invoice — causes duplicates):
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
           AND inv.Is_Deleted = 0
```

**Corrected `#tax_timecards` query** (after removing 3 unused JOINs):
```sql
SELECT emp.Eor_Employee_Id, emp.Employee_Type_Id, tax.Timecard_Header_Id, pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,
       tax.Amount * @Us_To_CA_exchange_rate AS Amount
INTO #tax_timecards
FROM #timecards t
    JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year AND ig.Eor_Id = @P_Eor_Id
      AND ((@P_format = 'T4A' AND emp.Employee_Type_Id = 2)
        OR (@P_format != 'T4A' AND emp.Employee_Type_Id != 2))
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Country = 'CA'           -- ← ISSUE-2 fix: removed OR pt.Tax_Type_Id = 9074
      AND UPPER(empm.Last_Name) != 'TEST';  -- ← Exclude test employees (case-insensitive)
```

**⚠️ ISSUE-2 (lines 181-184): Tax_Type_Id 9074 inclusion**
```sql
-- Lines 181-184 (CURRENT — PROBLEM):
      AND (
          pt.Country = 'CA'
          OR pt.Tax_Type_Id = 9074    -- ← Legacy non-Symmetry Canadian FWT
      );
```
`Pr_Tax_Type` record for Tax_Type_Id 9074: Country='US', State=US state code, Is_Deleted=1 (inactive since 2015). Including it via the OR clause creates phantom US state entries in `#tax_timecards`.

**Fix:** Replace lines 181-184 with:
```sql
-- CORRECTED:
      AND pt.Country = 'CA';
```

**Verification query** (run before applying fix to confirm no 2025 data uses 9074):
```sql
SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax tax
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE tax.Tax_Type_Id = 9074
      AND ps.Pay_Year = YEAR(GETDATE()) - 1
      AND tax.Is_Deleted = 0;
-- Expected: 0 (no current-year data uses legacy 9074)
```

#### Phase 3: Gross Details Collection (lines 202-292) → `#gross_details`

**Purpose:** Collect taxable gross amounts from three sources, by work state.

**Schema:** `(Timecard_Header_Id, Eor_Employee_Id, Work_State, G_Gross)`

| Source | Lines | Table | Amount Field | Join to Location |
|--------|-------|-------|-------------|-----------------|
| Taxable wages | 225-245 | `Tc_Timecard_Gross` | `Tc_Timecard_Gross.G_Gross` | `Tc_Timecard_Gross.Project_Location_Id` → `Cl_Project_Location` |
| Expenses | 247-267 | `Tc_Expense` | `Tc_Expense.Expense_Amount` | `Tc_Expense.Project_Location_Id` → `Cl_Project_Location` |
| Other Pay | 269-292 | `Tc_Other_Pay` | `Tc_Other_Pay.Other_Pay_Total_Gross` | `Tc_Timecard_Header.Project_Location_Id` → `Cl_Project_Location` (via header) |

**Key filters for all three:**
- `projloc.Country = 'CA'`
- `Is_Taxable = 1`
- `Work_State = projloc.State` — Ensures work state matches project location state

**Note:** Other Pay joins through `Tc_Timecard_Header` for location (line 288: `projloc.Project_Location_Id = tch.Project_Location_Id`), while Taxable Wages and Expenses join directly from their own `Project_Location_Id`.

#### Phase 4: Gross Aggregation + FIT Proration (lines 295-396) → `#gross_tch`

**Purpose:** Aggregate gross by timecard+employee+work_state, calculate proration ratios, and distribute FIT.

**Step-by-step:**

| Step | Lines | Table | Action |
|------|-------|-------|--------|
| 1 | 295-309 | `#gross_tch` INSERT | `SUM(G_Gross) * @Us_To_CA_exchange_rate` grouped by Timecard, Employee, Work_State |
| 2 | 311-322 | `#gross_tch` UPDATE rownum | `ROW_NUMBER() OVER (PARTITION BY Timecard_Header_Id ORDER BY Work_State)` — orders provinces alphabetically |
| 3 | 324-339 | `#timecard_gross` | Total gross per timecard: `SUM(G_Gross)` |
| 4 | 341-345 | `#gross_tch` UPDATE Timecard_Gross | Copies total timecard gross to each row |
| 5 | 347-351 | `#gross_tch` UPDATE proration | `proration = G_Gross / Timecard_Gross` — proportion of taxable wages in this province |
| 6 | 353-369 | `#fit_tch` | FIT per timecard: `SUM(Amount) WHERE Tax_Type_Id = 13319` from `#tax_timecards` |
| 7 | 371-375 | `#gross_tch` UPDATE Timecard_fit | Copies FIT to each row |
| 8 | 377-379 | `#gross_tch` UPDATE prorated_fit | `prorated_fit = proration * Timecard_fit` |
| 9 | 381-396 | `#gross_tch` UPDATE rounding fix | Adjusts `rownum=1` (first province alphabetically) by `SUM(prorated_fit) - Timecard_fit` difference |

**Example:** Employee has $6,000 taxable wages in ON and $4,000 in BC on same timecard. FIT = $2,000.
- BC: proration = 4000/10000 = 0.40, prorated_fit = 800.00
- ON: proration = 6000/10000 = 0.60, prorated_fit = 1200.00
- BC gets rownum=1 (alphabetical), so any rounding difference applied to BC

#### Phase 5: Tax Aggregation (lines 398-449) → `#taxes_by_type`

**Purpose:** Combine actual taxes from `#tax_timecards` with prorated FIT from `#gross_tch`.

**Schema:** `(Eor_Employee_Id, Tax_Type_Id, Amount_Calculated_On, Amount)`

**Two parts via UNION ALL (lines 408-449):**

**Part 1 (lines 421-431): Actual taxes from `#tax_timecards`**
```sql
SELECT Eor_Employee_Id, t.Tax_Type_Id, Amount_Calculated_On,
       CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00
            ELSE t.Amount
       END AS Amount
FROM #tax_timecards t
```
- **Quebec PIT zeroing (lines 424-430):** Tax_Type_Id 13330 (Quebec PIT) set to 0.00 for T4 and T4A. Preserved for RL-1.

**Part 2 (lines 433-446): Prorated FIT from `#gross_tch`**
```sql
SELECT gt.Eor_Employee_Id, pt.Tax_Type_Id,
       CASE WHEN gt.prorated_fit IS NULL THEN gt.Timecard_Gross ELSE 0 END,
       ISNULL(gt.prorated_fit, 0.00) AS prorated_fit
FROM #gross_tch gt
    JOIN CapsPay.Pr_Tax_Type pt ON gt.Work_State = pt.State AND pt.Country = 'CA'
WHERE @P_format != 'RL-1'
```
- **Excluded for RL-1:** The prorated FIT UNION ALL is skipped when `@P_format = 'RL-1'`. RL-1 only reports Quebec provincial tax (Box E), not federal tax.
- **JOIN to `Pr_Tax_Type` on `#gross_tch.Work_State = Pr_Tax_Type.State`:** Maps each province's prorated FIT to the corresponding `Pr_Tax_Type.Tax_Type_Id`. This is how federal tax gets attributed to the correct province row.
- **Gap:** `Pr_Tax_Type` is missing `AND pt.Is_Deleted = 0` in this JOIN (lines 443-445). See ISSUE-9.

