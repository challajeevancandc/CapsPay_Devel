← [Back to Master TOC](SPEC_00_MASTER.md)

#### Phase 6: Province Mapping + PAN Assignment (lines 451-480) → `#taxes_province`

**Purpose:** Group taxes by employee and province, assign PAN.

**Schema:** `(Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax, rownum)`

**PAN assignment (lines 454-469):**

| Format | Eor_Id | PAN |
|--------|--------|-----|
| T4, RL-1 | 1 (CAPS) | `808872808RP0002` |
| T4, RL-1 | ≠1 (PAI) | `808871404RP0002` |
| T4A | 1 (CAPS) | `808872808RP0001` |
| T4A | ≠1 (PAI) | `808871404RP0001` |

**Current SQL** (lines 453-480):
```sql
-- Lines 453-480: Province-level aggregation with PAN assignment
SELECT t.Eor_Employee_Id,                          -- ← From #taxes_by_type
       CASE WHEN @P_format != 'T4A' THEN
           CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0002' ELSE '808871404RP0002' END
       ELSE
           CASE WHEN @P_Eor_Id = 1 THEN '808872808RP0001' ELSE '808871404RP0001' END
       END AS pan,
       pt.State,                                    -- ← Pr_Tax_Type.State (province code)
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,  -- ← Taxable base (Box 14/048/A)
       SUM(t.Amount) AS incomeTax,                           -- ← Tax amount (Box 22/022/E)
       ROW_NUMBER() OVER (PARTITION BY t.Eor_Employee_Id ORDER BY pt.State) AS rownum  -- ⚠️ ISSUE-5: UNUSED
INTO #taxes_province
FROM #taxes_by_type t
    JOIN CapsPay.Pr_Tax_Type pt                     -- ← DB table: Pr_Tax_Type
        ON pt.Tax_Type_Id = t.Tax_Type_Id
WHERE pt.Tax_Type != '80-000-0000-FIT-000'          -- ← Exclude FIT rows (already prorated in Phase 5)
GROUP BY t.Eor_Employee_Id, pt.State;               -- ← One row per employee per province
```
- Excludes FIT rows (`Tax_Type = '80-000-0000-FIT-000'`) — they're already prorated into provincial amounts in Phase 5
- Groups by employee + province → one row per employee per province
- The JOIN to `Pr_Tax_Type` resolves `Tax_Type_Id` → `State` (province code)

**Gap:** `Pr_Tax_Type` (pt) is missing `AND pt.Is_Deleted = 0` in the JOIN (lines 476-478). See ISSUE-9.

**Dead code (line 473):** `ROW_NUMBER()` computed but never used downstream. See ISSUE-5 in Section 15.

**`#tmp` helper table (lines 491-501):** Collects distinct `(Eor_Id, Eor_Employee_Master_Id, Eor_Employee_Id, Eor_Loan_Out_Corp_Id, Employee_Type_Id)` from `#gross_tch` via `Eo_Eor_Employee`. Used by Phase 8 (`#commonfields`).
**Gap:** `Eo_Eor_Employee` (emp) is missing `AND emp.Is_Deleted = 0` in the `#tmp` JOIN (lines 500-501). See ISSUE-9.

#### Phase 7: Final Tax Grouping (lines 503-555) → `#taxes`, `#taxes_total`

**`#taxes` schema:** `(Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax)`

**Current SQL — `#taxes`** (lines 513-536):
```sql
-- Lines 513-536: Final tax grouping into #taxes
INSERT INTO #taxes (Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax)
SELECT Eor_Employee_Id, pan, State,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes_province t
WHERE (@P_format = 'RL-1' AND t.State = 'QC')   -- ← RL-1: only Quebec rows
   OR (@P_format != 'RL-1')                       -- ← T4/T4A: all provinces
GROUP BY Eor_Employee_Id, pan, State;
```
- For RL-1: Only Quebec (`State = 'QC'`) rows pass through
- For T4/T4A: All provinces pass through
- `#taxes_province.State` originates from `Pr_Tax_Type.State`

**Current SQL — `#taxes_total`** (lines 538-555):
```sql
-- Lines 538-555: Trailer totals by PAN
INSERT INTO #taxes_total (pan, grossTaxableForCAFIT, incomeTax)
SELECT t.pan,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,   -- ← Total taxable wages for balancing record
       SUM(incomeTax) AS incomeTax                           -- ← Total tax for balancing record
FROM #taxes t
GROUP BY t.pan;
```
This produces the totals used in the Record Type 3 (balancing/trailer) record in the .dat file.

#### Phase 8: Employee Info + Common Fields (lines 558-655) → `#commonfields`

