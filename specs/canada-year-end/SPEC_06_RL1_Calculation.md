← [Back to Master TOC](SPEC_00_MASTER.md)

## 6. RL-1 Calculation Logic (Quebec Only)

### 6.1 Core Rule: Quebec Province of Employment Only
- Only generated for employees whose province of employment is Quebec (`Cl_Project_Location.State = 'QC'`)
- Filed with **Revenu Quebec**, not CRA
- Applies to individual employees only (`Employee_Type_Id != 2`)

**Filtering SQL** — RL-1 Quebec-only filter (lines 527-533):
```sql
-- Lines 527-533: INSERT into #taxes — RL-1 only passes QC rows
WHERE (@P_format = 'RL-1' AND t.State = 'QC')   -- ← Only Quebec rows for RL-1
   OR (@P_format != 'RL-1')                       -- ← All provinces for T4/T4A
```

**Employee type filtering SQL** (lines 48-61 in Phase 1, both INSERT blocks):
```sql
-- Lines 51-60: Employee type filter in #timecards
AND ((@P_format = 'T4A' AND emp.Employee_Type_Id = 2)          -- T4A: corporations only
  OR (@P_format != 'T4A' AND emp.Employee_Type_Id != 2))       -- T4/RL-1: individuals only
```
Source: `Eo_Eor_Employee.Employee_Type_Id` (alias `emp`)

