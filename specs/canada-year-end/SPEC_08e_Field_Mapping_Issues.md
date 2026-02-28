← [Back to Master TOC](SPEC_00_MASTER.md)

#### 8.10.6 Data Flow: Pipeline Tables → Output Fields

```
                    ┌──────────────────────────────────────────────┐
                    │  Script Parameters (lines 4-8)               │
                    │  @P_Year, @P_format, @P_Eor_Id,              │
                    │  @Us_To_CA_exchange_rate, @P_Raw_Data         │
                    └────────────────┬─────────────────────────────┘
                                     │
                    ┌────────────────▼─────────────────────────────┐
                    │  Phase 1: #timecards (lines 20-124)          │
                    │  Source: Ps_Pay_Sheet → Pr_Invoice_Group →    │
                    │    Tc_Timecard_Header → Tc_Timecard_Gross/   │
                    │    Tc_Expense → Cl_Project_Location           │
                    │  + Eo_Eor_Employee (Employee_Type_Id filter)  │
                    └────────────────┬─────────────────────────────┘
                                     │
              ┌──────────────────────┼──────────────────────────────┐
              ▼                      ▼                              ▼
   ┌──────────────────┐  ┌──────────────────────┐  ┌──────────────────────────┐
   │  Phase 2:         │  │  Phase 2b: #tch       │  │  Phase 3: #gross_details  │
   │  #tax_timecards   │  │  (lines 188-200)      │  │  (lines 202-292)          │
   │  (lines 126-184)  │  │  Source:               │  │  Source:                  │
   │  Source:           │  │  Tc_Timecard_Header →  │  │  Tc_Timecard_Gross +     │
   │  Ps_Eor_Tax →     │  │  Ps_Pay_Sheet          │  │  Tc_Expense +            │
   │  Pr_Tax_Type      │  │                        │  │  Tc_Other_Pay →          │
   │  ⚠️ ISSUE-3:      │  │                        │  │  Cl_Project_Location     │
   │    Pr_Invoice JOIN │  │                        │  │                          │
   │  ⚠️ ISSUE-2:      │  │                        │  │                          │
   │    Tax_Type 9074   │  │                        │  │                          │
   └────────┬──────────┘  └──────────┬─────────────┘  └──────────┬────────────────┘
            │                        │                            │
            │               ┌────────▼────────────┐              │
            │               │  Phase 4: #gross_tch │◄─────────────┘
            │               │  (lines 295-396)     │
            │               │  FIT proration via    │
            │               │  Pr_Tax_Type (13319)  │
            │               └────────┬─────────────┘
            │                        │
            ▼                        ▼
   ┌────────────────────────────────────────────────┐
   │  Phase 5: #taxes_by_type (lines 398-449)       │
   │  UNION ALL: #tax_timecards + prorated FIT       │
   │  Quebec PIT zeroing: Tax_Type_Id=13330 (QC PIT) │
   │  → CASE WHEN @P_format!='RL-1' THEN 0           │
   │  Source: Pr_Tax_Type (State match)               │
   └────────────────────┬───────────────────────────┘
                        │
   ┌────────────────────▼───────────────────────────┐
   │  Phase 6: #taxes_province (lines 451-480)       │
   │  GROUP BY Eor_Employee_Id, Pr_Tax_Type.State     │
   │  PAN: hardcoded per @P_Eor_Id / @P_format       │
   └────────────────────┬───────────────────────────┘
                        │
   ┌────────────────────▼───────────────────────────┐     ┌──────────────────────────┐
   │  Phase 7: #taxes (lines 503-536)                │     │  #tmp (lines 491-501)    │
   │  RL-1 filter: State='QC' only                   │     │  Source: #gross_tch →     │
   │  GROUP BY Eor_Employee_Id, pan, State            │     │  Eo_Eor_Employee          │
   │  ⚠️ T4A: still per-employee per-province        │     │  (gets Eor_Loan_Out_     │
   └────────────────────┬───────────────────────────┘     │   Corp_Id, Employee_      │
                        │                                  │   Type_Id)               │
                        │     ┌────────────────────────────┴───────────┐
                        │     │  #commonfields (lines 586-655)         │
                        │     │  Source: #tmp → Eo_Eor_Employee_Address│
                        │     │  → Eo_Eor_Loan_Out_Corp                │
                        │     │  → Eo_Eor_Employee → Eo_Eor_Employee_  │
                        │     │    Master → Aa_Eor                     │
                        │     └────────────────────────────┬───────────┘
                        │                                  │
                        ▼                                  ▼
   ┌──────────────────────────────────────────────────────────────────────────┐
   │  Output JOIN:                                                            │
   │  #commonfields c JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id  │
   │  T4: + LEFT JOIN Sys_Iso_Country iso ON c.foreignCountryName = iso.Iso   │
   │  ⚠️ T4A: produces per-employee per-province (ISSUE-1)                   │
   │  ⚠️ T4A/RL-1: no Sys_Iso_Country JOIN (ISSUE-D)                         │
   └──────────────────────────────────────────────────────────────────────────┘
                        │
              ┌─────────┼─────────┐
              ▼         ▼         ▼
          T4 output  T4A output  RL-1 output
         (735-922)  (923-1085)  (1086-1265)
```

