← [Back to Master TOC](SPEC_00_MASTER.md)

### 8.10 .dat File Output Generation — Code-to-FMO23 Field Mapping

**File:** `Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql`

**Two output modes** controlled by `@P_Raw_Data`:
- `@P_Raw_Data = 1` → Raw data mode (lines 657-720): Returns individual columns for debugging/review
- `@P_Raw_Data = 0` → .dat file mode (lines 735-1265): Returns single CONCAT string per record + balancing record

**Record construction:** Each data record is a single `CONCAT(...)` of fixed-width fields. All fields are padded with `LEFT(value, len) + IIF(LEN(value) < len, SPACE(len - LEN(value)), '')` for text, or `RIGHT(REPLICATE('0', len) + CAST(...), len)` for numbers.

**Filename pattern** (lines 723-733): `CastCrew_{P|T}CAPS_{format}_Data_file{1|2}_{MMddyyyyHHmm}.dat`

#### 8.10.1 Common Fields (pos 1–800) — All Forms

All three forms (T4, T4A, RL-1) generate identical common fields. The table below maps each FMO23 field to the SQL line that produces it, the exact expression, and the originating database table.

**Source tables for `#commonfields` (built at lines 586-655):**

| Alias | Table | JOIN (line) |
|-------|-------|-------------|
| `t` | `#tmp` | Base table (line 641) |
| `addr` | `#address` → `Eo_Eor_Employee_Address` | LEFT JOIN on `Eor_Employee_Id` (line 642) |
| `loc` | `Eo_Eor_Loan_Out_Corp` | LEFT JOIN on `t.Eor_Loan_Out_Corp_Id` (line 644) |
| `emp` | `Eo_Eor_Employee` | LEFT JOIN on `t.Eor_Employee_Id` (line 647) |
| `empm` | `Eo_Eor_Employee_Master` | LEFT JOIN on `emp.Eor_Employee_Master_Id` (line 650) |
| `eor` | `Aa_Eor` | LEFT JOIN on `t.Eor_Id` (line 653) |

**`#commonfields` SELECT (lines 588-639) — current implementation:**
```sql
SELECT DISTINCT
       empm.SSN,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', loc.Corp_Name, empm.Last_Name), ''))) AS recipientLastName,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.First_Name), ''))) AS recipientFirstName,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.Middle_Initial), ''))) AS recipientInitial,
       UPPER(TRIM(COALESCE(loc.Addr_Line_1, addr.Addr_Line_1, ''))) AS addrLine1,
       UPPER(TRIM(COALESCE(loc.Addr_Line_2, addr.Addr_Line_2, ''))) AS addrLine2,
       UPPER(TRIM(COALESCE(loc.City, addr.City, ''))) AS city,
       IIF(ISNULL(loc.Country, addr.Country) = 'US', 1,
           IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) AS countryIndicator,
       -- stateOrProvince, zip, foreignProvince, foreignPostalCode, foreignCountryName
       -- all derived from COALESCE(loc.*, addr.*) with country-indicator logic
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
       t.Eor_Employee_Id
INTO #commonfields
```

**Common fields mapping — populated fields only (filler/blank fields omitted for brevity):**

