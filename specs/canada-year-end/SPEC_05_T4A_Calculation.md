← [Back to Master TOC](SPEC_00_MASTER.md)

## 5. T4A Calculation Logic (Single Slip Per Corporation)

### 5.1 Core Rule: One Slip Per Corporation
- T4A recipients are corporations/loan-out companies (`Employee_Type_Id = 2`)
- **All provinces are combined into a single T4A slip per corporation**
- No province-of-employment breakdown needed on T4A (unlike T4)
- Corporation identified by `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id`; recipient name = `Eo_Eor_Loan_Out_Corp.Corp_Name`

**Source DB Tables:**

| Field | DB Table.Column |
|-------|----------------|
| Employee Type | `Eo_Eor_Employee.Employee_Type_Id = 2` |
| Corporation ID | `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id` |
| Corporation Name | `Eo_Eor_Loan_Out_Corp.Corp_Name` |
| Corporation BN | `Eo_Eor_Loan_Out_Corp.Fed_Id` (Business Number) |
| Corporation Address | `Eo_Eor_Loan_Out_Corp.Addr_Line_1`, `.Addr_Line_2`, `.City`, `.State`, `.Zip`, `.Country` |

**⚠️ ISSUE-1:** Current implementation does NOT group by `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id`. Instead it groups by `Eor_Employee_Id + State` — producing multiple rows per corporation. See Section 5.5 below for full current vs. corrected SQL.