**Purpose:** Build the header fields for each form record (name, address, payer info).

**Key steps with DB tables:**
1. **`#latestPermanentAddressId` (lines 558-569):** Finds latest permanent address from `Eo_Eor_Employee_Address` where `Addr_Type='P'` and `Is_Latest=1`
2. **`#address` (lines 571-584):** Fetches full address fields from `Eo_Eor_Employee_Address`
3. **`#commonfields` (lines 586-655):** Builds all recipient and payer header data

**Current SQL — `#latestPermanentAddressId`** (lines 558-569):
```sql
-- Lines 558-569: Find latest permanent address ID per employee
SELECT addr.Eor_Employee_Id,
       addr.Eor_Employee_Address_Id,
       ROW_NUMBER() OVER (ORDER BY addr.Eor_Employee_Address_Id DESC) AS rownum
INTO #latestPermanentAddressId
FROM (SELECT DISTINCT Eor_Employee_Id FROM #tmp) AS t
    JOIN CapsPay.Eo_Eor_Employee_Address addr       -- ← DB table
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
WHERE addr.Is_Deleted = 0
      AND addr.Is_Latest = 1                         -- ← Eo_Eor_Employee_Address.Is_Latest
      AND addr.Addr_Type = 'P';                      -- ← 'P' = Permanent address
```

**Current SQL — `#commonfields`** (lines 586-655):
```sql
-- Lines 586-655: Build all header fields for .dat records
SELECT DISTINCT
       empm.SSN,                                                       -- ← Eo_Eor_Employee_Master.SSN (⚠️ ISSUE-F: never used in .dat)
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', loc.Corp_Name, empm.Last_Name), ''))) AS recipientLastName,
       --  T4A: Eo_Eor_Loan_Out_Corp.Corp_Name  |  T4/RL-1: Eo_Eor_Employee_Master.Last_Name
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.First_Name), ''))) AS recipientFirstName,
       --  T4A: blank  |  T4/RL-1: Eo_Eor_Employee_Master.First_Name
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.Middle_Initial), ''))) AS recipientInitial,
       --  T4A: blank  |  T4/RL-1: Eo_Eor_Employee_Master.Middle_Initial
       UPPER(TRIM(COALESCE(loc.Addr_Line_1, addr.Addr_Line_1, ''))) AS addrLine1,
       --  Priority: Eo_Eor_Loan_Out_Corp.Addr_Line_1 > Eo_Eor_Employee_Address.Addr_Line_1
       UPPER(TRIM(COALESCE(loc.Addr_Line_2, addr.Addr_Line_2, ''))) AS addrLine2,
       UPPER(TRIM(COALESCE(loc.City, addr.City, ''))) AS city,
       IIF(ISNULL(loc.Country, addr.Country) = 'US', 1,
           IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) AS countryIndicator,
       -- Country logic: loc.Country > addr.Country → 1=US, 2=CA, 3=Foreign
       UPPER(TRIM(...)) AS stateOrProvince,     -- Eo_Eor_Loan_Out_Corp.State or Eo_Eor_Employee_Address.State
       UPPER(TRIM(...)) AS zip,                 -- Eo_Eor_Loan_Out_Corp.Zip or Eo_Eor_Employee_Address.Zip
       UPPER(TRIM(...)) AS foreignProvince,     -- Only when countryIndicator = 3
       UPPER(TRIM(...)) AS foreignPostalCode,   -- Only when countryIndicator = 3
       UPPER(TRIM(...)) AS foreignCountryName,  -- Only when countryIndicator IN (1, 3)
       UPPER(TRIM(eor.Corp_Name)) AS payerName,            -- ← Aa_Eor.Corp_Name
       UPPER(TRIM(eor.Addr_Line_1)) AS payerAddrLine1,     -- ← Aa_Eor.Addr_Line_1
       UPPER(TRIM(eor.Addr_Line_2)) AS payerAddrLine2,     -- ← Aa_Eor.Addr_Line_2
       UPPER(TRIM(eor.City)) AS payerCity,                  -- ← Aa_Eor.City
       UPPER(TRIM(eor.State)) AS payerState,                -- ← Aa_Eor.State
       UPPER(TRIM(eor.Zip)) AS payerZip,                    -- ← Aa_Eor.Zip
       SPACE(1) AS employeeStatusCode,                       -- ← Hardcoded blank
       UPPER('Bethany Suarez') AS employerContactName,       -- ← Hardcoded
       '818' AS contactAreaCode,                              -- ← Hardcoded
       '8486022' AS contactTelephoneNumber,                   -- ← Hardcoded
       t.Eor_Employee_Id                                      -- ← KEY FIELD from #tmp
INTO #commonfields
FROM #tmp t
    LEFT JOIN #address addr ON addr.Eor_Employee_Id = t.Eor_Employee_Id        -- ← Employee address
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc                                  -- ← Corporation details (T4A recipient)
        ON loc.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id AND loc.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee emp                                        -- ← Employee record
        ON emp.Eor_Employee_Id = t.Eor_Employee_Id AND emp.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee_Master empm                                -- ← Employee PII
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    LEFT JOIN CapsPay.Aa_Eor eor                                                 -- ← Payer/EOR company
        ON eor.Eor_Id = t.Eor_Id AND eor.Is_Deleted = 0;
```