| FMO23 Field | Pos | Len | SQL Line (T4A) | Current SQL Expression | DB Table.Column |
|-------------|-----|-----|----------------|----------------------|-----------------|
| 1. Record Type | 1 | 1 | 926 | `1` | Literal |
| **11. Recipient Last Name** | 56–95 | 40 | 936-939 | `LEFT(c.recipientLastName, 40)` | T4A: `Eo_Eor_Loan_Out_Corp.Corp_Name`; T4/RL-1: `Eo_Eor_Employee_Master.Last_Name` |
| **12. Recipient First Name** | 96–135 | 40 | 940-943 | `LEFT(c.recipientFirstName, 40)` | T4A: blank; T4/RL-1: `Eo_Eor_Employee_Master.First_Name` |
| 13. Recipient Initial | 136 | 1 | 944-947 | `LEFT(c.recipientInitial, 1)` | T4A: blank; T4/RL-1: `Eo_Eor_Employee_Master.Middle_Initial` |
| **15. Delivery Address** | 176–215 | 40 | 949 | `LEFT(c.addrLine1, 40)` | `COALESCE(Eo_Eor_Loan_Out_Corp.Addr_Line_1, Eo_Eor_Employee_Address.Addr_Line_1)` |
| 16. Location Address | 216–255 | 40 | 950-952 | `LEFT(c.addrLine2, 40)` or `SPACE(40)` | `COALESCE(Eo_Eor_Loan_Out_Corp.Addr_Line_2, Eo_Eor_Employee_Address.Addr_Line_2)` |
| **17. City** | 256–295 | 40 | 953 | `LEFT(c.city, 40)` | `COALESCE(Eo_Eor_Loan_Out_Corp.City, Eo_Eor_Employee_Address.City)` |
| **18. Country Indicator** | 296 | 1 | 954 | `c.countryIndicator` | Derived: `ISNULL(Eo_Eor_Loan_Out_Corp.Country, Eo_Eor_Employee_Address.Country)` → 1=US/2=CA/3=Foreign |
| **19. State/Province** | 297–298 | 2 | 955-958 | `LEFT(c.stateOrProvince, 2)` | `COALESCE(Eo_Eor_Loan_Out_Corp.State, Eo_Eor_Employee_Address.State)` |
| **20. ZIP/Postal Code** | 299–308 | 10 | 959 | `LEFT(c.zip, 10)` | `COALESCE(Eo_Eor_Loan_Out_Corp.Zip, Eo_Eor_Employee_Address.Zip)` |
| 23. Foreign Country | 347–386 | 40 | 968-971 | `LEFT(c.foreignCountryName, 40)` | `COALESCE(Eo_Eor_Loan_Out_Corp.Country, Eo_Eor_Employee_Address.Country)` **⚠️ ISSUE-D** |
| **24. Payer Name** | 387–426 | 40 | 972 | `LEFT(c.payerName, 40)` | `Aa_Eor.Corp_Name` |
| **25. Payer Address** | 427–466 | 40 | 973-976 | `LEFT(c.payerAddrLine1, 40)` | `Aa_Eor.Addr_Line_1` |
| 26. Payer Location Addr | 467–506 | 40 | 977-980 | `LEFT(c.payerAddrLine2, 40)` | `Aa_Eor.Addr_Line_2` |
| **27. Payer City** | 507–546 | 40 | 981 | `LEFT(c.payerCity, 40)` | `Aa_Eor.City` |
| **28. Payer Country** | 547 | 1 | 982 | `1` (literal) | Hardcoded US — `Aa_Eor` is US-based |
| **29. Payer State** | 548–549 | 2 | 983 | `LEFT(c.payerState, 2)` | `Aa_Eor.State` |
| **30. Payer ZIP** | 550–559 | 10 | 984 | `LEFT(c.payerZip, 10)` | `Aa_Eor.Zip` |
| 33. Payer Foreign Country | 598–637 | 40 | 987 | `SPACE(40)` | **⚠️ ISSUE-E**: FMO23 says "Required if Country=1" |
| 34. Employee Status Code | 638 | 1 | 988 | `c.employeeStatusCode` = `SPACE(1)` | Hardcoded blank (line 635) |
| **35. Contact Name** | 639–660 | 22 | 989-992 | `LEFT(c.employerContactName, 22)` | Hardcoded `'Bethany Suarez'` (line 636) |
| 36. Contact Area Code | 661–663 | 3 | 993 | `c.contactAreaCode` | Hardcoded `'818'` (line 637) |
| **37. Contact Telephone** | 664–671 | 8 | 994-997 | `LEFT(c.contactTelephoneNumber, 8)` | Hardcoded `'8486022'` (line 638) |
| **43. Business Indicator** | 689 | 1 | 1003 | T4A: `'B'`; T4: `SPACE(1)` (line 818); RL-1: `SPACE(1)` (line 1166) | Literal per form type |

**Filler/static fields (pos 2–55, 137–175, 560–597, 672–800):** All `SPACE(n)` or `REPLICATE(0,n)` — no database source.

**Common fields total: 800 bytes** ✅

#### 8.10.2 T4 Form-Specific Fields (pos 801–1553)

**SQL lines:** 822–881 (within T4 CONCAT block starting at line 738)
**Record length:** 1,553 bytes

