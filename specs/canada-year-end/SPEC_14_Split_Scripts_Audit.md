← [Back to Master TOC](SPEC_00_MASTER.md)

## 17. Split Script Audit: T4A and RL-1

### 17.1 Background

Initiative to split the combined script (`CPY-2685_Canada_Data_Extracts.sql`) into 3 form-specific scripts:
- **T4:** Not yet created
- **T4A:** `cpy-4471 canada T4A script.sql` (820 lines)
- **RL-1:** `cpy-4476 Canada RL-1 Script.sql` (744 lines)

Both T4A and RL-1 scripts were audited against:
1. `Is_Deleted = 0` convention (ISSUE-9)
2. Test employee exclusion (ISSUE-10)
3. Prior-year adjustment exclusion (ISSUE-8)
4. All previously documented issues (ISSUE-A through ISSUE-5)

### 17.2 T4A Script (`cpy-4471 canada T4A script.sql`)

#### Carried-Over Issues (not fixed in split)

| Issue | Lines | Description |
|-------|-------|-------------|
| ISSUE-9 (D1) | 29 | `Ps_Pay_Sheet` missing `Is_Deleted = 0` — Phase 1 Block 1 |
| ISSUE-9 (D2) | 64 | `Ps_Pay_Sheet` missing `Is_Deleted = 0` — Phase 1 Block 2 |
| ISSUE-9 (D3) | 406-408 | `Pr_Tax_Type` missing `Is_Deleted = 0` — Phase 5 Part 2 |
| ISSUE-9 (D4) | 428-429 | `Pr_Tax_Type` missing `Is_Deleted = 0` — Phase 6 |
| ISSUE-9 (D5) | 452 | `Eo_Eor_Employee` missing `Is_Deleted = 0` — #tmp |
| ISSUE-10 | N/A | No test employee exclusion anywhere |
| ISSUE-8 | N/A | No `Is_Prior_Year_W2` check (NOT EXISTS is present) |
| ISSUE-A | 750 | Recipient BN = payer PAN (hardcoded) |
| ISSUE-1 | 791 | T4A joined by `Eor_Employee_Id`, not per corporation |
| ISSUE-2 | 146-148 | `OR pt.Tax_Type_Id = 9074` still included |
| ISSUE-3 | 137-139 | `Pr_Invoice` JOIN causing duplicates |
| ISSUE-4 | 435-441 | `#CAFIT` dead code |
| ISSUE-5 | 425 | `#taxes_province.rownum` unused |
| Unused JOINs | 125-127, 134-136 | `Cl_Client`, `Aa_Employee_Type` in Phase 2 |

#### New Issues Introduced in T4A Script

**ISSUE-N1: Phase 5 Part 2 UNION ALL Rendered Dead**
**Severity: HIGH | Line 268**

`#gross_tch` INSERT hardcodes `'' AS Work_State` (line 268). Phase 5 Part 2 JOIN `gt.Work_State = pt.State AND pt.Country = 'CA'` matches NOTHING because no `Pr_Tax_Type` has `State = ''`. The entire UNION ALL Part 2 is effectively **dead code** — prorated FIT is lost.

**ISSUE-N2: Amount_Calculated_On Hardcoded to 0**
**Severity: CRITICAL | Line 387**

Phase 5 Part 1 uses `0 AS Amount_Calculated_On` instead of the original `Amount_Calculated_On` (actual taxable base from `Ps_Eor_Tax`). Since Part 2 is dead (N1), `grossTaxableForCAFIT` through the entire pipeline = 0.

**Result: T4A Box 048 (Fees for Services) = $0.00 for ALL slips.**

Original script Part 1 (line 423): `Amount_Calculated_On AS Amount_Calculated_On` — uses actual value.

**ISSUE-N3: Hardcoded Tax_Type_Id 9074 in Part 2**
**Severity: MEDIUM | Line 397**

Part 2 uses `9074 AS Tax_Type_Id` instead of `pt.Tax_Type_Id`. Moot since N1 makes Part 2 dead, but still wrong. Original uses `pt.Tax_Type_Id`.

**ISSUE-N4: Duplicate Column in Raw Data Output**
**Severity: LOW | Lines 611-612**

`recipientLastName` is selected twice in the raw data `SELECT`.

---

### 17.3 RL-1 Script (`cpy-4476 Canada RL-1 Script.sql`)

#### Carried-Over Issues (not fixed in split)

