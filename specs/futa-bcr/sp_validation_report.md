# Stored Procedure Validation Report
## CapsPay.usp_get_cost_records_based_on_billing

**Date:** April 4, 2026  
**Ticket:** CPY-4767  
**Validator:** AI Analysis  

---

## Executive Summary

The stored procedure `CapsPay.usp_get_cost_records_based_on_billing` has been analyzed against the FUTA BCR Cost Records specifications. 

**Overall Status:** ⚠️ **CRITICAL ISSUES FOUND**

The procedure has several critical flaws that violate the core business requirements:

1. ❌ Cost cap is calculated per EMPLOYEE only (missing EOR grouping)
2. ❌ Does not exclude records where cost records already exist
3. ❌ Does not handle tax rate changes within a calendar year
4. ❌ Missing validation against billing pool logic
5. ⚠️ Taxable_Amount field mapping may be incorrect
6. ⚠️ No filtering by specific states (CA, CT, NY)

---

## Detailed Analysis

### ✅ **CORRECT IMPLEMENTATIONS**

#### 1. Recursive CTE for Running Totals
- **Status:** ✅ CORRECT
- **Implementation:** Lines 76-191 use recursive CTE to calculate running totals per employee
- **Validation:** Properly maintains `Running_Total_Capped` and `Cumulative_Amount_Billed_On`

#### 2. Wage Cap Application
- **Status:** ✅ CORRECT
- **Implementation:** Lines 140-141 apply capping logic
- **Code:**
  ```sql
  WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
      @P_Wage_Limit - r.Running_Total_Capped
  ```
- **Validation:** Correctly limits subject wages to cap ($7,000)

#### 3. Zero Cost After Cap
- **Status:** ✅ CORRECT
- **Implementation:** Lines 134-135
- **Code:**
  ```sql
  WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
  ```
- **Validation:** Sets cost to $0 once cap is reached (matches Scenario 2)

#### 4. Ordering by Created Date
- **Status:** ✅ CORRECT
- **Implementation:** Line 53
- **Code:**
  ```sql
  ROW_NUMBER() OVER (PARTITION BY ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
  ```
- **Validation:** Processes records in chronological order

---

## ❌ **CRITICAL ISSUES**

### Issue #1: Missing EOR Grouping in Cost Cap Calculation
**Severity:** 🔴 CRITICAL  
**Specification Reference:** "Cost Rules - For Cost - the tax is calculated per EOR (payroll company) and employee"

**Current Implementation (Line 53):**
```sql
ROW_NUMBER() OVER (PARTITION BY ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
```

**Problem:**
- Only partitions by `Eor_Employee_Id` (employee)
- Missing partition by EOR (payroll company)
- This will incorrectly calculate costs across multiple EORs for the same employee

**Required Fix:**
```sql
ROW_NUMBER() OVER (PARTITION BY ps.Eor_Id, ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
```

**Business Impact:**
- If an employee works for both CAPS and PAI, the cost cap would be shared instead of separate
- Violates core business rule: "Cost - the tax is calculated per EOR (payroll company) and employee"

---

### Issue #2: No Filter to Exclude Existing Cost Records
**Severity:** 🔴 CRITICAL  
**Specification Reference:** "Data Fixes Required - A Cost record for Supplemental BCR Tax for CA, CT, or NY needs to be created per related billing record if it does not exist"

**Current Implementation:**
- Lines 36-73 select ALL billing records
- No LEFT JOIN or NOT EXISTS check against `CapsPay.Ps_Eor_Tax` table

**Problem:**
- Will attempt to create duplicate cost records
- Will process records that already have valid cost records
- No way to identify which billing records are missing cost records

**Required Fix:**
Add to WHERE clause (around line 72):
```sql
AND NOT EXISTS (
    SELECT 1 
    FROM CapsPay.Ps_Eor_Tax cost
    WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
      AND cost.Tax_Type_Id = tax.Tax_Type_Id
      AND cost.Is_Deleted = 0
)
```