### 6.2 Box A - Employment Income (Revenus d'emploi)
- **Content:** Total gross taxable income earned **in Quebec only**
- **⚠️ ISSUE-11 — Correction:** Box A is NOT sourced directly from gross wage tables. The actual primary source is `Ps_Eor_Tax.Amount_Calculated_On` (the tax engine's calculated-on base), converted USD→CAD. For RL-1, the gross table fallback path (Phase 5 Part 2) is EXCLUDED entirely (`WHERE @P_format != 'RL-1'`), so Box A comes **100% from `Ps_Eor_Tax.Amount_Calculated_On`**.
- **Currency:** All USD amounts multiplied by `@Us_To_CA_exchange_rate` (CAD conversion)
- **Actual formula per employee (Quebec only):**
  ```
  Box_A = SUM(Ps_Eor_Tax.Amount_Calculated_On * Rate) for Quebec taxes only
  ```
- This is the Quebec equivalent of T4 Box 14, but ONLY for Quebec taxable wages

**Source DB Tables (corrected — ISSUE-11):**

| Source | DB Table.Column | Pipeline Path |
|--------|----------------|---------------|
| Primary (and ONLY for RL-1): Tax base | `Ps_Eor_Tax.Amount_Calculated_On` | Phase 2 → Phase 5 Part 1 → Phase 6 |
| Fallback: Gross wages | **NOT used for RL-1** — Part 2 excluded by `WHERE @P_format != 'RL-1'` | N/A |
| Province filter | `Pr_Tax_Type.State = 'QC'` in Phase 6, `State = 'QC'` in Phase 7 | Phase 6 → Phase 7 |
| Exchange Rate | `@Us_To_CA_exchange_rate` | Phase 2 line 131 |

**Data flow (RL-1 specific — Part 2 excluded):** `Ps_Eor_Tax.Amount_Calculated_On` → `#tax_timecards` → `#taxes_by_type` (Part 1 ONLY) → `#taxes_province` (QC rows) → `#taxes` (filtered `State = 'QC'`)

**Current SQL — Phase 2** (PRIMARY and ONLY source for RL-1 Box A — `Ps_Eor_Tax.Amount_Calculated_On` converted USD→CAD, lines 126-184):
```sql
-- Lines 126-184: #tax_timecards — taxes from Ps_Eor_Tax, converted to CAD
SELECT emp.Eor_Employee_Id, emp.Employee_Type_Id, tax.Timecard_Header_Id,
       pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,  -- ← ONLY source for Box A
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
      AND @P_format != 'T4A' AND emp.Employee_Type_Id != 2    -- ← RL-1: individuals only
      AND ig.Is_Sent_To_Accounting = 1
      AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074);
```

**Current SQL — Phase 5 Part 1** (ONLY part used for RL-1 — Part 2 excluded, lines 421-431):
```sql
-- Lines 421-431: Part 1 of UNION ALL — actual taxes from #tax_timecards
SELECT Eor_Employee_Id, t.Tax_Type_Id,
       Amount_Calculated_On AS Amount_Calculated_On,         -- ← Flows to grossTaxableForCAFIT (Box A)
       CASE WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00  -- ← FALSE for RL-1, so QC PIT PRESERVED
            ELSE t.Amount
       END AS Amount
FROM #tax_timecards t
-- NOTE: Part 2 (lines 433-446) is EXCLUDED for RL-1 by: WHERE @P_format != 'RL-1'
-- So Box A comes 100% from Ps_Eor_Tax.Amount_Calculated_On — no gross table fallback
```

**Current SQL — Phase 7** — The Quebec-only filter occurs at (lines 527-533):
```sql
-- Lines 527-533: Only QC rows pass through for RL-1
INSERT INTO #taxes (Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax)
SELECT Eor_Employee_Id, pan, State,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,  -- ← Quebec gross taxable wages only
       SUM(incomeTax) AS incomeTax
FROM #taxes_province t
WHERE (@P_format = 'RL-1' AND t.State = 'QC')              -- ← Filter
   OR (@P_format != 'RL-1')
GROUP BY Eor_Employee_Id, pan, State;
```

**Output .dat** (RL-1, line 1171): `RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10)` → FMO23 RL-1 Field (Box A, pos 843–852) — ⚠️ uses CAST truncation, not ROUND (ISSUE-12)

### 6.3 Box E - Quebec Income Tax Deducted (Impot du Quebec retenu)
- **Content:** Quebec provincial income tax withheld at source
- **Formula:**
  ```
  Box_E = Quebec_PIT_Amount (Tax_Type_Id = 13330)
  ```
- This is the Quebec provincial tax that was **excluded** from T4 Box 22
- Does NOT include federal tax (federal is reported on the T4)

**Source DB Tables:**

| Component | DB Table.Column | Notes |
|-----------|----------------|-------|
| Quebec PIT amount | `Ps_Eor_Tax.Amount` where `Pr_Tax_Type.Tax_Type_Id = 13330` | Tax_Type `91-000-0000-PIT-000` |
| Exchange rate conversion | `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` | Line 132 |

**How QC PIT is preserved for RL-1:**

Unlike T4/T4A where QC PIT is zeroed, for RL-1 the CASE expression at line 424-430 does NOT zero it:
```sql
-- Lines 424-430: Quebec PIT zeroing CASE
CASE
    WHEN t.Tax_Type_Id = 13330 AND @P_format != 'RL-1' THEN 0.00  -- ← When @P_format='RL-1', this is FALSE
    ELSE t.Amount                                                    -- ← So QC PIT Amount is PRESERVED
END
```

Additionally, the prorated FIT UNION ALL (Part 2, lines 433-446) is **excluded** for RL-1:
```sql
-- Line 446: Prorated FIT excluded for RL-1
WHERE @P_format != 'RL-1'   -- ← RL-1 does NOT receive prorated FIT rows
```

**Result:** For RL-1, `#taxes_by_type` only contains Part 1 (actual taxes from `#tax_timecards`), and QC PIT is preserved. The `incomeTax` column in `#taxes` for RL-1 = Quebec PIT amount only (no FIT).

**Output .dat** (RL-1, line 1175): `RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10)` → FMO23 RL-1 Field (Box E, pos 883–892) — ⚠️ ISSUE-12

### 6.4 RL-1 vs T4 Relationship for Quebec Employees
An employee working in Quebec receives **BOTH**:
1. **T4** (filed with CRA): Box 14 = QC taxable wages, Box 22 = **federal tax only** (no QC provincial)
2. **RL-1** (filed with Revenu Quebec): Box A = QC taxable wages, Box E = **QC provincial tax only**

Together, these two forms capture the complete picture:
```
Total income tax withheld = T4 Box 22 (federal) + RL-1 Box E (QC provincial)
```

### 6.5 RL-1 Data Sourcing Differences
In the current script, the RL-1 path differs from T4/T4A in `#taxes_by_type`:
- The **UNION ALL** branch (prorated FIT by province) is **excluded** for RL-1 (`WHERE @P_format != 'RL-1'`)
- This means RL-1 only receives the actual calculated tax amounts from `Ps_Eor_Tax`, not the prorated FIT
- Quebec PIT amount is **NOT zeroed** (the CASE only zeros when `@P_format != 'RL-1'`)

**Complete RL-1 data path through the pipeline:**

```
Phase 2: #tax_timecards ← Ps_Eor_Tax (all taxes, USD→CAD converted)
                          Joined: Pr_Tax_Type (to get Tax_Type_Id)
    │
    ▼
Phase 5: #taxes_by_type ← Part 1 ONLY (lines 421-431)
                          QC PIT (13330) PRESERVED (not zeroed)
                          Part 2 EXCLUDED (prorated FIT skipped for RL-1)
    │
    ▼
Phase 6: #taxes_province ← GROUP BY Eor_Employee_Id, Pr_Tax_Type.State
                           WHERE Pr_Tax_Type.Tax_Type != '80-000-0000-FIT-000'
                           PAN = RP0002 suffix (same as T4)
    │
    ▼
Phase 7: #taxes ← WHERE State = 'QC' (only Quebec rows)
                  grossTaxableForCAFIT = QC taxable base
                  incomeTax = QC PIT amount (Box E)
    │
    ▼
Phase 9: RL-1 .dat output (lines 1086-1265)
         JOIN: #commonfields c JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id
```

**What RL-1 `#taxes_by_type` receives vs. T4:**

| Content | T4 | RL-1 |
|---------|-----|------|
| Actual taxes from `#tax_timecards` (Part 1) | ✓ (QC PIT zeroed) | ✓ (QC PIT **preserved**) |
| Prorated FIT from `#gross_tch` (Part 2) | ✓ | ✗ (excluded by `@P_format != 'RL-1'`) |
| FIT direct from `#tax_timecards` (Tax_Type_Id 13319) | ✓ (present but excluded from `#taxes_province` by `WHERE Tax_Type != FIT`) | ✓ (present but excluded same way) |
| Quebec PIT (Tax_Type_Id 13330) | Zeroed to 0.00 | **Preserved** — flows to Box E |

---