### 5.2 Box 048 - Fees for Services
- **Content:** Total gross taxable income across ALL provinces combined
- **⚠️ ISSUE-11 — Correction:** Box 048 is NOT sourced directly from gross wage tables. The actual primary source is `Ps_Eor_Tax.Amount_Calculated_On` (the tax engine's calculated-on base), converted USD→CAD. Gross tables only contribute as a fallback for timecards without FIT proration (Phase 5 Part 2).
- **Currency:** All USD amounts multiplied by `@Us_To_CA_exchange_rate` (CAD conversion)
- **Actual formula per corporation (all provinces combined):**
  ```
  Box_048 = SUM(Ps_Eor_Tax.Amount_Calculated_On * Rate) + SUM(Gross_fallback_where_prorated_fit_IS_NULL)
  ```

**Source DB Tables (corrected — ISSUE-11):**

| Source | DB Table.Column | Pipeline Path |
|--------|----------------|---------------|
| Primary: Tax base | `Ps_Eor_Tax.Amount_Calculated_On` | Phase 2 → Phase 5 Part 1 → Phase 6 |
| Fallback: Gross wages | `Tc_Timecard_Gross.G_Gross`, `Tc_Expense`, `Tc_Other_Pay` | Phase 3 → Phase 4 → Phase 5 Part 2 (when `prorated_fit IS NULL`) |
| Exchange Rate | `@Us_To_CA_exchange_rate` | Phase 2 line 131, Phase 4 line 305 |

**Current SQL — Phase 2** (PRIMARY source — `Ps_Eor_Tax.Amount_Calculated_On` converted USD→CAD, lines 126-184):
```sql
-- Lines 126-184: #tax_timecards — taxes from Ps_Eor_Tax, converted to CAD
SELECT emp.Eor_Employee_Id, emp.Employee_Type_Id, tax.Timecard_Header_Id,
       pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,  -- ← PRIMARY Box 048 source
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
      AND @P_format = 'T4A' AND emp.Employee_Type_Id = 2       -- ← T4A: corporations only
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

**Current SQL — Phase 5 Part 2** (FALLBACK — gross path, lines 433-446):
```sql
-- Lines 433-446: Part 2 of UNION ALL — prorated FIT + gross fallback
SELECT gt.Eor_Employee_Id, pt.Tax_Type_Id,
       CASE WHEN gt.prorated_fit IS NULL THEN gt.Timecard_Gross ELSE 0 END,  -- ← Fallback Amount_Calculated_On
       ISNULL(gt.prorated_fit, 0.00) AS prorated_fit
FROM #gross_tch gt
    JOIN CapsPay.Pr_Tax_Type pt ON gt.Work_State = pt.State AND pt.Country = 'CA'
WHERE @P_format != 'RL-1'
```

**Current SQL (BROKEN — ISSUE-1):** The current script does NOT aggregate across provinces for T4A. It uses the same per-employee per-province grouping as T4:
```sql
-- Lines 513-536: #taxes (same for T4 and T4A — no T4A-specific aggregation)
INSERT INTO #taxes (Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax)
SELECT Eor_Employee_Id, pan, State,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,  -- ← per-employee per-province, NOT per-corp
       SUM(incomeTax) AS incomeTax
FROM #taxes_province t
WHERE (@P_format = 'RL-1' AND t.State = 'QC') OR (@P_format != 'RL-1')
GROUP BY Eor_Employee_Id, pan, State;
```

**Corrected SQL** (add after line 536, when `@P_format = 'T4A'`):
```sql
-- INSERT after line 536: Corporation-level aggregation for T4A
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #taxes_t4a_corp;
    SELECT tmp.Eor_Loan_Out_Corp_Id,
           t.pan,
           SUM(t.grossTaxableForCAFIT) AS grossTaxableForCAFIT,  -- ← All provinces combined per corp
           SUM(t.incomeTax) AS incomeTax
    INTO #taxes_t4a_corp
    FROM #taxes t
        JOIN #tmp tmp ON tmp.Eor_Employee_Id = t.Eor_Employee_Id
    GROUP BY tmp.Eor_Loan_Out_Corp_Id, t.pan;
END
```

**Output .dat** (T4A, line 1013): `RIGHT(REPLICATE('0', 11) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(11)), 11)` → FMO23 Field 52 (Box 048, pos 832–842) — ⚠️ uses CAST truncation, not ROUND (ISSUE-12)

### 5.3 Box 022 - Income Tax Deducted
> **CRA T4A Guide:** "Report the federal, provincial (except Quebec), and territorial taxes that apply."

- Same Quebec exclusion rule as T4 - Quebec PIT is zeroed out
- **Formula:**
  ```
  Box_022 = Total_Federal_Tax + SUM(All_Provincial_Taxes_except_QC)
  ```

**Source DB Tables:** Same as T4 Box 22 — `Ps_Eor_Tax.Amount` for FIT and PIT, with QC PIT zeroed via `Pr_Tax_Type.Tax_Type_Id = 13330` CASE expression. But for T4A, ALL provinces' taxes should be summed into one number per corporation.

**Current SQL (BROKEN — same as Box 048 issue):** Uses per-employee per-province `incomeTax` from `#taxes` instead of corporation-level aggregate. See Section 5.2 corrected SQL above — the `#taxes_t4a_corp.incomeTax` column will contain the correct per-corporation total.

**Output .dat** (T4A, line 1011): `RIGHT(REPLICATE('0', 11) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(11)), 11)` → FMO23 Field 48 (Box 022, pos 810–820) — ⚠️ ISSUE-12

### 5.4 Payroll Account Number (PAN)
| EOR | T4/RL-1 PAN | T4A PAN |
|-----|-------------|---------|
| CAPS (Eor_Id=1) | `808872808RP0002` | `808872808RP0001` |
| PAI (Eor_Id=3) | `808871404RP0002` | `808871404RP0001` |

Note: T4A uses `RP0001` suffix; T4/RL-1 uses `RP0002` suffix.

**Current SQL** — PAN assignment (lines 454-469 in `#taxes_province` SELECT):
```sql
-- Lines 454-469: PAN assignment in #taxes_province SELECT
CASE
    WHEN @P_format != 'T4A' THEN
        CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0002'  -- CAPS T4/RL-1
             ELSE '808871404RP0002'                       -- PAI T4/RL-1
        END
    ELSE
        CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0001'  -- CAPS T4A
             ELSE '808871404RP0001'                       -- PAI T4A
        END
END AS pan
```