**Populated output fields — end-to-end traceability:**

| Output Field | CRA/RQ Box | Temp Table Chain | Ultimate DB Source |
|-------------|-----------|-----------------|-------------------|
| Employment Income (T4) | Box 14 | `#taxes.grossTaxableForCAFIT` ← `#taxes_province` ← `#taxes_by_type` ← `#tax_timecards.Amount_Calculated_On` | `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` |
| Fees for Services (T4A) | Box 048 | Same chain as T4 Box 14 | `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` |
| Employment Income (RL-1) | Box A | Same chain, filtered to State='QC' | `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` |
| Income Tax (T4) | Box 22 | `#taxes.incomeTax` ← `#taxes_province` ← `#taxes_by_type` ← `#tax_timecards.Amount` + prorated FIT | `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` (fed+prov, QC PIT zeroed) |
| Income Tax (T4A) | Box 022 | Same chain as T4 Box 22 | `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` |
| QC Income Tax (RL-1) | Box E | Same chain, State='QC' only | `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` (QC PIT=Tax_Type_Id 13330 only) |
| Province (T4) | Box 10 | `#taxes.State` ← `#taxes_province.State` | `Pr_Tax_Type.State` (province of the PIT tax type) |
| PAN (T4) | Box 54 | `#taxes.pan` ← `#taxes_province.pan` | Hardcoded: CAPS→`808872808RP0002`, PAI→`808871404RP0002` |
| PAN (T4A) | Box 061 | `#taxes.pan` ← `#taxes_province.pan` | Hardcoded: CAPS→`808872808RP0001`, PAI→`808871404RP0001` |
| Recipient BN (T4A) | Box 013 | Line 1015 directly | **⚠️ ISSUE-A**: Hardcoded payer PAN. Should be `Eo_Eor_Loan_Out_Corp.Business_Number` |
| SIN (T4) | Box 12 | Line 825 directly | **⚠️ ISSUE-F**: `REPLICATE(0,9)`. Should be `Eo_Eor_Employee_Master.SSN` (if it holds SIN) |
| SIN (RL-1) | Field 67 | Line 1192 directly | **⚠️ ISSUE-F**: Same |

#### 8.10.7 Issues Found in .dat File Generation — Current Code & Corrections

##### ISSUE-A (CRITICAL): Recipient BN Contains Payer's PAN

**Location:** Line 1015 of `CPY-2685_Canada_Data_Extracts.sql`

**Current code (line 1015):**
```sql
-- T4A CONCAT, Field 53 (Box 013 Recipient BN, pos 881-895, len 15):
IIF(c.payerName = 'CAPS', '808872808RP0001', '808871404RP0001'),
```
This hardcodes the **payer's** (EOR's) PAN into the Recipient BN field. Every T4A slip reports the wrong Business Number.

**Corrected code — Step 1: Add `recipientBN` to `#commonfields` (line 639):**
```sql
-- ADD after line 639 (contactTelephoneNumber) in the #commonfields SELECT:
       UPPER(TRIM(ISNULL(loc.Business_Number, ''))) AS recipientBN,
       t.Eor_Employee_Id
-- Note: loc = Eo_Eor_Loan_Out_Corp, already joined at line 644
```

**Corrected code — Step 2: Replace line 1015:**
```sql
-- REPLACE line 1015 with:
CONCAT(LEFT(c.recipientBN, 15), IIF(LEN(c.recipientBN) < 15, SPACE(15 - LEN(c.recipientBN)), '')),
```

**Prerequisite:** Verify column name. Run:
```sql
SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Eo_Eor_Loan_Out_Corp'
AND COLUMN_NAME LIKE '%Business%';
```

##### ISSUE-1 (HIGH): T4A Produces Multiple Slips Per Corporation

**Location:** Lines 503-536 (`#taxes`), 1055-1057 (T4A output JOIN)

**Current code — `#taxes` (lines 513-536):**
```sql
INSERT INTO #taxes (Eor_Employee_Id, pan, State, grossTaxableForCAFIT, incomeTax)
SELECT Eor_Employee_Id,
       pan,
       State,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes_province t
WHERE ((@P_format = 'RL-1' AND t.State = 'QC') OR (@P_format != 'RL-1'))
GROUP BY Eor_Employee_Id, pan, State;
```

