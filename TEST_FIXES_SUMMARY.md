# Test Fixes Summary - Index and Variable Issues

## Date: April 11, 2026

## Summary
Fixed multiple index and variable issues in the Robot Framework test file where tests were trying to access fields from billing data when working with cost data (SUITE_COMMON_COST_DATA).

## Root Cause
The tests are using preloaded cost data (SUITE_COMMON_COST_DATA) which is loaded from the `CapsPay.Ps_Eor_Tax` table with joins. The data structure has 17 fields (indices 0-16), but some tests were:
1. Using incorrect index numbers (e.g., [17], [18], [20] which don't exist)
2. Referencing billing table fields (like `billing_tax_id`) that aren't in cost data
3. Having misleading comments about field mappings

## Correct SUITE_COMMON_COST_DATA Structure

From the `Load Common Test Data` keyword (lines 377-395):

```
[0]  = cost.Ps_Eor_Tax_Id
[1]  = cost.Timecard_Header_Id
[2]  = cost.State
[3]  = cost.Amount_Calculated_On
[4]  = cost.Amount
[5]  = cost.Taxable_Amount
[6]  = cost.Tax_Rate
[7]  = cost.Pay_Year_Month
[8]  = ps.Eor_Employee_Id
[9]  = ps.Pay_Year
[10] = ig.Eor_Id
[11] = ig.Client_Id
[12] = ig.Pay_Date
[13] = ea.State (Resident_State)
[14] = cost.Timecard_Header_Void_Id
[15] = cost.Created_On
[16] = btax.Work_State
```

**IMPORTANT:** Billing fields like `Timecard_Billing_Tax_Id`, `Amount_Billed_On`, etc. are NOT in this data structure.

## Fixes Applied

### 1. TC047_Late_Posted_Prior_Year_Payment (Lines ~2880-2926)

**Issues Fixed:**
- Incorrect comment mentioning non-existent indices
- Used `${record[14]}` for `amount_billed_on` - but [14] is `Timecard_Header_Void_Id`
- Used undefined variable `${billing_tax_id}` - should be `${cost_id}`

**Changes Made:**
- Updated comment: [0]=Ps_Eor_Tax_Id, [9]=Pay_Year, [15]=Created_On, [3]=Amount_Calculated_On
- Changed `${amount_billed_on}` to `${amount_calculated_on}` using `${record[3]}`
- Changed `${billing_tax_id}` to `${cost_id}` throughout
- Updated log messages to use "Cost" instead of "Billing"

### 2. TC049_Leap_Year_Handling (Lines ~2927-2979)

**Issues Fixed:**
- Used `${record[20]}` for created_on - [20] doesn't exist
- Used `${record[16]}` for billing_tax_id - [16] is Work_State
- Used `${record[10]}` for pay_year - should be [9]
- Used undefined variable `${billing_tax_id}`

**Changes Made:**
- Changed `${record[20]}` to `${record[15]}` for created_on
- Changed `${billing_tax_id}` to `${cost_id}` using `${record[0]}`
- Changed `${record[10]}` to `${record[9]}` for pay_year
- Updated log messages to use "Cost" instead of "Billing"

### 3. TC033_Extremely_Large_Single_Payment (Lines ~2384-2437)

**Issues Fixed:**
- Used non-existent indices [18], [17] and wrong indices [9], [12]
- Used `amount_billed_on` and `billing_tax_id` variables
- Incorrect index comment

**Changes Made:**
- Fixed all variable assignments to use correct indices:
  - `${record[18]}` → `${record[3]}` (Amount_Calculated_On)
  - `${record[16]}` → `${record[0]}` (Ps_Eor_Tax_Id as cost_id)
  - `${record[9]}` → `${record[8]}` (Employee_Id)
  - `${record[12]}` → `${record[10]}` (Eor_Id)
  - `${record[17]}` → `${record[16]}` (Work_State)
- Changed variable names from billing to cost terminology
- Updated comment: [3]=Amount_Calculated_On, [0]=Ps_Eor_Tax_Id, [8]=Employee_Id, [10]=Eor_Id, [16]=Work_State

### 4. TC035_Multiple_Records_Same_Day (Line ~2485)

**Issues Fixed:**
- Comment said [15]=Bill_Record_Created_On

**Changes Made:**
- Changed to correct field name: [15]=Created_On

### 5. TC050_First_Day_Of_Year_Processing (Lines ~2981-3025)

**Issues Fixed:**
- Tried to access `${record[20]}`, `${record[18]}` - don't exist
- Used `${record[16]}` for billing_tax_id - [16] is Work_State
- Used `${record[10]}` for pay_year - should be [9]

**Changes Made:**
- Changed `${record[20]}` to `${record[15]}` for created_on
- Changed `${billing_tax_id}` to `${cost_id}` using `${record[0]}`
- Changed `${record[10]}` to `${record[9]}` for pay_year
- Changed `${record[18]}` to `${record[3]}` for amount
- Changed variable from `amount_billed_on` to `amount_calculated_on`

### 6. TC038_Future_Dated_Transaction (Lines ~2589-2626)

**Issues Fixed:**
- Used `${record[15]}` for pay_date - [15] is Created_On, not Pay_Date
- Used `${record[20]}` - doesn't exist
- Used `billing_tax_id` variable

**Changes Made:**
- Changed `${record[15]}` to `${record[12]}` for pay_date
- Changed `${record[20]}` to `${record[15]}` for created_on
- Changed `${billing_tax_id}` to `${cost_id}` using `${record[0]}`
- Updated log messages

### 7. TC054 (Lines ~3803-3821)

**Issues Fixed:**
- Used `${record[16]}` for billing_tax_id - [16] is Work_State
- Used `${record[17]}` for work_state - doesn't exist
- Used `${record[9]}` for employee_id - should be [8]

**Changes Made:**
- Changed logic to check `${work_state}` from `${record[16]}`
- Removed billing_tax_id variable
- Fixed employee_id to use `${record[8]}`
- Updated comment explaining that Work_State presence indicates billing data

## Testing Recommendations

1. **Run the affected tests** to ensure they now execute without index errors
2. **Validate data accuracy** - ensure the corrected fields make sense in context
3. **Review test logic** - verify tests are checking the right data (cost vs billing)

## Notes

- The distinction between cost and billing data is critical
- Cost data comes from `CapsPay.Ps_Eor_Tax` table
- Billing data comes from `CapsPay.Tc_Timecard_Billing_Tax` table
- SUITE_COMMON_COST_DATA contains cost table data with limited billing info via LEFT JOIN (only Work_State at index [16])
- If tests need actual billing fields beyond Work_State, they should query SUITE_BILLING_SUMMARY_DATA or make separate queries

## Files Modified

- `d:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot`

## Validation

All syntax errors have been checked and cleared using get_errors tool.