| FMO23 Field | Pos | Len | CRA Box | SQL Line | Current SQL Expression | DB Table.Column |
|-------------|-----|-----|---------|----------|----------------------|-----------------|
| 45. Form Type | 801–805 | 5 | — | 822 | `LEFT(@P_format, 5)` = "T4" | Script parameter |
| **46. PAN** | 806–826 | 21 | 54 | 823 | `LEFT(t.pan, 21)` | `#taxes.pan` ← `#taxes_province.pan` ← Hardcoded per `@P_Eor_Id`/`@P_format` (lines 457-468) |
| **47. Province** | 827–829 | 3 | 10 | 824 | `LEFT(t.State, 3)` | `#taxes.State` ← `#taxes_province.State` ← `Pr_Tax_Type.State` |
| **48. SIN** | 830–838 | 9 | 12 | 825 | `REPLICATE(0,9)` | **⚠️ ISSUE-F**: `Eo_Eor_Employee_Master.SSN` available in `c.SSN` but unused |
| 49. Exempt CPP/QPP | 839 | 1 | 28(A) | 826 | `'X'` | **⚠️ ISSUE-G**: Hardcoded exempt for ALL |
| 50. Exempt EI | 840 | 1 | 28(B) | 827 | `'X'` | **⚠️ ISSUE-G**: Hardcoded exempt for ALL |
| 51. Employment Code | 841–842 | 2 | 29 | 828 | `SPACE(2)` | Blank |
| **52. Employment Income** | 843–852 | 10 | **14** | 829 | `RIGHT(REPLICATE('0',10)+CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(10)),10)` | `#taxes.grossTaxableForCAFIT` ← `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` |
| **53. Income Tax** | 853–862 | 10 | **22** | 830 | `RIGHT(REPLICATE('0',10)+CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(10)),10)` | `#taxes.incomeTax` ← `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` (fed+prov, excl QC PIT) |
| 54–62. Boxes 16-52 | 863–952 | 90 | 16,24,17,26,18,44,20,46,52 | 831-839 | `REPLICATE(0,10)` × 9 | Not populated |
| 63. RPP/DPSP Reg # | 953–973 | 21 | 50 | 840 | `SPACE(21)` | Not populated |
| 64–87. Other Info 1–12 | 974–1117 | 144 | varies | 841-864 | `REPLICATE(0,2)+REPLICATE(0,10)` × 12 | Not populated |
| 88–104. Filler/trailing | 1118–1553 | 436 | varies | 865-881 | Spaces/zeroes | Dental=`1` (line 879); PPIP/CPP2/QPP2 zeroes |

**T4 output JOIN (lines 883-887):**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
    LEFT JOIN CapsPay.Sys_Iso_Country iso
        ON c.foreignCountryName = iso.Iso
```

#### 8.10.3 T4A Form-Specific Fields (pos 801–1447)

**SQL lines:** 1007–1053 (within T4A CONCAT block starting at line 925)
**Record length:** 1,447 bytes

| FMO23 Field | Pos | Len | CRA Box | SQL Line | Current SQL Expression | DB Table.Column |
|-------------|-----|-----|---------|----------|----------------------|-----------------|
| 45. Form Type | 801–805 | 5 | — | 1007 | `LEFT(@P_format, 5)` = "T4A" | Script parameter |
| 46. Pension | 806–816 | 11 | 016 | 1008 | `REPLICATE(0,11)` | Not populated |
| 47. Lump Sum | 817–827 | 11 | 018 | 1009 | `REPLICATE(0,11)` | Not populated |
| 48. Self-Empl Commissions | 828–838 | 11 | 020 | 1010 | `REPLICATE(0,11)` | Not populated |
| **49. Income Tax** | 839–849 | 11 | **022** | 1011 | `RIGHT(REPLICATE('0',11)+CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(11)),11)` | `#taxes.incomeTax` ← `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` |
| 50. Annuities | 850–860 | 11 | 024 | 1012 | `REPLICATE(0,11)` | Not populated |
| **51. Fees for Services** | 861–871 | 11 | **048** | 1013 | `RIGHT(REPLICATE('0',11)+CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(11)),11)` | `#taxes.grossTaxableForCAFIT` ← `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` |
| 52. SIN | 872–880 | 9 | 012 | 1014 | `REPLICATE(0,9)` | Zeroes (correct for corporations: use BN not SIN) |
| **53. Recipient BN** | 881–895 | 15 | **013** | 1015 | `IIF(c.payerName='CAPS','808872808RP0001','808871404RP0001')` | **⚠️ ISSUE-A CRITICAL**: Should be `Eo_Eor_Loan_Out_Corp.Business_Number`, NOT payer's PAN |
| **54. Payer Account #** | 896–910 | 15 | **061** | 1016 | `LEFT(t.pan, 15)` | `#taxes.pan` ← Hardcoded per `@P_Eor_Id` (lines 463-468) ✅ |
| 55. Payer Name | 911–950 | 40 | — | 1017 | `LEFT(c.payerName, 40)` | `Aa_Eor.Corp_Name` ✅ |
| 56–79. Other Info 1–12 | 951–1118 | 168 | varies | 1018-1041 | `REPLICATE(0,3)+REPLICATE(0,11)` × 12 | Not populated |
| 80–91. Filler/trailing | 1119–1447 | 329 | varies | 1042-1053 | Spaces/zeroes | Dental=`1` (line 1053) |