**Current code — T4A output JOIN (lines 1055-1057):**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
```

**Problem:** `#taxes` has one row per `(Eor_Employee_Id, pan, State)`. For T4A, the JOIN on `Eor_Employee_Id` produces one output record per employee per province. T4A should produce ONE slip per corporation with all provinces aggregated.

**Corrected code — Add after line 555 (after `#taxes_total` INSERT):**
```sql
-- T4A corporation-level aggregation
IF @P_format = 'T4A'
BEGIN
    DROP TABLE IF EXISTS #t4a_corp_taxes;
    SELECT tmp.Eor_Loan_Out_Corp_Id,
           t.pan,
           SUM(t.grossTaxableForCAFIT) AS grossTaxableForCAFIT,
           SUM(t.incomeTax) AS incomeTax
    INTO #t4a_corp_taxes
    FROM #taxes t
        JOIN #tmp tmp
            ON tmp.Eor_Employee_Id = t.Eor_Employee_Id
    GROUP BY tmp.Eor_Loan_Out_Corp_Id,
             t.pan;

    -- T4A commonfields: one row per corporation (not per employee)
    DROP TABLE IF EXISTS #t4a_commonfields;
    SELECT DISTINCT
           loc.Eor_Loan_Out_Corp_Id,
           UPPER(TRIM(ISNULL(loc.Corp_Name, ''))) AS recipientLastName,
           SPACE(40) AS recipientFirstName,
           SPACE(1) AS recipientInitial,
           UPPER(TRIM(ISNULL(loc.Addr_Line_1, ''))) AS addrLine1,
           UPPER(TRIM(ISNULL(loc.Addr_Line_2, ''))) AS addrLine2,
           UPPER(TRIM(ISNULL(loc.City, ''))) AS city,
           IIF(ISNULL(loc.Country, '') = 'US', 1,
               IIF(ISNULL(loc.Country, '') = 'CA', 2, 3)) AS countryIndicator,
           -- ... same stateOrProvince/zip/foreign logic as #commonfields ...
           UPPER(TRIM(ISNULL(loc.Business_Number, ''))) AS recipientBN,
           UPPER(TRIM(eor.Corp_Name)) AS payerName,
           UPPER(TRIM(eor.Addr_Line_1)) AS payerAddrLine1,
           UPPER(TRIM(eor.Addr_Line_2)) AS payerAddrLine2,
           UPPER(TRIM(eor.City)) AS payerCity,
           UPPER(TRIM(eor.State)) AS payerState,
           UPPER(TRIM(eor.Zip)) AS payerZip,
           SPACE(1) AS employeeStatusCode,
           UPPER('Bethany Suarez') AS employerContactName,
           '818' AS contactAreaCode,
           '8486022' AS contactTelephoneNumber
    INTO #t4a_commonfields
    FROM #tmp tmp
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = tmp.Eor_Loan_Out_Corp_Id
               AND loc.Is_Deleted = 0
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = tmp.Eor_Id
               AND eor.Is_Deleted = 0;

    -- Update #taxes_total for T4A to use corp-level aggregation
    TRUNCATE TABLE #taxes_total;
    INSERT INTO #taxes_total (pan, grossTaxableForCAFIT, incomeTax)
    SELECT pan,
           SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
           SUM(incomeTax) AS incomeTax
    FROM #t4a_corp_taxes
    GROUP BY pan;
END;
```

**Corrected code — Replace T4A output JOIN (lines 1055-1057):**
```sql
-- REPLACE:
--   FROM #commonfields c
--       JOIN #taxes t ON t.Eor_Employee_Id = c.Eor_Employee_Id
-- WITH:
    FROM #t4a_commonfields c
        JOIN #t4a_corp_taxes t
            ON t.Eor_Loan_Out_Corp_Id = c.Eor_Loan_Out_Corp_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
```

##### ISSUE-D (LOW): T4A/RL-1 Missing ISO Country Resolution

**Location:** T4A line 1055, RL-1 line 1225

**Current code — T4A output JOIN (lines 1055-1057):**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
-- No LEFT JOIN to Sys_Iso_Country
```

**Current code — T4A Foreign Country (line 968-971):**
```sql
CONCAT(LEFT(c.foreignCountryName, 40),
       IIF(LEN(c.foreignCountryName) < 40, SPACE(40 - LEN(c.foreignCountryName)), '')),
```

**Corrected code — T4A output JOIN (add ISO JOIN):**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
    LEFT JOIN CapsPay.Sys_Iso_Country iso
        ON c.foreignCountryName = iso.Iso
```