**Note:** PANs are hardcoded per EOR and format — not sourced from any database table. The `@P_Eor_Id` parameter (1=CAPS, 3=PAI) determines which PAN is used.

### 5.5 T4A Current vs. Corrected Implementation (ISSUE-1)

**⚠️ ISSUE-1 (HIGH):** The T4A output currently produces one record per `(Eor_Employee_Id, State)` instead of one record per corporation.

**Current T4A output JOIN** (lines 1055-1057):
```sql
-- Lines 1055-1057 (CURRENT — BROKEN):
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id    -- ← Produces N rows per corp
```

**Corrected T4A output JOIN** (use `#taxes_t4a_corp` instead of `#taxes`):
```sql
-- CORRECTED: Join on Eor_Loan_Out_Corp_Id from corporation-level aggregate
FROM #commonfields_t4a c     -- ← New T4A-specific commonfields (see below)
    JOIN #taxes_t4a_corp t
        ON t.Eor_Loan_Out_Corp_Id = c.Eor_Loan_Out_Corp_Id   -- ← One row per corp
```

**Current `#commonfields`** (lines 586-655) — keyed by `Eo_Eor_Employee.Eor_Employee_Id`, needs T4A variant keyed by `Eo_Eor_Loan_Out_Corp.Eor_Loan_Out_Corp_Id`:
```sql
-- CORRECTED: T4A-specific commonfields keyed by corporation
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #commonfields_t4a;
    SELECT DISTINCT
           loc.Fed_Id AS recipientBN,                      -- ← Eo_Eor_Loan_Out_Corp.Fed_Id (ISSUE-A fix)
           UPPER(TRIM(COALESCE(loc.Corp_Name, ''))) AS recipientLastName,  -- ← Corp name
           '' AS recipientFirstName,
           '' AS recipientInitial,
           UPPER(TRIM(COALESCE(loc.Addr_Line_1, ''))) AS addrLine1,
           UPPER(TRIM(COALESCE(loc.Addr_Line_2, ''))) AS addrLine2,
           UPPER(TRIM(COALESCE(loc.City, ''))) AS city,
           IIF(ISNULL(loc.Country, '') = 'US', 1, IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) AS countryIndicator,
           UPPER(TRIM(COALESCE(loc.State, ''))) AS stateOrProvince,
           UPPER(TRIM(COALESCE(loc.Zip, ''))) AS zip,
           -- foreignProvince, foreignPostalCode, foreignCountryName logic same as current
           UPPER(TRIM(eor.Corp_Name)) AS payerName,
           UPPER(TRIM(eor.Addr_Line_1)) AS payerAddrLine1,
           UPPER(TRIM(eor.Addr_Line_2)) AS payerAddrLine2,
           UPPER(TRIM(eor.City)) AS payerCity,
           UPPER(TRIM(eor.State)) AS payerState,
           UPPER(TRIM(eor.Zip)) AS payerZip,
           SPACE(1) AS employeeStatusCode,
           UPPER('Bethany Suarez') AS employerContactName,
           '818' AS contactAreaCode,
           '8486022' AS contactTelephoneNumber,
           t.Eor_Loan_Out_Corp_Id                         -- ← Key by corporation, not employee
    INTO #commonfields_t4a
    FROM #tmp t
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id AND loc.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = t.Eor_Id AND eor.Is_Deleted = 0
    WHERE t.Employee_Type_Id = 2;
END
```

**Current `#taxes_total` for T4A** (lines 538-555) — needs to source from `#taxes_t4a_corp`:
```sql
-- CORRECTED: T4A trailer uses corporation-level totals
IF @P_format = 'T4A'
BEGIN
    TRUNCATE TABLE #taxes_total;
    INSERT INTO #taxes_total (pan, grossTaxableForCAFIT, incomeTax)
    SELECT t.pan,
           SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
           SUM(incomeTax) AS incomeTax
    FROM #taxes_t4a_corp t
    GROUP BY t.pan;
END
```

---