**T4A output JOIN (lines 1055-1057) — ⚠️ MISSING ISO JOIN:**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
-- ⚠️ ISSUE-D: No LEFT JOIN to Sys_Iso_Country (T4 has it at line 886)
-- ⚠️ ISSUE-1: JOIN on Eor_Employee_Id produces per-employee-per-province rows
```

#### 8.10.4 RL-1 Form-Specific Fields (pos 801–1884)

**SQL lines:** 1170–1223 (within RL-1 CONCAT block starting at line 1088)
**Record length:** 1,884 bytes

| FMO23 Field | Pos | Len | RQ Box | SQL Line | Current SQL Expression | DB Table.Column |
|-------------|-----|-----|--------|----------|----------------------|-----------------|
| 45. Form Type | 801–805 | 5 | — | 1170 | `LEFT(@P_format, 5)` = "RL-1" | Script parameter |
| **46. Employment Income** | 806–815 | 10 | **A** | 1171 | `RIGHT(REPLICATE('0',10)+CAST(CAST(t.grossTaxableForCAFIT*100 AS INT) AS VARCHAR(10)),10)` | `#taxes.grossTaxableForCAFIT` ← `Ps_Eor_Tax.Amount_Calculated_On * @Us_To_CA_exchange_rate` (QC only) |
| 47–49. Boxes B,C,D | 816–845 | 30 | B,C,D | 1172-1174 | `REPLICATE(0,10)` × 3 | Not populated |
| **50. QC Income Tax** | 846–855 | 10 | **E** | 1175 | `RIGHT(REPLICATE('0',10)+CAST(CAST(t.incomeTax*100 AS INT) AS VARCHAR(10)),10)` | `#taxes.incomeTax` ← `Ps_Eor_Tax.Amount * @Us_To_CA_exchange_rate` (QC PIT only, via State='QC' filter at line 530) |
| 51–66. Boxes F–U | 856–1015 | 160 | F–U | 1176-1191 | `REPLICATE(0,10)` × 16 | Not populated |
| 67. SIN | 1016–1024 | 9 | — | 1192 | `REPLICATE(0,9)` | **⚠️ ISSUE-F**: `Eo_Eor_Employee_Master.SSN` available in `c.SSN` but unused |
| 68–69. Reference/Slip # | 1025–1042 | 18 | — | 1193-1194 | `SPACE(9)` × 2 | Not populated |
| **70. Account #/BN** | 1043–1058 | 16 | — | 1195 | `LEFT(t.pan, 16)` | `#taxes.pan` ← Hardcoded per `@P_Eor_Id` (lines 457-461) ✅ |
| 71–98. Filler/trailing | 1059–1884 | 826 | varies | 1196-1223 | Spaces/zeroes | Box V/W zeroes; 4 Additional Info zeroes |

**RL-1 output JOIN (lines 1225-1227) — ⚠️ MISSING ISO JOIN:**
```sql
FROM #commonfields c
    JOIN #taxes t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
-- ⚠️ ISSUE-D: No LEFT JOIN to Sys_Iso_Country (T4 has it at line 886)
```

#### 8.10.5 Balancing Records (Record Type 3)

Each file ends with a balancing record summarizing totals per PAN. Source: `#taxes_total` table (lines 538-555).

**`#taxes_total` query (lines 545-555):**
```sql
INSERT INTO #taxes_total (pan, grossTaxableForCAFIT, incomeTax)
SELECT t.pan,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes t
GROUP BY t.pan;
```

**T4 Balancing Record (lines 889-921) — 348 bytes:**