| Issue | Lines | Description |
|-------|-------|-------------|
| ISSUE-9 (D1) | 29 | `Ps_Pay_Sheet` missing `Is_Deleted = 0` — Phase 1 Block 1 |
| ISSUE-9 (D2) | 66 | `Ps_Pay_Sheet` missing `Is_Deleted = 0` — Phase 1 Block 2 |
| ISSUE-9 (D3) | 314-316 | `Pr_Tax_Type` missing `Is_Deleted = 0` — Phase 5 Part 2 |
| ISSUE-9 (D4) | 337-338 | `Pr_Tax_Type` missing `Is_Deleted = 0` — Phase 6 |
| ISSUE-9 (D5) | 361-362 | `Eo_Eor_Employee` missing `Is_Deleted = 0` — #tmp |
| ISSUE-10 | N/A | No test employee exclusion anywhere |
| ISSUE-8 | N/A | No `Is_Prior_Year_W2` check (NOT EXISTS is present) |
| ISSUE-3 | 138-140 | `Pr_Invoice` JOIN causing duplicates |
| ISSUE-4 | 344-350 | `#CAFIT` dead code |
| ISSUE-5 | 334 | `#taxes_province.rownum` unused |
| Unused JOINs | 126-128, 135-137 | `Cl_Client`, `Aa_Employee_Type` in Phase 2 |

#### New Issues Introduced in RL-1 Script

**ISSUE-N5: Amount_Calculated_On Hardcoded to 0**
**Severity: CRITICAL | Line 305**

Same as T4A N2. Phase 5 Part 1 uses `0 AS Amount_Calculated_On`. Combined with N6, Box A (Employment Income) is now sourced entirely from Part 2's `gt.G_Gross` instead of from `Ps_Eor_Tax.Amount_Calculated_On`.

**Result: Box A value sourced differently than original — potential incorrect amounts.**

Original script Part 1 (line 423): `Amount_Calculated_On AS Amount_Calculated_On` — uses actual value.

**ISSUE-N6: Phase 5 Part 2 Behavioral Change (Was Excluded, Now Included)**
**Severity: HIGH | Lines 308-317**

In the original script, Part 2 was **EXCLUDED** for RL-1 (`WHERE @P_format != 'RL-1'`). The new RL-1 script **INCLUDES** Part 2 (with QC filter). This reverses the original logic:
- **Original:** `grossTaxableForCAFIT` = SUM of `Ps_Eor_Tax.Amount_Calculated_On` (Part 1 only)
- **New:** `grossTaxableForCAFIT` = SUM of `#gross_tch.G_Gross` (Part 2 only, since Part 1 hardcodes 0)

These are fundamentally different values and may produce different Box A amounts.

**ISSUE-N7: Commented-Out Debug Code**
**Severity: LOW | Lines 51, 87**

`--AND ps.Eor_Employee_Id=2038558` — debug filter left as comments. Should be removed before production.

**ISSUE-N8: Duplicate Column in Raw Data Output**
**Severity: LOW | Line 522**

`recipientLastName` is selected twice in the raw data `SELECT`. Same as T4A N4.

---

### 17.4 New Issues Summary (Split Scripts Only)

| # | Issue | Script | Severity | Impact |
|---|-------|--------|----------|--------|
| **N2** | `Amount_Calculated_On = 0` in Part 1 | T4A | **CRITICAL** | Box 048 = $0 for all slips |
| **N5** | `Amount_Calculated_On = 0` in Part 1 | RL-1 | **CRITICAL** | Box A sourced differently than original |
| **N1** | `Work_State = ''` kills Part 2 JOIN | T4A | HIGH | Prorated FIT lost entirely |
| **N6** | Part 2 included (was excluded for RL-1) | RL-1 | HIGH | Behavioral change from original |
| **N3** | Hardcoded `9074 AS Tax_Type_Id` | T4A | MEDIUM | Wrong ID in Part 2 (moot due to N1) |
| N4 | Duplicate `recipientLastName` column | T4A | LOW | Raw data output cosmetic |
| N7 | Commented-out debug code | RL-1 | LOW | Cleanup before production |
| N8 | Duplicate `recipientLastName` column | RL-1 | LOW | Raw data output cosmetic |

### 17.5 Conclusion

Both split scripts are **copy-paste of the original with format-specific hardcoding** but:
1. **None of the previously documented issues were fixed** (ISSUE-A, 1, 2, 3, 4, 5, 8, 9, 10)
2. **Two CRITICAL regressions introduced** (N2, N5) — `Amount_Calculated_On` hardcoded to 0, zeroing Box 048 / altering Box A
3. **One HIGH behavioral change** (N6) — RL-1 Part 2 now included (was excluded in original)
4. **One HIGH dead code issue** (N1) — T4A Work_State blanked, killing the Part 2 JOIN

**Recommendation:** Fix all issues in the original combined script FIRST, then split into form-specific scripts. Splitting before fixing multiplies the maintenance burden (same fix needed 3 times).

---