**Source table summary for `#commonfields`:**

| `#commonfields` Column | DB Table.Column | Used For |
|------------------------|----------------|----------|
| `recipientLastName` | `Eo_Eor_Loan_Out_Corp.Corp_Name` (T4A) / `Eo_Eor_Employee_Master.Last_Name` (T4/RL-1) | FMO23 Field 11 |
| `recipientFirstName` | blank (T4A) / `Eo_Eor_Employee_Master.First_Name` (T4/RL-1) | FMO23 Field 12 |
| `recipientInitial` | blank (T4A) / `Eo_Eor_Employee_Master.Middle_Initial` (T4/RL-1) | FMO23 Field 13 |
| `addrLine1` | `Eo_Eor_Loan_Out_Corp.Addr_Line_1` → `Eo_Eor_Employee_Address.Addr_Line_1` | FMO23 Field 15 |
| `addrLine2` | `Eo_Eor_Loan_Out_Corp.Addr_Line_2` → `Eo_Eor_Employee_Address.Addr_Line_2` | FMO23 Field 16 |
| `city` | `Eo_Eor_Loan_Out_Corp.City` → `Eo_Eor_Employee_Address.City` | FMO23 Field 17 |
| `countryIndicator` | Derived from `Eo_Eor_Loan_Out_Corp.Country` → `Eo_Eor_Employee_Address.Country` | FMO23 Field 18 |
| `stateOrProvince` | `Eo_Eor_Loan_Out_Corp.State` → `Eo_Eor_Employee_Address.State` | FMO23 Field 19 |
| `zip` | `Eo_Eor_Loan_Out_Corp.Zip` → `Eo_Eor_Employee_Address.Zip` | FMO23 Field 20 |
| `payerName` | `Aa_Eor.Corp_Name` | FMO23 Field 24 |
| `payerAddrLine1` | `Aa_Eor.Addr_Line_1` | FMO23 Field 25 |
| `payerCity` | `Aa_Eor.City` | FMO23 Field 27 |
| `payerState` | `Aa_Eor.State` | FMO23 Field 29 |
| `payerZip` | `Aa_Eor.Zip` | FMO23 Field 30 |
| `SSN` | `Eo_Eor_Employee_Master.SSN` | ⚠️ ISSUE-F: Selected but never used in .dat output |
| `Eor_Employee_Id` | From `#tmp` (source: `Eo_Eor_Employee.Eor_Employee_Id`) | Key for JOIN to `#taxes` |

**⚠️ ISSUE-1 relevant:** `#commonfields` is keyed by `Eo_Eor_Employee.Eor_Employee_Id` (line 639). For T4A, multiple employees may map to the same `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id`, producing duplicate common fields per corporation. The `#tmp` table (lines 491-501) already captures `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id` but it is never used for T4A grouping. See Section 7.4 for the corrected T4A-specific commonfields.

#### Phase 9: Output Generation (lines 657-1265)

**Raw data output (lines 657-721):** When `@P_Raw_Data = 1`, returns a SELECT with formatted fields joined from `#commonfields` and `#taxes` on `Eor_Employee_Id`. This is the same for all formats.

**Fixed-width .dat file output (lines 722-1265):**

**Filename format (lines 723-733):**
```
CastCrew_{P|T}CAPS_{format}_Data_file{1|2}_{MMddyyyyHHmm}.dat
```
- `P` for production, `T` for test (based on DB name via `DB_NAME()`)
- File 1 for Eor_Id=1 (CAPS), File 2 for others (PAI)

