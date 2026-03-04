← [Back to Master TOC](SPEC_00_MASTER.md)

## 4. T4 Calculation Logic (Per Province)

### 4.1 Core Rule: Separate Slip Per Province
> **CRA RC4120:** "If your employee worked in more than one province or territory in the year, fill out separate T4 slips for each province or territory."

For each employee, generate **one T4 slip per province of employment (POE)** worked during the tax year.

### 4.2 Box 10 - Province of Employment
- The 2-letter provincial abbreviation where the work was performed
- Determined by `Cl_Project_Location.State` where `Cl_Project_Location.Country = 'CA'`
- NOT necessarily where the employer is located or where the employee resides

**Source DB Tables:**

| Column | DB Table.Column | Alias in Script |
|--------|----------------|-----------------|
| Province Code | `Cl_Project_Location.State` | `projloc.State` → `tcg.Work_State` → `#gross_details.Work_State` → `#gross_tch.Work_State` → `#taxes_province.State` → `#taxes.State` |

**Current SQL** — Province flows into `#gross_details` via `Tc_Timecard_Gross.Work_State` (script lines 232-245):
```sql
-- Line 232-245: Taxable wages source (Tc_Timecard_Gross)
SELECT t.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,                              -- ← Tc_Timecard_Gross.Work_State
       tcg.G_Gross
FROM #tch t
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND tcg.Work_State = projloc.State;            -- ← Confirms Work_State = province code
```

**Output .dat** (T4, line 824): `LEFT(t.State, 3)` → FMO23 Field 47 (Province of Employment, pos 827–829)