**Business Impact:**
- Cannot be used for data fix without modification
- Will create duplicate cost records
- Does not identify the gap between billing and cost records

---

### Issue #3: No Handling of Tax Rate Changes Within Calendar Year
**Severity:** 🔴 CRITICAL  
**Specification Reference:** Tax Rates section - "For 2025, rates were initially set on May 28, 2025, then eliminated (set to 0%) on December 16, 2025"

**Current Implementation (Line 44):**
```sql
tax.Tax_Rate
```

**Problem:**
- Uses the tax rate from the billing record
- Spec shows rates changed mid-year in 2025:
  - CA: 3.7% (2025-05-28) → 0.0% (2025-12-16)
  - NY: 1.1% (2025-05-28) → 0.0% (2025-12-16)
  - CT: 0.8% (2025-05-28) → 0.0% (2025-12-16)

**Questions:**
1. Should cost records use the billing rate or lookup current rate?
2. How should historical data fixes handle rate changes?

**Recommendation:**
- For data fixes: Use the rate that was effective on the transaction date
- Add lookup to rate table based on `Bill_Record_Created_On` date

---

### Issue #4: No State Filtering (CA, CT, NY)
**Severity:** 🟡 MEDIUM  
**Specification Reference:** "For 2025 and 2026, the CAPS payroll system had 2 issues related to the Supplemental Tax for these 3 states: CA, CT and NY"

**Current Implementation:**
- Line 70: Filters by `@P_Tax_Type_Id` parameter only
- No filtering by state

**Problem:**
- Specification explicitly states the issue is for CA, CT, and NY states only
- Current SP will process all states for the given tax type

**Required Fix:**
Add to WHERE clause:
```sql
AND tax.Work_State IN ('CA', 'CT', 'NY')
```

**Business Impact:**
- May process states that don't have the issue
- Potential for incorrect data if used for other states

---

### Issue #5: Missing Taxable Gross Wages Tracking
**Severity:** 🟡 MEDIUM  
**Specification Reference:** Scenarios 1, 2, 3 - "Use the 'taxable gross' wages per charge to update the cost record"

**Current Implementation (Line 44):**
```sql
tax.Taxable_Amount
```

**Problem:**
- Specification distinguishes between:
  1. "Billed Calculated On" (subject wages) - maps to `Amount_Billed_On`
  2. "Taxable Gross" wages - should continue to accumulate even after cap
- Current implementation appears to use `Taxable_Amount` but doesn't track cumulative taxable gross

**From Specification:**
> "Once an employee has gross taxable wages > 7000 for that specific tax, then the subject wages should be $0 since the wages are capped but the taxable gross wages will continue to increase"

**Required Fix:**
Add cumulative taxable gross calculation that doesn't stop at cap

---

### Issue #6: No Billing Pool Consideration
**Severity:** 🟡 MEDIUM  
**Specification Reference:** "If clients share a tax 'Billing Pool' then the system only taxes per employee for one time up to the cap instead of billing per client"

**Current Implementation:**
- No reference to billing pool
- Lines 189-190 join only on `eor_employee_id`

**Problem:**
- Billing pools affect BILLING cap (per client+employee)
- Cost cap is per EOR+employee (should not be affected by billing pools)
- However, the procedure should be aware if billing was pooled

**Clarification Needed:**
- Does billing pool affect cost calculation?
- Specification states: "Cost - the tax is calculated per EOR (payroll company) and employee" (no mention of billing pool)

---

## 🔧 **RECOMMENDED FIXES**

### Fix #1: Add EOR to Partitioning
**Priority:** 🔴 CRITICAL

**Location:** Line 53

**Current Code:**
```sql
ROW_NUMBER() OVER (PARTITION BY ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
```

**Corrected Code:**
```sql
ROW_NUMBER() OVER (PARTITION BY ps.Eor_Id, ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
```

