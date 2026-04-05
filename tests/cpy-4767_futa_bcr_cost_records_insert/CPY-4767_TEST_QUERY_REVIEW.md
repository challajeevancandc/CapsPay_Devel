# CPY-4767 Test Query Review - Issues Found

**Date:** April 5, 2026  
**File:** `futa_bcr_cost_records_tests.robot`  
**Status:** ⚠️ Multiple column name errors found

---

## Issues Identified

### Issue 1: Incorrect Table Schema References ❌

The test queries reference columns and relationships that don't match the actual CapsPay schema:

#### Incorrect Column Names Used:
1. ❌ `Billing_Record_Id` - Does NOT exist in `Ps_Eor_Tax`
2. ❌ `Cost_Id` - Does NOT exist in `Ps_Eor_Tax`
3. ❌ `Employee_Id` - Should be `Eor_Employee_Id`
4. ❌ `Cost_Calculated_On` - Should be `Amount_Calculated_On`
5. ❌ `Tax_Amount` - Should be `Amount`
6. ❌ `Taxable_Gross` - Should be `Taxable_Amount`
7. ❌ `Subject_Wages` - Should be `Amount_Billed_On`
8. ❌ `State_Code` - Should be `State`
9. ❌ `Invoice_Date` - Does NOT exist, should use `Pay_Year_Month` or join to get dates
10. ❌ `Billing_Id` - Should be `Timecard_Billing_Tax_Id`
11. ❌ `Tax_Rate_Configuration` table - Likely doesn't exist

---

## Correct Schema from Stored Procedure

### Ps_Eor_Tax (Cost Table) - Actual Columns:
```sql
- Eor_Tax_Id (primary key - auto identity)
- Timecard_Header_Id
- Tax_Type_Id
- State_W4_Effective_Date
- Is_Employee_Tax
- Is_Supplemental_Pay
- Is_Pending
- Country
- State (NOT State_Code)
- Amount (NOT Tax_Amount)
- Amount_Calculated_On (NOT Cost_Calculated_On)
- Taxable_Amount (NOT Taxable_Gross)
- Tax_Rate
- Geocode
- Pay_Year_Month
- Orig_Pay_Year_Month
- Tax_Type
- Is_Deleted
- Update_Count
- Created_On
- Updated_On
- Updated_By
- Timecard_Header_Void_Id
- Is_Courtesy_Tax
- Is_Tax_Relief
```

### Tc_Timecard_Billing_Tax (Billing Table) - Actual Columns:
```sql
- Timecard_Billing_Tax_Id (primary key)
- Timecard_Header_Id
- Tax_Type_Id
- Work_State (NOT State_Code)
- Amount (tax amount)
- Amount_Billed_On (subject wages)
- Taxable_Amount
- Tax_Rate
- Created_On (for chronological ordering)
- Is_Deleted
- ... (other audit fields)
```

### Key Relationships:
- ❌ There is NO direct `Billing_Record_Id` foreign key in `Ps_Eor_Tax`
- ✅ Both tables link via `Timecard_Header_Id`
- ✅ Use `Timecard_Header_Id` + `Tax_Type_Id` to match billing to cost

---

## Required Fixes

### Fix 1: Update All Column Names

| Incorrect | Correct |
|-----------|---------|
| `Cost_Id` | `Eor_Tax_Id` |
| `Employee_Id` | `Eor_Employee_Id` (from Ps_Pay_Sheet via join) |
| `Cost_Calculated_On` | `Amount_Calculated_On` |
| `Tax_Amount` | `Amount` |
| `Taxable_Gross` | `Taxable_Amount` |
| `State_Code` | `State` |
| `Subject_Wages` | `Amount_Billed_On` |
| `Billing_Id` | `Timecard_Billing_Tax_Id` |
| `Billing_Record_Id` | (Remove - use Timecard_Header_Id) |
| `Invoice_Date` | Use Pay_Year_Month or join to invoice |

### Fix 2: Correct JOIN Relationships

**Incorrect:**
```sql
FROM CapsPay.Ps_Eor_Tax c
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax b ON c.Billing_Record_Id = b.Billing_Id
```

**Correct:**
```sql
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax 
    ON cost.Timecard_Header_Id = btax.Timecard_Header_Id 
    AND cost.Tax_Type_Id = btax.Tax_Type_Id
```

### Fix 3: Get Employee_Id Through Join

**Incorrect:**
```sql
WHERE c.Employee_Id = ${employee_id}
```

**Correct:**
```sql
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
WHERE ps.Eor_Employee_Id = ${employee_id}
```

### Fix 4: Handle Date Filtering

**Incorrect:**
```sql
WHERE YEAR(Invoice_Date) = ${year}
```

**Correct:**
```sql
WHERE YEAR(CAST(CAST(Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = ${year}
```

Or better, get actual date from timecard:
```sql
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
WHERE YEAR(tch.Created_On) = ${year}
```

### Fix 5: Tax Rate Configuration

The queries reference `Tax_Rate_Configuration` table which may not exist. Tax rates are likely in `Pr_Tax_Type` or a related tax configuration table. Need to verify actual table structure.

---

## Estimated Number of Fixes Needed

- **Keywords with issues:** ~10
- **Test cases with issues:** ~25
- **Total query updates:** ~30+
- **Column name replacements:** ~100+

---

## Recommendation

Due to the extensive number of incorrect column references throughout the test file, I recommend:

1. **Create a corrected version** of the test file based on actual schema
2. **Use stored procedure preview mode** to understand actual column names
3. **Simplify test queries** to focus on key validations
4. **Rely more on manual SQL tests** (which we can write correctly)

---

## Next Steps

### Option 1: Fix All Queries (Time-Intensive)
- Update all 30+ queries
- Replace 100+ column references
- Test each query individually
- **Time:** 2-3 hours

### Option 2: Simplify Test Suite (Recommended)
- Focus on critical tests only
- Use stored procedure's preview output directly
- Validate key metrics only
- **Time:** 30-45 minutes

### Option 3: Use Manual SQL Testing Only
- Skip Robot Framework fixes for now
- Use CPY-4767_Manual_Test_Script.sql (already correct)
- Fix Robot tests later after infrastructure fixed
- **Time:** Immediate (script already ready)

---

## Recommendation: Option 3 (Manual SQL Testing)

**Reason:**
1. Robot Framework has DatabaseLibrary connection issue
2. Test queries have extensive schema mismatches
3. Manual SQL test script is already correct and ready
4. Can fix Robot tests later when infrastructure is resolved

**Action:**
Use `CPY-4767_Manual_Test_Script.sql` for immediate testing and validation.

---

**Status:** ⚠️ Test file needs extensive query corrections  
**Alternative:** ✅ Manual SQL test script (already correct)  
**Recommendation:** Use manual testing, fix automated tests later