| FMO23 Field | Pos | Len | SQL Line | Current SQL Expression | DB Origin |
|-------------|-----|-----|----------|----------------------|-----------|
| 1. Record Type | 1 | 1 | 890 | `3` | Literal |
| 2. Form Type | 2–6 | 5 | 891 | `LEFT(@P_format, 5)` | Parameter |
| 3. Total Box 14 | 7–19 | 13 | 892 | `RIGHT(REPLICATE('0',13)+CAST(CAST(t.grossTaxableForCAFIT*100 AS BIGINT) AS VARCHAR(13)),13)` | `#taxes_total.grossTaxableForCAFIT` |
| 4. Total Box 22 | 20–32 | 13 | 893 | `RIGHT(REPLICATE('0',13)+CAST(CAST(t.incomeTax*100 AS BIGINT) AS VARCHAR(13)),13)` | `#taxes_total.incomeTax` |
| 5–12. Total Boxes 16-46 | 33–128 | 96 | 894-901 | `REPLICATE(0,12)` × 8 | Not populated |
| 13. Total Box 52 | 129–141 | 13 | 902 | `REPLICATE(0,13)` | Not populated |
| 14–25. Other Info totals | 142–285 | 144 | 903-914 | `REPLICATE(0,12)` × 12 | Not populated |
| 26. PAN | 286–300 | 15 | 915 | `LEFT(t.pan, 15)` | `#taxes_total.pan` |
| 27–30. PPIP/CPP2/QPP2 | 301–348 | 48 | 916-919 | `REPLICATE(0,12)` × 4 | Not populated |

**T4A Balancing Record (lines 1059-1084) — 1,266 bytes:**

| FMO23 Field | Pos | Len | SQL Line | Current SQL Expression | DB Origin |
|-------------|-----|-----|----------|----------------------|-----------|
| 1. Record Type | 1 | 1 | 1060 | `3` | Literal |
| 2. Form Type | 2–6 | 5 | 1061 | `LEFT(@P_format, 5)` | Parameter |
| 3–5. Total Boxes 016,018,020 | 7–51 | 45 | 1062-1064 | `REPLICATE(0,15)` × 3 | Not populated |
| **6. Total Box 022** | 52–66 | 15 | 1065 | `RIGHT(REPLICATE('0',15)+CAST(CAST(t.incomeTax*100 AS BIGINT) AS VARCHAR(15)),15)` | `#taxes_total.incomeTax` ✅ |
| 7. Total Box 024 | 67–81 | 15 | 1066 | `REPLICATE(0,15)` | Not populated |
| **8. Total Box 048** | 82–96 | 15 | 1067 | `RIGHT(REPLICATE('0',15)+CAST(CAST(t.grossTaxableForCAFIT*100 AS BIGINT) AS VARCHAR(15)),15)` | `#taxes_total.grossTaxableForCAFIT` ✅ |
| 9–20. Other Info totals | 97–240 | 144 | 1068-1079 | `REPLICATE(0,12)` × 12 | Not populated |
| 21. Payer Account # | 241–255 | 15 | 1080 | `LEFT(t.pan, 15)` | `#taxes_total.pan` ✅ |
| 22–23. Filler | 256–1266 | 1011 | 1081-1082 | `SPACE(661)+SPACE(350)` | — |

**RL-1 Balancing Record (lines 1229-1263) — 1,200 bytes:**

| FMO23 Field | Pos | Len | SQL Line | Current SQL Expression | DB Origin |
|-------------|-----|-----|----------|----------------------|-----------|
| 1. Record Type | 1 | 1 | 1230 | `3` | Literal |
| 2. Form Type | 2–6 | 5 | 1231 | `LEFT(@P_format, 5)` | Parameter |
| **3. Total Box A** | 7–18 | 12 | 1232 | `RIGHT(REPLICATE('0',12)+CAST(CAST(t.grossTaxableForCAFIT*100 AS BIGINT) AS VARCHAR(12)),12)` | `#taxes_total.grossTaxableForCAFIT` ✅ |
| 4–6. Total Boxes B,C,D | 19–54 | 36 | 1233-1235 | `REPLICATE(0,12)` × 3 | Not populated |
| **7. Total Box E** | 55–66 | 12 | 1236 | `RIGHT(REPLICATE('0',12)+CAST(CAST(t.incomeTax*100 AS BIGINT) AS VARCHAR(12)),12)` | `#taxes_total.incomeTax` ✅ |
| 8–23. Total Boxes F–U | 67–258 | 192 | 1237-1252 | `REPLICATE(0,12)` × 16 | Not populated |
| 24. Account #/BN | 259–274 | 16 | 1253 | `REPLICATE(0,16)` | Not populated |
| 25–32. Remaining | 275–1200 | 926 | 1254-1261 | `REPLICATE(0,12)` × 7 + `SPACE(842)` | — |