**Also Update:** Line 190 recursive join condition
```sql
ON b.eor_employee_id = r.eor_employee_id
   AND b.eor_id = r.eor_id  -- ADD THIS
   AND b.rn = r.rn + 1
```

---

### Fix #2: Add EOR_Id to Temp Table and Selection
**Priority:** 🔴 CRITICAL

**Location:** Lines 14-33 (temp table definition)

**Add Column:**
```sql
eor_id INT,
```

**Location:** Line 49 (insert into temp table)

**Add Selection:**
```sql
ps.Eor_Id,
```

---

### Fix #3: Add Filter for Existing Cost Records
**Priority:** 🔴 CRITICAL

**Location:** Lines 69-73 (WHERE clause)

**Add After Line 72:**
```sql
AND NOT EXISTS (
    SELECT 1 
    FROM CapsPay.Ps_Eor_Tax cost
    WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
      AND cost.Tax_Type_Id = tax.Tax_Type_Id
      AND cost.Is_Deleted = 0
)
```

---

### Fix #4: Add State Filter
**Priority:** 🟡 MEDIUM

**Location:** Line 73 (after @P_Pay_Year filter)

**Add:**
```sql
AND tax.Work_State IN ('CA', 'CT', 'NY')
```

---

### Fix #5: Add Cumulative Taxable Gross Calculation
**Priority:** 🟡 MEDIUM

**Location:** Throughout CTE (lines 76-191)

**Add new field for cumulative taxable gross that doesn't cap:**
```sql
CAST(Taxable_Amount AS DECIMAL(18, 2)) AS Cumulative_Taxable_Gross
```

**In recursive part:**
```sql
CAST(r.Cumulative_Taxable_Gross + b.Taxable_Amount AS DECIMAL(18, 2)) AS Cumulative_Taxable_Gross
```

---

## 📊 **TEST SCENARIOS TO VALIDATE**

### Test Case 1: Multi-EOR Employee (CRITICAL)
**Setup:**
- Employee works for both CAPS (EOR_Id=1) and PAI (EOR_Id=2)
- Each EOR has $5,000 in subject wages

**Expected Result:**
- CAPS cost: $5,000 subject wages
- PAI cost: $5,000 subject wages
- Total cost across both EORs: $10,000

**Current Behavior:**
- ❌ Would incorrectly combine to $7,000 total and cap early

---

### Test Case 2: Missing Cost Records Only
**Setup:**
- Billing record exists with $2,000 subject wages
- Cost record already exists with correct amount

**Expected Result:**
- ✅ Should NOT create a new cost record
- ✅ Should skip this billing record

**Current Behavior:**
- ❌ Would attempt to create duplicate cost record

---

### Test Case 3: Rate Change Mid-Year (2025)
**Setup:**
- CA billing record from 2025-06-15 (should use 3.7% rate)
- CA billing record from 2025-12-20 (should use 0.0% rate)

**Expected Result:**
- First record: Cost calculated at 3.7%
- Second record: Cost calculated at 0.0%

**Current Behavior:**
- Uses whatever rate is in billing record
- ⚠️ Need to verify billing records have correct historical rates

---

### Test Case 4: Example 4 (Chenna) from Specification
**Setup:**
- Employee Chenna, CAPS EOR
- 9 batches across 3 clients
- $2,500 per batch
- 3.7% rate

**Expected Result:**
- Batches 1-2: $2,500 cost each
- Batch 3: $2,000 cost (caps at $7,000)
- Batches 4-9: $0 cost
- Total cost: $7,000

**Validation:**
- ✅ Should work correctly IF EOR grouping is fixed

---

## 📋 **FIELD MAPPING VERIFICATION**

### Billing Table → Cost Table Mapping