**Corrected code — T4A Foreign Country field (replace lines 968-971):**
```sql
CONCAT(LEFT(ISNULL(iso.Country_Code, c.foreignCountryName), 40),
       IIF(LEN(ISNULL(iso.Country_Code, c.foreignCountryName)) < 40,
           SPACE(40 - LEN(ISNULL(iso.Country_Code, c.foreignCountryName))), '')),
```

**Same fix applies to RL-1 (lines 1225-1227 for JOIN, lines 1131-1134 for field).**

##### ISSUE-E (LOW): Payer Foreign Country Name Blank for US Payer

**Location:** T4A line 987; T4 line 802; RL-1 line 1150

**Current code (all forms — e.g., T4A line 987):**
```sql
SPACE(40),  -- Payer Foreign Country Name (Field 33, pos 598-637)
```

**Corrected code:**
```sql
-- FMO23: "Required if Country = 1 or 3". Payer Country = 1 (US), so populate:
CONCAT(LEFT('UNITED STATES', 40), SPACE(40 - LEN('UNITED STATES'))),
```

##### ISSUE-F (MEDIUM): SIN Always Zeroes for T4 and RL-1

**Location:** T4 line 825 (pos 830-838); RL-1 line 1192 (pos 1016-1024)

**Current code — T4 (line 825):**
```sql
REPLICATE(0, 9),  -- SIN (Box 12, pos 830-838) = 000000000
```

**Current code — RL-1 (line 1192):**
```sql
REPLICATE(0, 9),  -- SIN (pos 1016-1024) = 000000000
```

**Note:** `c.SSN` is available (from `Eo_Eor_Employee_Master.SSN`, line 589). Verify whether this column contains Canadian SINs or US SSNs before applying fix.

**Corrected code — T4 (replace line 825):**
```sql
-- IF Eo_Eor_Employee_Master.SSN contains 9-digit Canadian SIN:
RIGHT(REPLICATE('0', 9) + ISNULL(c.SSN, ''), 9),
-- IF SSN column contains US SSN and SIN is in a different column,
-- add that column to #commonfields first.
```

**Corrected code — RL-1 (replace line 1192):**
```sql
RIGHT(REPLICATE('0', 9) + ISNULL(c.SSN, ''), 9),
```

**T4A (line 1014):** Keep `REPLICATE(0,9)` — corporations use BN (Box 013), not SIN.

##### ISSUE-G (LOW): CPP/QPP and EI Exempt Flags Hardcoded on T4

**Location:** T4 lines 826-827

**Current code (lines 826-827):**
```sql
'X',  -- Exempt CPP/QPP (Box 28A, pos 839) — ALL records marked exempt
'X',  -- Exempt EI (Box 28B, pos 840) — ALL records marked exempt
```

**Expected:** "X" only for genuinely exempt employees. Since CPP/QPP/EI amounts (Boxes 16-18, 24, 26) are all zero, this is internally consistent. May be deliberate if CAPSPay does not administer CPP/QPP/EI.

**Corrected code (if CPP/QPP/EI data becomes available):**
```sql
IIF(/* employee is CPP/QPP exempt */ 1=1, 'X', ' '),  -- Box 28A
IIF(/* employee is EI exempt */ 1=1, 'X', ' '),        -- Box 28B
```
**Action:** Verify with business whether CPP/QPP/EI is handled by CAPSPay or by a separate processor. If separate, current code is correct.

#### 8.10.8 Issues Summary — .dat File Generation

| Issue | Severity | Form | Line(s) | DB Table Involved | Description | Fix Complexity |
|-------|----------|------|---------|-------------------|-------------|---------------|
| **ISSUE-A** | **CRITICAL** | T4A | 1015 | `Eo_Eor_Loan_Out_Corp` | Recipient BN = payer's PAN (should be corp's `Eo_Eor_Loan_Out_Corp.Fed_Id`) | Low — 1 column + 1 line |
| **ISSUE-1** | **HIGH** | T4A | 1055-1057, 503-536 | `#taxes`, `#tmp`, `Eo_Eor_Loan_Out_Corp` | Multiple slips per corp (need GROUP BY `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id`) | Medium — new temp tables |
| **ISSUE-F** | MEDIUM | T4, RL-1 | 825, 1192 | `Eo_Eor_Employee_Master` | SIN always zeroes (`Eo_Eor_Employee_Master.SSN` column available but unused) | Low — verify column, 1 line each |
| **ISSUE-D** | LOW | T4A, RL-1 | 1055, 1225 | `Sys_Iso_Country` | Missing ISO country JOIN (T4 has it) | Low — add LEFT JOIN |
| **ISSUE-E** | LOW | All | 987, 802, 1150 | `Aa_Eor` | Payer Foreign Country blank (FMO23: Required for US) | Trivial — 1 line each |
| **ISSUE-G** | LOW | T4 | 826-827 | — | CPP/EI exempt hardcoded 'X' for all | Low — verify with business |

---

