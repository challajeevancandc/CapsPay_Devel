← [Back to Master TOC](SPEC_00_MASTER.md)

### 7.4 T4A Implementation Gap Analysis (ISSUE-1)

**Expected behavior (per CRA rules and Felicia's confirmation):** One T4A slip per corporation. All provinces and all employees under that corporation are combined into a single slip, keyed by `Eo_Eor_Loan_Out_Corp.Eor_Loan_Out_Corp_Id`.

**Current behavior:** The script produces one output row per `(Eo_Eor_Employee.Eor_Employee_Id, Pr_Tax_Type.State)` — the same granularity as T4. A corporation with 3 employees across 2 provinces would generate up to 6 T4A slips instead of 1.

**Root cause trace:**

| Phase | What happens | Problem for T4A |
|-------|-------------|-----------------|
| Phase 6 (#taxes_province) | GROUP BY `Eo_Eor_Employee.Eor_Employee_Id`, `Pr_Tax_Type.State` | Groups per-employee per-province — correct for T4, wrong for T4A |
| Phase 7 (#taxes) | GROUP BY `Eo_Eor_Employee.Eor_Employee_Id`, pan, `Pr_Tax_Type.State` | Same per-employee per-province grouping |
| Phase 8 (#commonfields) | Keyed by `Eo_Eor_Employee.Eor_Employee_Id` | One row per employee, not per corporation |
| Phase 9 (T4A output) | JOIN on `Eo_Eor_Employee.Eor_Employee_Id` (line 1057) | Produces N rows per corp (N = employees × provinces) |

**Required changes to fix ISSUE-1 — with exact SQL:**

**Change 1: Add corporation-level aggregation** (insert after line 536):
```sql
-- INSERT after line 536: Corporation-level aggregation for T4A
-- Source tables: #taxes (Eor_Employee_Id, pan, grossTaxableForCAFIT, incomeTax)
--               #tmp (Eor_Employee_Id → Eor_Loan_Out_Corp_Id from Eo_Eor_Employee)
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #taxes_t4a_corp;
    SELECT tmp.Eor_Loan_Out_Corp_Id,          -- ← Key by corporation (from Eo_Eor_Employee)
           t.pan,
           SUM(t.grossTaxableForCAFIT) AS grossTaxableForCAFIT,  -- ← Box 048: all provinces combined
           SUM(t.incomeTax) AS incomeTax                          -- ← Box 022: all taxes combined
    INTO #taxes_t4a_corp
    FROM #taxes t
        JOIN #tmp tmp
            ON tmp.Eor_Employee_Id = t.Eor_Employee_Id
    GROUP BY tmp.Eor_Loan_Out_Corp_Id, t.pan;
END
```

**Change 2: Add T4A-specific commonfields** (insert after line 655, before T4A output):
```sql
-- INSERT after line 655: T4A commonfields keyed by Eor_Loan_Out_Corp_Id
-- Source tables: #tmp → Eo_Eor_Loan_Out_Corp (corp details) + Aa_Eor (payer details)
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #commonfields_t4a;
    SELECT DISTINCT
           loc.Fed_Id AS recipientBN,                              -- ← Eo_Eor_Loan_Out_Corp.Fed_Id (fixes ISSUE-A)
           UPPER(TRIM(COALESCE(loc.Corp_Name, ''))) AS recipientLastName,  -- ← Corp name as "last name"
           '' AS recipientFirstName,                               -- ← Blank for corporations
           '' AS recipientInitial,                                 -- ← Blank for corporations
           UPPER(TRIM(COALESCE(loc.Addr_Line_1, ''))) AS addrLine1,       -- ← Eo_Eor_Loan_Out_Corp.Addr_Line_1
           UPPER(TRIM(COALESCE(loc.Addr_Line_2, ''))) AS addrLine2,       -- ← Eo_Eor_Loan_Out_Corp.Addr_Line_2
           UPPER(TRIM(COALESCE(loc.City, ''))) AS city,                    -- ← Eo_Eor_Loan_Out_Corp.City
           IIF(ISNULL(loc.Country, '') = 'US', 1,
               IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) AS countryIndicator,
           UPPER(TRIM(COALESCE(loc.State, ''))) AS stateOrProvince,        -- ← Eo_Eor_Loan_Out_Corp.State
           UPPER(TRIM(COALESCE(loc.Zip, ''))) AS zip,                      -- ← Eo_Eor_Loan_Out_Corp.Zip
           -- Foreign fields (same logic as current #commonfields)
           UPPER(TRIM(IIF(IIF(ISNULL(loc.Country, '') = 'US', 1,
               IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) = 3,
               COALESCE(loc.State, ''), ''))) AS foreignProvince,
           UPPER(TRIM(IIF(IIF(ISNULL(loc.Country, '') = 'US', 1,
               IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) = 3,
               COALESCE(loc.Zip, ''), ''))) AS foreignPostalCode,
           UPPER(TRIM(IIF(IIF(ISNULL(loc.Country, '') = 'US', 1,
               IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) IN (1, 3),
               COALESCE(loc.Country, ''), ''))) AS foreignCountryName,
           UPPER(TRIM(eor.Corp_Name)) AS payerName,                       -- ← Aa_Eor.Corp_Name
           UPPER(TRIM(eor.Addr_Line_1)) AS payerAddrLine1,                -- ← Aa_Eor.Addr_Line_1
           UPPER(TRIM(eor.Addr_Line_2)) AS payerAddrLine2,
           UPPER(TRIM(eor.City)) AS payerCity,
           UPPER(TRIM(eor.State)) AS payerState,
           UPPER(TRIM(eor.Zip)) AS payerZip,
           SPACE(1) AS employeeStatusCode,
           UPPER('Bethany Suarez') AS employerContactName,
           '818' AS contactAreaCode,
           '8486022' AS contactTelephoneNumber,
           t.Eor_Loan_Out_Corp_Id                                         -- ← Key by corporation
    INTO #commonfields_t4a
    FROM #tmp t
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id AND loc.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = t.Eor_Id AND eor.Is_Deleted = 0
    WHERE t.Employee_Type_Id = 2;
END
```

**Change 3: Modify T4A output JOIN** (lines 1055-1057):
```sql
-- BEFORE (lines 1055-1057):
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id

-- AFTER:
FROM #commonfields_t4a c
    JOIN #taxes_t4a_corp t
        ON t.Eor_Loan_Out_Corp_Id = c.Eor_Loan_Out_Corp_Id
```

**Change 4: Modify T4A `#taxes_total`** (replace lines 545-555 for T4A):
```sql
-- INSERT after current #taxes_total block: Override for T4A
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

**Change 5: Fix Recipient BN in T4A output** (line 1015 — also fixes ISSUE-A):
```sql
-- BEFORE (line 1015): Hardcoded payer PAN as recipient BN
IIF(c.payerName = 'CAPS', '808872808RP0001', '808871404RP0001')

-- AFTER: Use corporation's Business Number from #commonfields_t4a
LEFT(ISNULL(c.recipientBN, '') + REPLICATE(' ', 15), 15)  -- ← Eo_Eor_Loan_Out_Corp.Fed_Id
```

---

### 7.5 Tax Collection Issues Detail (ISSUE-2 and ISSUE-3)

#### ISSUE-3: Pr_Invoice JOIN — Exact Location and Fix

**File:** `CPY-2685_Canada_Data_Extracts.sql`
**Lines to remove:** 162-164

```sql
-- REMOVE these 3 lines:
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
           AND inv.Is_Deleted = 0
```

**Why it's wrong:** `Pr_Invoice` has FK `Invoice_Group_Id → Pr_Invoice_Group.Invoice_Group_Id`. One invoice group can have multiple invoices. No column from `inv` is used in the SELECT, so this join only multiplies rows.

**Table definition confirming 1:N:** `CapsPayDB/Tables/CapsPay.Pr_Invoice.sql` — `Invoice_Group_Id BIGINT` (FK, not unique)

**Also remove these joins that reference unneeded tables in #tax_timecards (cleanup):**
- Lines 150-152: `Cl_Client` — not used in SELECT
- Lines 159-160: `Aa_Employee_Type` — not used in SELECT (employee type filtering already handled via `emp.Employee_Type_Id`)

#### ISSUE-2: Tax_Type_Id 9074 — Exact Location and Fix

**File:** `CPY-2685_Canada_Data_Extracts.sql`
**Lines to change:** 181-184

```sql
-- BEFORE (lines 181-184):
      AND (
          pt.Country = 'CA'
          OR pt.Tax_Type_Id = 9074
      );

-- AFTER:
      AND pt.Country = 'CA';
```

**Background:** Tax_Type_Id 9074 details from `Pr_Tax_Type`:
- Country = 'US' (set by `Scripts/#15902_1 scrpit to update taxes for country as US.sql`)
- Is_Deleted = 1 in `Pr_Tax_Non_Symmetry` (inactive since Sep 2015, per `Scripts/July 2017 Sprint/06_3019_non_symmetry_setup_from_stage.sql` line 20)
- Replaced by Symmetry Tax_Type_Id 13319 (`80-000-0000-FIT-000`)

---

### 7.6 Key Database Tables Reference

| Table | Key Columns Used | Java Entity | Purpose in Pipeline |
|-------|-----------------|-------------|-------------------|
| `Ps_Pay_Sheet` | Pay_Sheet_Id, Invoice_Group_Id, Eor_Employee_Id, Employee_Type_Id, Pay_Year, Pay_Date, Pay_Frequency | `PaySheet` (DTO: `PaySheetDto`) | Links timecards to invoices and employees |
| `Pr_Invoice_Group` | Invoice_Group_Id, Eor_Id, Client_Id, Is_Sent_To_Accounting | `InvoiceGroup` | Invoice batch; filtered by EOR and accounting status |
| `Tc_Timecard_Header` | Timecard_Header_Id, Pay_Sheet_Id, Project_Location_Id, Is_Cfwt_Exempt | `TimecardHeader` | Master timecard record |
| `Tc_Timecard_Gross` | Timecard_Header_Id, G_Gross, G_Hours, Is_Taxable, Work_State, Project_Location_Id | `TimecardGross` | Wage line items |
| `Tc_Expense` | Timecard_Header_Id, Expense_Amount, Is_Taxable, Project_Location_Id | N/A (DTO: `TimecardGrossDto`) | Expense line items |
| `Tc_Other_Pay` | Timecard_Header_Id, Other_Pay_Total_Gross, Is_Taxable, Work_State | N/A | Other pay items |
| `Ps_Eor_Tax` | Ps_Eor_Tax_Id, Timecard_Header_Id, Tax_Type_Id, Amount, Amount_Calculated_On, Country, State, Is_Employee_Tax | `EorTax` | Calculated tax amounts — **primary data source for year-end** |
| `Pr_Tax_Type` | Tax_Type_Id, Tax_Type, Country, State, Is_Deleted | `TaxType` | Tax type definition and province mapping |
| `Cl_Project_Location` | Project_Location_Id, Country, State | `ProjectLocation` | Work location — determines province of employment |
| `Eo_Eor_Employee` | Eor_Employee_Id, Eor_Employee_Master_Id, Eor_Loan_Out_Corp_Id, Employee_Type_Id | `EorEmployeeData` | Employee record; Eor_Loan_Out_Corp_Id links to corporation for T4A |
| `Eo_Eor_Employee_Master` | Eor_Employee_Master_Id, SSN, First_Name, Last_Name, Middle_Initial | N/A | Employee PII |
| `Eo_Eor_Loan_Out_Corp` | Eor_Loan_Out_Corp_Id, Corp_Name, Fed_Id, Addr_Line_1/2, City, State, Zip, Country | `EorEmployeeCorporation` | Corporation details for T4A recipient |
| `Eo_Eor_Employee_Address` | Eor_Employee_Address_Id, Eor_Employee_Id, Addr_Type, Is_Latest, Addr_Line_1/2, City, State, Zip, Country | N/A | Employee address; `Addr_Type='P'` (permanent) used |
| `Canada_Tax_Item` | Canada_Tax_Item_Id, Province_Abbreviation, Province_Code, Location_Code, Unique_Tax_Id, Country | `CanadaTaxItem` | Canada tax configuration — used by Java for STE API location codes |
| `Canada_Jurisdiction_Data` | Jurisdiction_Data_Id, Canada_Tax_Item_Id, Unique_Tax_Id, Parameter_Name, Default_Value | `JurisdictionData` | STE API jurisdiction parameters — used by Java only |
| `Pr_Tax_Non_Symmetry` | Tax_Non_Symmetry_Id, Tax_Type_Id, Country, State, Is_Deleted, Tax_Rate | N/A | Legacy non-Symmetry tax rules; Tax_Type_Id 9074 lives here |
| `Currency_Exchange_Rates` | Iso_Country_Id, Versus_Iso_Country_Id, Exchange_Rate | N/A (DTO: `CurrencyExchangeRateDTO`) | USD→CAD exchange rate |
| `Aa_Eor` | Eor_Id, Corp_Name, Addr_Line_1/2, City, State, Zip | N/A | EOR company info — payer fields on forms |
| `Pr_Invoice` | Invoice_Id, Invoice_Group_Id | `Invoice` | ⚠️ Joined unnecessarily in Phase 2 (ISSUE-3) |

---

### 7.7 Stored Procedures Reference

| SP Name | File Path | Called From | Purpose |
|---------|-----------|------------|---------|
| `usp_get_canada_tax_wages` | `CapsPayDB/Stored Procedures/CapsPay.usp_get_canada_tax_wages.sql` | Java: `PayCalcDAOImpl` via `payCalcSqlMap.getCanadaTaxableGrossList` | Retrieves current-period Canada taxable wages grouped by employee, location, tax type |
| `usp_get_canada_tax_wages_month_list` | `CapsPayDB/Stored Procedures/CapsPay.usp_get_canada_tax_wages_month_list.sql` | Java: `PayCalcDAOImpl` via `payCalcSqlMap.getCanadaMonthlyGrossList` | MTD taxable wages for STE YTD accumulation |
| `usp_get_canada_tax_wages_quarter_list` | `CapsPayDB/Stored Procedures/CapsPay.usp_get_canada_tax_wages_quarter_list.sql` | Java: `PayCalcDAOImpl` via `payCalcSqlMap.getCanadaQuarterlyGrossList` | QTD taxable wages |
| `usp_get_canada_tax_wages_ytd_list` | `CapsPayDB/Stored Procedures/CapsPay.usp_get_canada_tax_wages_ytd_list.sql` | Java: `PayCalcDAOImpl` via `payCalcSqlMap.getCanadaYearlyGrossList` | YTD taxable wages |
| `usp_gtn_reduce_us_taxes_based_on_canada_taxes` | `CapsPayDB/Stored Procedures/CapsPay.usp_gtn_reduce_us_taxes_based_on_canada_taxes.sql` | Java: `PayCalcDAOImpl` via `payCalcSqlMap.reduceUSTaxBasedOnCanada` | Reduces US FIT by CA FIT, US SIT by CA PIT |
| `insert_non_symmnetry_taxes_calc_on_invoice_total` | `CapsPayDB/Stored Procedures/CapsPay.insert_non_symmnetry_taxes_calc_on_invoice_total.sql` | Various (billing) | Non-Symmetry tax calculation — INSERT commented out (ISSUE-6) |

---

### 7.8 Java Class Reference

| Class | File Path | Key Methods | Role |
|-------|-----------|-------------|------|
| `PayCalcServiceImpl` | `src/main/java/com/capspay/service/symmetry/impl/PayCalcServiceImpl.java` | `calculateCanadaTaxes()`, `generatePayCalc()`, `processPayCalcResponse()`, `reduceUSTaxBasedOnCanada()` | Main orchestrator for Canada tax calculation |
| `PayCalcDAOImpl` | `src/main/java/com/capspay/dao/symmetry/impl/PayCalcDAOImpl.java` | `getCanadaTaxableGrossList()`, `getCurrencyExchangeRate()`, `getFedaralTaxTypeId()`, `reduceUSTaxBasedOnCanada()` | MyBatis DAO calling SPs |
| `TaxIdLIstDAOImpl` | `src/main/java/com/capspay/dao/symmetry/impl/TaxIdLIstDAOImpl.java` | `getJurisdictionData()`, `findCanadaTaxItem()`, `saveOrUpdateCanadaTaxItem()` | Canada tax item and jurisdiction data access |
| `TaxIdListServiceImpl` | `src/main/java/com/capspay/service/symmetry/impl/TaxIdListServiceImpl.java` | `saveTaxItems()` | Loads Canada tax items from external API |
| `GtnEorTaxServiceImpl` | `src/main/java/com/capspay/service/gtn/impl/GtnEorTaxServiceImpl.java` | `processEmployees()` | Symmetry Tax Engine integration |
| `EorTax` | `src/main/java/com/capspay/model/eor/EorTax.java` | Entity fields: amount, taxTypeId, country, state, timecardHeaderId | JPA entity for `Ps_Eor_Tax` |
| `TaxType` | `src/main/java/com/capspay/model/common/TaxType.java` | Entity fields: taxTypeId, taxType, state, country | JPA entity for `Pr_Tax_Type` |
| `CanadaTaxItem` | `src/main/java/com/capspay/model/symmetry/CanadaTaxItem.java` | Entity fields: provinceName, provinceCode, uniqueTaxID, locationCode | JPA entity for `Canada_Tax_Item` |
| `JurisdictionData` | `src/main/java/com/capspay/model/symmetry/JurisdictionData.java` | Entity fields: uniqueTaxID, parameterName, defaultValue | JPA entity for `Canada_Jurisdiction_Data` |
| `PayCalcGrossWagesDTO` | `src/main/java/com/capspay/dto/symmetry/PayCalcGrossWagesDTO.java` | Fields: employeeId, grossWages, locationCode, taxType, state, country | DTO for SP results |
| `PayCalcRequestDto` | `src/main/java/com/capspay/dto/symmetry/PayCalcRequestDto.java` | Nested: PayCalc, Wage, TaxJurisdictionParm, MiscParameter | Request to STE PayCalc API |
| `PayCalcResponseDto` | `src/main/java/com/capspay/dto/symmetry/PayCalcResponseDto.java` | Nested: PayCalcResponse, TaxCalculation | Response from STE PayCalc API |
| `EorEmployeeCorporation` | `src/main/java/com/capspay/model/eor/EorEmployeeCorporation.java` | Fields: corpName, fedId, address fields | JPA entity for `Eo_Eor_Loan_Out_Corp` — T4A recipient |

---