| Specification Term | Billing Table Field | Cost Table Field | SP Variable | Status |
|-------------------|-------------------|-----------------|-------------|--------|
| Subject Wages (Billed Calculated On) | `Amount_Billed_On` | `Cost_Amount_Calculated_On` | `Cost_Amount_Calculated_On` | ✅ Correct |
| Taxable Gross Wages | `Taxable_Amount` | `Taxable_Amount` | `Taxable_Amount` | ⚠️ Not cumulative |
| Tax Amount | `Amount` | `Cost_Amount` | `Cost_Amount` | ✅ Correct |
| Tax Rate | `Tax_Rate` | `Tax_Rate` | `Tax_Rate` | ⚠️ See Issue #3 |

---

## 🎯 **COMPLIANCE SUMMARY**

### Specification Requirements vs Implementation

| Requirement | Status | Notes |
|------------|--------|-------|
| Cost cap per Employee + EOR | ❌ FAIL | Missing EOR partition |
| $7,000 wage limit | ✅ PASS | Correctly implemented |
| Zero cost after cap | ✅ PASS | Correctly sets to $0 |
| Process in date order | ✅ PASS | Orders by Created_On |
| Scenario 1: YTD < $7000 | ✅ PASS | Uses billing amounts |
| Scenario 2: YTD = $7000 | ✅ PASS | Sets to $0 |
| Scenario 3: Caps on timecard | ✅ PASS | Partial allocation works |
| Only create missing records | ❌ FAIL | No filter for existing |
| CA, CT, NY states only | ❌ FAIL | No state filter |
| Handle rate changes | ❌ FAIL | No rate lookup by date |
| Validation: No cost > $7000 | ✅ PASS | Logic prevents this |

**Compliance Score: 55%** (6 of 11 requirements)

---

## 🚨 **BLOCKERS FOR PRODUCTION USE**

1. **MUST FIX:** Add EOR_Id to partitioning (Issue #1)
2. **MUST FIX:** Add filter for existing cost records (Issue #2)
3. **SHOULD FIX:** Add state filter for CA, CT, NY (Issue #4)
4. **SHOULD INVESTIGATE:** Tax rate handling for mid-year changes (Issue #3)

---

## ✅ **RECOMMENDED NEXT STEPS**

1. **Immediate Actions:**
   - Apply Fix #1 (EOR partitioning) - CRITICAL
   - Apply Fix #2 (EOR_Id column) - CRITICAL
   - Apply Fix #3 (existing records filter) - CRITICAL
   - Apply Fix #4 (state filter) - RECOMMENDED

2. **Testing Required:**
   - Unit test with multi-EOR employee
   - Test with existing cost records
   - Test with Example 4 (Chenna scenario)
   - Validate against 2025 rate changes

3. **Documentation:**
   - Add comments explaining capping logic
   - Document parameter usage
   - Add example execution statements

4. **Code Review:**
   - Review tax rate source (billing vs lookup)
   - Verify field mappings with DBA
   - Confirm billing pool logic (if applicable)

---

## 📝 **ADDITIONAL OBSERVATIONS**

### Positive Aspects:
1. ✅ Clean recursive CTE implementation
2. ✅ Good use of temp table for performance
3. ✅ Proper NOCOUNT and isolation level settings
4. ✅ MAXRECURSION set appropriately
5. ✅ Cleanup of temp table at end

### Areas for Enhancement:
1. Add error handling (TRY/CATCH)
2. Add logging for audit trail
3. Add output parameter for rows processed
4. Consider adding validation queries
5. Add comments for complex logic sections

---

## 🔍 **QUESTIONS FOR BUSINESS ANALYSTS**

1. Should the procedure filter for only missing cost records, or recalculate all?
2. How should tax rates be determined - from billing record or rate table lookup?
3. Does billing pool configuration affect cost calculations?
4. Should there be separate procedures for 2025 vs 2026 due to rate differences?
5. What should happen if billing record has incorrect rate?

---

**Report Generated:** April 4, 2026  
**Specification Document:** futa-bcr_cost_records_insert_cpy-4767.md  
**Stored Procedure:** CapsPay.usp_get_cost_records_based_on_billing.sql  

**Status:** ⚠️ **NOT READY FOR PRODUCTION - CRITICAL FIXES REQUIRED**