### 4.3 Box 14 - Employment Income
- **Content:** Total gross taxable income earned **in that specific province**
- **⚠️ ISSUE-11 — Correction:** Box 14 is NOT sourced directly from gross wage tables. The actual primary source is `Ps_Eor_Tax.Amount_Calculated_On` (the tax engine's calculated-on base), converted USD→CAD. Gross tables only contribute as a fallback for timecards without FIT proration (Phase 5 Part 2).
- **Currency:** All USD amounts multiplied by `@Us_To_CA_exchange_rate` (CAD conversion)
- **Actual formula per employee per province:**
  ```
  Box_14 = SUM(Ps_Eor_Tax.Amount_Calculated_On * Rate) + SUM(Gross_fallback_where_prorated_fit_IS_NULL)
  ```
- **Multi-province proration:** When a single timecard spans multiple provinces, taxable wages are already tracked per `Tc_Timecard_Gross.Work_State` in the gross tables

**Source DB Tables (corrected — see ISSUE-11):**

| Source | DB Table.Column | Pipeline Path |
|--------|----------------|---------------|
| Primary: Tax base | `Ps_Eor_Tax.Amount_Calculated_On` | Phase 2 → Phase 5 Part 1 → Phase 6 |
| Fallback: Gross wages | `Tc_Timecard_Gross.G_Gross`, `Tc_Expense`, `Tc_Other_Pay` | Phase 3 → Phase 4 → Phase 5 Part 2 (when `prorated_fit IS NULL`) |
| Province | `Cl_Project_Location.State` via `Work_State` | All sources |
| Exchange Rate | `@Us_To_CA_exchange_rate` | Phase 2 line 131, Phase 4 line 305 |

**Current SQL — Phase 2** (PRIMARY source — `Ps_Eor_Tax.Amount_Calculated_On` converted USD→CAD, lines 126-184):
```sql
-- Lines 126-184: #tax_timecards — taxes from Ps_Eor_Tax, converted to CAD
SELECT emp.Eor_Employee_Id, emp.Employee_Type_Id, tax.Timecard_Header_Id,
       pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,  -- ← PRIMARY Box 14 source
       tax.Amount * @Us_To_CA_exchange_rate AS Amount
INTO #tax_timecards
FROM #timecards t
    JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = ps.Employee_Type_Id AND emptype.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year AND ig.Eor_Id = @P_Eor_Id
      AND ((@P_format = 'T4A' AND emp.Employee_Type_Id = 2) OR (@P_format != 'T4A' AND emp.Employee_Type_Id != 2))
      AND ig.Is_Sent_To_Accounting = 1
      AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074);
```

**Current SQL — Phase 5 Part 1** (flows into `#taxes_by_type`, lines 421-431):
```sql
-- Lines 421-431: Part 1 of UNION ALL — actual taxes from #tax_timecards
SELECT Eor_Employee_Id, t.Tax_Type_Id,
       Amount_Calculated_On AS Amount_Calculated_On,         -- ← Flows to grossTaxableForCAFIT
       CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00
            ELSE t.Amount
       END AS Amount
FROM #tax_timecards t
```

**Current SQL — Phase 3/4** (FALLBACK path — gross tables, feeds Part 2 only when `prorated_fit IS NULL`):
Phase 3 collects raw gross rows from `Tc_Timecard_Gross`, `Tc_Expense`, `Tc_Other_Pay` into `#gross_details` (lines 225-292). Phase 4 aggregates and converts to CAD: `SUM(G_Gross) * @Us_To_CA_exchange_rate` in `#gross_tch` (lines 295-309). Full SQL in section 4.5.
**Current SQL — Phase 6** (aggregate to final `#taxes_province`, lines 453-480):
```sql
-- Lines 453-480: Province-level aggregation with PAN assignment
SELECT t.Eor_Employee_Id,
       CASE WHEN @P_format != 'T4A' THEN
           CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0002' ELSE '808871404RP0002' END
       ELSE
           CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0001' ELSE '808871404RP0001' END
       END AS pan,
       pt.State,
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,  -- ← This becomes Box 14
       SUM(t.Amount) AS incomeTax
INTO #taxes_province
FROM #taxes_by_type t
    JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = t.Tax_Type_Id
WHERE pt.Tax_Type != '80-000-0000-FIT-000'
GROUP BY t.Eor_Employee_Id, pt.State;
```

**Data flow (two paths merge in `#taxes_by_type`):**
- **Part 1 (tax path):** `Ps_Eor_Tax.Amount_Calculated_On` → `#tax_timecards.Amount_Calculated_On` → `#taxes_by_type.Amount_Calculated_On`
- **Part 2 (gross path):** `#gross_details.G_Gross` → `#gross_tch.Timecard_Gross` → `#taxes_by_type.Amount_Calculated_On` (only when `prorated_fit IS NULL`, else 0)
- **Merged:** `#taxes_by_type.Amount_Calculated_On` → `#taxes_province.grossTaxableForCAFIT` → `#taxes.grossTaxableForCAFIT`

**Output .dat** (T4, line 829): `RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10)` → FMO23 Field 52 (Box 14, pos 843–852) — ⚠️ uses CAST truncation, not ROUND (ISSUE-12)

### 4.4 Box 22 - Income Tax Deducted
> **CRA RC4120:** "Report the total income tax you deducted from your employee's income. This includes the federal, provincial (except Quebec), and territorial taxes that apply."

- **For NON-Quebec provinces (AB, BC, MB, NB, NL, NT, NS, NU, ON, PE, SK, YT):**
  ```
  Box_22 = Prorated_Federal_Tax + Provincial_Tax
  ```
  Where:
  - `Prorated_Federal_Tax` = Federal Income Tax (`Ps_Eor_Tax.Amount` where `Pr_Tax_Type.Tax_Type_Id = 13319`) prorated to this province based on the proportion of taxable wages earned in this province vs. total taxable wages
  - `Provincial_Tax` = The actual provincial income tax (`Ps_Eor_Tax.Amount` where `Pr_Tax_Type.Country = 'CA'` and `Pr_Tax_Type.Tax_Type != '80-000-0000-FIT-000'`) calculated by Symmetry for that province

- **For Quebec (QC):**
  ```
  Box_22 = Prorated_Federal_Tax ONLY
  ```
  - **Quebec provincial income tax is EXCLUDED from T4 Box 22**
  - Quebec provincial tax is reported separately on the **RL-1 (Box E)** to Revenu Quebec
  - This is because Quebec administers its own provincial income tax independently from CRA

**Source DB Tables:**

| Component | DB Table.Column | Temp Table Path |
|-----------|----------------|-----------------|
| Federal Income Tax (FIT) | `Ps_Eor_Tax.Amount` where `Tax_Type_Id = 13319` | `#tax_timecards` → `#fit_tch` → `#gross_tch.prorated_fit` → `#taxes_by_type.Amount` (Part 2 UNION ALL) |
| Provincial Income Tax (PIT) | `Ps_Eor_Tax.Amount` where `Pr_Tax_Type.Country = 'CA'` and Tax_Type ≠ FIT | `#tax_timecards` → `#taxes_by_type.Amount` (Part 1) |
| Quebec PIT zeroing | `Pr_Tax_Type.Tax_Type_Id = 13330` | Zeroed in `#taxes_by_type` CASE (lines 424-430) |

**Current SQL — Phase 5** (complete `#taxes_by_type` INSERT — UNION ALL of Part 1 + Part 2, lines 408-449):
```sql
-- Lines 408-449: INSERT INTO #taxes_by_type — combines tax path + gross fallback path
INSERT INTO #taxes_by_type (Eor_Employee_Id, Tax_Type_Id, Amount_Calculated_On, Amount)
SELECT a.Eor_Employee_Id, a.Tax_Type_Id,
       SUM(a.Amount_Calculated_On) AS Amount_Calculated_On,
       SUM(a.Amount) AS Amount                              -- ← SUM across both parts → Box 22
FROM
(
    -- Part 1 (lines 421-431): Actual taxes from #tax_timecards, QC PIT zeroed for T4/T4A
    SELECT Eor_Employee_Id, t.Tax_Type_Id,
           Amount_Calculated_On,                            -- ← flows to grossTaxableForCAFIT (Box 14)
           CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1'
                THEN 0.00                                   -- ← QC PIT ZEROED for T4/T4A
                ELSE t.Amount                               -- ← All other taxes preserved
           END AS Amount
    FROM #tax_timecards t
    UNION ALL
    -- Part 2 (lines 433-446): Prorated FIT distributed by province
    SELECT gt.Eor_Employee_Id,
           pt.Tax_Type_Id,                                  -- ← PIT Tax_Type_Id (maps province → tax type)
           CASE WHEN gt.prorated_fit IS NULL THEN gt.Timecard_Gross ELSE 0 END,  -- ← Gross fallback
           ISNULL(gt.prorated_fit, 0.00) AS prorated_fit    -- ← Prorated FIT → feeds Box 22
    FROM #gross_tch gt
        JOIN CapsPay.Pr_Tax_Type pt ON gt.Work_State = pt.State AND pt.Country = 'CA'
    WHERE @P_format != 'RL-1'                               -- ← EXCLUDED for RL-1
) AS a
GROUP BY a.Eor_Employee_Id, a.Tax_Type_Id;
```

**Result:** In `#taxes_by_type`, for each employee + province:
- The Amount column = SUM of (actual PIT from Part 1) + (prorated FIT from Part 2)
- For Quebec: Amount = 0.00 (zeroed PIT) + prorated FIT = **federal only** ✓
- For non-Quebec: Amount = actual PIT + prorated FIT = **federal + provincial** ✓

**Final aggregation** into `#taxes_province.incomeTax` (lines 471): `SUM(t.Amount)` which combines both parts → becomes Box 22
**Output .dat** (T4, line 830): `RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10)` → FMO23 Field 53 (Box 22, pos 853–862) — ⚠️ ISSUE-12

### 4.5 Federal Tax Proration Logic
Because the Symmetry tax engine calculates a single federal income tax (FIT) amount per timecard (not per province), the FIT must be prorated across provinces when a timecard covers multiple provinces.

```
Proration_Factor(province) = Province_Gross / Total_Timecard_Gross

Prorated_FIT(province) = FIT_Amount * Proration_Factor(province)
```

**Rounding adjustment:** After proration, if the sum of prorated amounts differs from the original FIT due to rounding, the difference is applied to the first province (ordered alphabetically by state code, `rownum = 1`).

**Source DB Tables:**

| Component | DB Table.Column | Temp Table |
|-----------|----------------|------------|
| Province gross taxable wages | `Tc_Timecard_Gross.G_Gross`, `Tc_Expense.Expense_Amount`, `Tc_Other_Pay.Other_Pay_Total_Gross` | `#gross_details` → `#gross_tch.G_Gross` |
| Total timecard gross | Aggregated from `#gross_tch` | `#timecard_gross.G_Gross` → `#gross_tch.Timecard_Gross` |
| Federal tax amount | `Ps_Eor_Tax.Amount` where `Pr_Tax_Type.Tax_Type_Id = 13319` | `#tax_timecards` → `#fit_tch.fit` → `#gross_tch.Timecard_fit` |
| Proration factor | Computed: `G_Gross / Timecard_Gross` | `#gross_tch.proration` |
| Prorated FIT | Computed: `proration * Timecard_fit` | `#gross_tch.prorated_fit` |

**Current SQL — Step-by-step proration** (Phase 4, lines 295-396):
```sql
-- Step 1 (lines 295-309): Aggregate gross per timecard/employee/province, convert USD→CAD
INSERT INTO #gross_tch (Timecard_Header_Id, Eor_Employee_Id, Work_State, G_Gross)
SELECT Timecard_Header_Id, Eor_Employee_Id, Work_State,
       SUM(G_Gross) * @Us_To_CA_exchange_rate AS G_Gross
FROM #gross_details
GROUP BY Timecard_Header_Id, Eor_Employee_Id, Work_State;

-- Step 2 (lines 311-322): Assign province ordering (alphabetical)
UPDATE g SET g.rownum = a.rownum
FROM #gross_tch g
    JOIN (SELECT gt.Timecard_Header_Id, gt.Work_State,
                 ROW_NUMBER() OVER (PARTITION BY Timecard_Header_Id ORDER BY Work_State) AS rownum
          FROM #gross_tch gt) AS a
        ON a.Timecard_Header_Id = g.Timecard_Header_Id AND a.Work_State = g.Work_State;

-- Step 3 (lines 331-339): Total gross per timecard
INSERT INTO #timecard_gross (Timecard_Header_Id, G_Gross)
SELECT gt.Timecard_Header_Id, SUM(gt.G_Gross) AS G_Gross
FROM #gross_tch gt GROUP BY gt.Timecard_Header_Id;

-- Step 4 (lines 341-345): Copy total to each row
UPDATE g SET g.Timecard_Gross = tg.G_Gross
FROM #gross_tch g JOIN #timecard_gross tg ON tg.Timecard_Header_Id = g.Timecard_Header_Id;

-- Step 5 (lines 347-351): Calculate proration factor
UPDATE g SET g.proration = IIF(ISNULL(Timecard_Gross, 0.00) = 0.00, 0.00,
    CONVERT(DECIMAL(20, 2), g.G_Gross) / CONVERT(DECIMAL(20, 2), Timecard_Gross))
FROM #gross_tch g;

-- Step 6 (lines 360-369): Get FIT per timecard from #tax_timecards
INSERT INTO #fit_tch (Timecard_Header_Id, fit)
SELECT t.Timecard_Header_Id, SUM(t.Amount) AS fit
FROM #tax_timecards t
WHERE t.Tax_Type_Id = 13319       -- ← Canada Federal Income Tax (Pr_Tax_Type)
GROUP BY t.Timecard_Header_Id;

-- Step 7 (lines 371-375): Copy FIT to each row
UPDATE g SET g.Timecard_fit = tg.fit
FROM #gross_tch g JOIN #fit_tch tg ON tg.Timecard_Header_Id = g.Timecard_Header_Id;

-- Step 8 (lines 377-379): Calculate prorated FIT
UPDATE g SET g.prorated_fit = CONVERT(DECIMAL(20, 2), proration * g.Timecard_fit)
FROM #gross_tch g;

-- Step 9 (lines 381-396): Rounding adjustment — apply diff to rownum=1 (first province alphabetically)
UPDATE g SET g.prorated_fit = g.prorated_fit - a.diff
FROM #gross_tch g
    JOIN (SELECT n.Timecard_Header_Id,
                 SUM(n.prorated_fit) - n.Timecard_fit AS diff
          FROM #gross_tch o
              JOIN #gross_tch n ON n.Timecard_Header_Id = o.Timecard_Header_Id
                                   AND n.Work_State = o.Work_State
          GROUP BY n.Timecard_Header_Id, n.Timecard_fit) AS a
        ON a.Timecard_Header_Id = g.Timecard_Header_Id AND g.rownum = 1;
```

### 4.6 Tax Type References
| Tax Type ID | Tax Type Code | Description |
|-------------|---------------|-------------|
| 13319 | `80-000-0000-FIT-000` | Canada Federal Income Tax |
| 13330 | `91-000-0000-PIT-000` | Quebec Provincial Income Tax |
| Various | `81-xxx` through `93-xxx` | Other Provincial Income Taxes |

### 4.7 Quebec PIT Zeroing Rule (in code)
**Source:** `Pr_Tax_Type.Tax_Type_Id = 13330` → Tax_Type `91-000-0000-PIT-000` (CANADA-QUEBEC PROVINCIAL TAX)

**Current SQL** — Phase 5 INSERT into `#taxes_by_type` (lines 408-449, QC PIT zeroing in Part 1):
```sql
INSERT INTO #taxes_by_type (Eor_Employee_Id, Tax_Type_Id, Amount_Calculated_On, Amount)
SELECT a.Eor_Employee_Id, a.Tax_Type_Id, SUM(a.Amount_Calculated_On), SUM(a.Amount)
FROM (
    SELECT Eor_Employee_Id, t.Tax_Type_Id, Amount_Calculated_On,                   -- Part 1
           CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00      -- ← QC PIT ZEROED
                ELSE t.Amount END AS Amount FROM #tax_timecards t
    UNION ALL ...                                                                   -- Part 2 (section 4.4)
) AS a GROUP BY a.Eor_Employee_Id, a.Tax_Type_Id;
```

**Effect by form type:**

| Form | `@P_format` | Tax_Type_Id 13330 (QC PIT) | Result |
|------|-------------|---------------------------|--------|
| T4 | `'T4'` | `@P_format != 'RL-1'` → TRUE | **Zeroed** — QC PIT excluded from T4 Box 22 ✓ |
| T4A | `'T4A'` | `@P_format != 'RL-1'` → TRUE | **Zeroed** — QC PIT excluded from T4A Box 022 ✓ |
| RL-1 | `'RL-1'` | `@P_format != 'RL-1'` → FALSE | **Preserved** — QC PIT flows into RL-1 Box E ✓ |

This ensures Quebec provincial tax does NOT flow into T4/T4A Box 22, only into RL-1 Box E.

### 4.8 Manual Deduction Exception (Deduction_Class_Id=13)

**Problem:** 16 employees had Canadian tax deductions manually entered via `Tc_Timecard_Deduction` (Deduction_Class_Id=13) without corresponding income. This is a known data error — deductions were entered but no wages were recorded for these employees.

**Business requirement:** These deductions must still be reported on T4 Box 22 (income tax deducted). Box 14 will be $0 for these employees (no income), which is expected.

**Employee list:** `specs/canada-year-end/manual_deductions.txt` (16 Eor_Employee_Ids).
Test config constant: `MANUAL_DED_ONLY_EMPLOYEES` in `tests/canada-year-end-validation/config.py`.

**Implementation in CPY-4473 T4 Script:**

1. **`#paysheet_T4` UNION ALL** (lines ~103-134): Second branch collects pay sheets for these 16 employees that have `Deduction_Class_Id=13` deductions. Filtered by explicit employee ID list.

2. **Second INSERT into `#tax_pay_sheets_T4`** (lines ~213-270): Maps manual deductions to tax types via `Pr_Tax_Type.State` ↔ `Pr_Deduction_Type.Deduction_Type` (e.g., `'can-on'` → `'ON'`). Filtered by explicit employee ID list.

3. **`#tmp_T4` UNION** (line ~584-588): Includes employees from `#tax_pay_sheets_T4` so they get detail records even without gross income.

**Implementation in recalc (`recalc_queries.py`):**
- `_manual_ded_tax()` queries `Tc_Timecard_Deduction` with `Deduction_Class_Id=13`, maps province from `Pr_Deduction_Type.Deduction_Type`, explicitly filters by `MANUAL_DED_ONLY_EMPLOYEES`.

**Test handling (`test_calc_t4.py`):**
- 5 tests skip/exclude these employees via `manual_ded_only_names` fixture (Box 14 extra records, Box 22 per-employee, Box 22 total, Box 22 missing records, tax-exceeds-income).

---