**T4 output (lines 735-922):**
- Record Type 1 (lines 738-882): Employee detail record
  - JOIN: `#commonfields c JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id`
  - Also JOINs: `LEFT JOIN CapsPay.Sys_Iso_Country iso ON iso.Iso_Country = ISNULL(...)` (line 886 — for foreign country name)
  - Key output fields with exact SQL expressions:

  | CRA Box | Line | SQL Expression | Source |
  |---------|------|----------------|--------|
  | PAN | 823 | `LEFT(t.pan, 21) + SPACE(...)` | `#taxes.pan` (from `#taxes_province`) |
  | Box 10 (Province) | 824 | `LEFT(t.State, 3) + SPACE(...)` | `#taxes.State` (from `Pr_Tax_Type.State`) |
  | Box 12 (SIN) | 825 | `REPLICATE(0, 9)` | ⚠️ ISSUE-F: Hardcoded zeroes, `empm.SSN` unused |
  | Box 28(A) CPP Exempt | 826 | `'X'` | ⚠️ ISSUE-G: Hardcoded |
  | Box 28(B) EI Exempt | 827 | `'X'` | ⚠️ ISSUE-G: Hardcoded |
  | Box 14 (Taxable Wages) | 829 | `RIGHT(REPLICATE('0',10) + CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(10)), 10)` | `#taxes.grossTaxableForCAFIT` |
  | Box 22 (Income Tax) | 830 | `RIGHT(REPLICATE('0',10) + CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(10)), 10)` | `#taxes.incomeTax` |

- Record Type 3 (lines 889-921): Trailer with `#taxes_total` totals

**T4A output (lines 923-1085):**
- Record Type 1 (lines 925-1054): Contractor detail record
  - JOIN: `#commonfields c JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id` (⚠️ ISSUE-1)
  - Key output fields with exact SQL expressions:

  | CRA Box | Line | SQL Expression | Source | Issue |
  |---------|------|----------------|--------|-------|
  | Business Indicator | 1003 | `'B'` | Hardcoded — correct per FMO23 Field 43 | |
  | Box 022 (Income Tax) | 1011 | `RIGHT(REPLICATE('0',11) + CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(11)), 11)` | `#taxes.incomeTax` | |
  | Box 048 (Fees) | 1013 | `RIGHT(REPLICATE('0',11) + CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(11)), 11)` | `#taxes.grossTaxableForCAFIT` | |
  | Recipient BN | 1015 | `IIF(c.payerName='CAPS','808872808RP0001','808871404RP0001')` | Hardcoded payer PAN | ⚠️ **ISSUE-A**: Should be `Eo_Eor_Loan_Out_Corp.Fed_Id` |
  | Payer PAN | 1016 | `LEFT(t.pan, 15) + SPACE(...)` | `#taxes.pan` | |
  | Payer Name | 1017 | `LEFT(c.payerName, 40) + SPACE(...)` | `Aa_Eor.Corp_Name` via `#commonfields` | |

- Record Type 3 (lines 1059-1084): Trailer with `#taxes_total` totals

**⚠️ ISSUE-1 (T4A output JOIN at lines 1055-1057):**
```sql
-- CURRENT (BROKEN):
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id   -- ← per-employee per-province

-- CORRECTED:
FROM #commonfields_t4a c
    JOIN #taxes_t4a_corp t
        ON t.Eor_Loan_Out_Corp_Id = c.Eor_Loan_Out_Corp_Id   -- ← per-corporation
```
This produces one row per `(Eor_Employee_Id, State)` instead of one row per corporation. See Section 7.4 for full gap analysis and corrected SQL.

**⚠️ ISSUE-A (T4A Recipient BN at line 1015):**
```sql
-- CURRENT (BROKEN): Uses payer PAN instead of recipient BN
IIF(c.payerName = 'CAPS', '808872808RP0001', '808871404RP0001')

-- CORRECTED: Use corporation's Business Number from Eo_Eor_Loan_Out_Corp.Fed_Id
LEFT(ISNULL(c.recipientBN, '') + REPLICATE(' ', 15), 15)
```

**RL-1 output (lines 1086-1265):**
- Record Type 1 (lines 1088-1224): Employee detail record
  - JOIN: `#commonfields c JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id`
  - Key output fields with exact SQL expressions:

  | RQ Box | Line | SQL Expression | Source |
  |--------|------|----------------|--------|
  | Box A (Taxable Wages) | 1171 | `RIGHT(REPLICATE('0',10) + CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(10)), 10)` | `#taxes.grossTaxableForCAFIT` (QC only) |
  | Box E (QC Tax) | 1175 | `RIGHT(REPLICATE('0',10) + CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(10)), 10)` | `#taxes.incomeTax` (QC PIT preserved) |
  | SIN | 1192 | `REPLICATE(0, 9)` | ⚠️ ISSUE-F: Hardcoded zeroes |
  | PAN | 1195 | `LEFT(t.pan, 16) + SPACE(...)` | `#taxes.pan` — 16-char (differs from T4's 21-char) |

- Record Type 3 (lines 1229-1263): Trailer with `#taxes_total` totals

---

