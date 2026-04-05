# CPY-4767 Test Fix Plan - Comprehensive Analysis

## Current Status
- **Total Tests**: 38
- **Passing**: 11 (29%)
- **Failing**: 27 (71%)

## Root Cause Analysis

### Primary Issues Identified

#### 1. Database Schema Column Mismatches
**Problem**: Tests are using column names that don't exist in the actual database schema.

**Common Errors**:
```
Invalid column name 'Eor_Id'
Invalid column name 'State_Code'
Invalid column name 'Employee_Id'
Invalid column name 'Cost_Id'
```

**Root Cause**: The test file was written with assumed/theoretical column names rather than actual database schema columns.

#### 2. Table Structure Misunderstanding
**Problem**: Missing required JOINs to access employee and EOR information.

**Issue**: Employee and EOR data is in `Ps_Pay_Sheet`, not directly in `Ps_Eor_Tax`. Tests need proper JOINs via `Tc_Timecard_Header`.

#### 3. Helper Keywords in Wrong Section
**Problem**: 5 helper functions with `[Arguments]` are in the Test Cases section instead of Keywords section.

**Affected**:
- Verify Scenario 1 Cost Values
- Verify Capped Employee Cost Records
- Verify Capping Scenario Records
- Verify Billing Pool Behavior
- Verify Jane Doe Scenario

---

## Database Schema Reference

### Correct Column Mappings

| Table | Incorrect Column | Correct Column | Notes |
|-------|-----------------|----------------|-------|
| Ps_Eor_Tax | Cost_Id | Eor_Tax_Id | Primary key |
| Ps_Eor_Tax | Employee_Id | (via JOIN) | Must join to Ps_Pay_Sheet.Eor_Employee_Id |
| Ps_Eor_Tax | Eor_Id | (via JOIN) | Must join to Ps_Pay_Sheet.Eor_Id |
| Ps_Eor_Tax | State_Code | State | Different column name |
| Ps_Eor_Tax | Cost_Calculated_On | Amount_Calculated_On | Longer name |
| Ps_Eor_Tax | Tax_Amount | Amount | Shorter name |
| Ps_Eor_Tax | Taxable_Gross | Taxable_Amount | Different suffix |
| Ps_Eor_Tax | Invoice_Date | (use Pay_Year_Month) | Different field |
| Ps_Eor_Tax | Billing_Record_Id | (removed) | Use Timecard_Header_Id + Tax_Type_Id |
| Tc_Timecard_Billing_Tax | Billing_Id | Timecard_Billing_Tax_Id | Primary key |
| Tc_Timecard_Billing_Tax | State_Code | Work_State | Different name |
| Tc_Timecard_Billing_Tax | Subject_Wages | Amount_Billed_On | Different name |
| Pr_Tax_Type | (no changes) | Tax_Type_Id = 13341 | FUTA BCR tax type |

### Required JOINs Pattern

```sql
-- To get Employee and EOR information from cost records:
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id

-- Now can use:
-- ps.Eor_Employee_Id (instead of cost.Employee_Id)
-- ps.Eor_Id (instead of cost.Eor_Id)
-- cost.State (instead of cost.State_Code)
-- cost.Amount_Calculated_On (instead of cost.Cost_Calculated_On)
```

---

## Fix Priority Matrix

### Priority 1: Critical Data Validation Tests (5 tests)
**Impact**: High - These validate core business logic
**Effort**: Medium - Require JOIN and column fixes

1. **TC008_Scenario1_YTD_Less_Than_Cap** - ❌ NEEDS FIX
2. **TC009_Scenario2_YTD_Equals_Cap** - ❌ NEEDS FIX  
3. **TC010_Scenario3_YTD_Caps_On_Current** - ❌ NEEDS FIX
4. **TC011_Validate_No_Employee_Exceeds_Cap** - ❌ NEEDS FIX
5. **TC012_Validate_Cost_Billing_Alignment** - ❌ NEEDS FIX

### Priority 2: SP Execution Tests (7 tests)
**Impact**: High - These test the stored procedure directly
**Effort**: Low - Mainly parameter issues

6. **TC023_Performance_Test** - ❌ NEEDS FIX (State_Code issue)
7. **TC024_Preview_Mode** - ❌ NEEDS FIX (State_Code issue)
8. **TC025_Execute_Mode** - ❌ NEEDS FIX (State_Code issue)
9. **TC026_Idempotent_Execution** - ❌ NEEDS FIX (State_Code issue)
10. **TC027_Chronological_Processing** - ❌ NEEDS FIX (State_Code issue)
11. **TC032_Preview_Returns_Debug_Columns** - ❌ NEEDS FIX (State_Code issue)
12. **TC033_EOR_Parameter_Filtering** - ❌ NEEDS FIX (State_Code issue)

### Priority 3: Example Scenarios (3 tests)
**Impact**: Medium - Demonstrate specific use cases
**Effort**: Medium - Require data presence checks

13. **TC018_Bill_Bailey_Example** - ❌ NEEDS FIX
14. **TC019_John_Smith_Example** - ❌ NEEDS FIX
15. **TC020_Cost_Record_After_Cap** - ❌ NEEDS FIX

### Priority 4: Additional Validations (7 tests)
**Impact**: Medium - Extended validation coverage
**Effort**: Medium to High

16. **TC015_Billing_Pool** - ❌ NEEDS FIX
17. **TC016_Multi_Client_Cost_Cap** - ❌ NEEDS FIX
18. **TC021_Taxable_Gross_Continues** - ❌ NEEDS FIX
19. **TC022_Tax_Rate_Application** - ❌ NEEDS FIX
20. **TC028_Orphaned_Cost_Records** - ❌ NEEDS FIX
21. **TC025_Billing_Cost_Comparison** - ❌ NEEDS FIX (duplicate TC025!)
22. **TC031_Multi_EOR_Separate_Caps** - ❌ NEEDS FIX

### Priority 5: Helper Keywords (5 keywords)
**Impact**: High - Used by other tests
**Effort**: Low - Just move to correct section + schema fixes

23. **Verify Scenario 1 Cost Values** - ❌ NEEDS MOVE + FIX
24. **Verify Capped Employee Cost Records** - ❌ NEEDS MOVE + FIX
25. **Verify Capping Scenario Records** - ❌ NEEDS MOVE + FIX
26. **Verify Billing Pool Behavior** - ❌ NEEDS MOVE + FIX
27. **Verify Jane Doe Scenario** - ❌ NEEDS MOVE + FIX

---

## Detailed Fix Instructions

### Pattern 1: Simple Column Rename

**Before:**
```robotframework
${query}=    Catenate    SEPARATOR=${SPACE}
    ...    SELECT State_Code, Cost_Id
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type = 'FUTA BCR'
```

**After:**
```robotframework
${query}=    Catenate    SEPARATOR=${SPACE}
    ...    SELECT State, Eor_Tax_Id
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type_Id = 13341
```

### Pattern 2: Add JOINs for Employee/EOR Data

**Before:**
```robotframework
${query}=    Catenate    SEPARATOR=${SPACE}
    ...    SELECT Employee_Id, Eor_Id, Cost_Calculated_On
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE State_Code = 'CA'
```

**After:**
```robotframework
${query}=    Catenate    SEPARATOR=${SPACE}
    ...    SELECT ps.Eor_Employee_Id, ps.Eor_Id, cost.Amount_Calculated_On
    ...    FROM CapsPay.Ps_Eor_Tax cost
    ...    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
    ...    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    ...    WHERE cost.State = 'CA'
    ...    AND cost.Tax_Type_Id = 13341
```

### Pattern 3: Fix Date Filtering

**Before:**
```robotframework
WHERE YEAR(Invoice_Date) = 2025
```

**After:**
```robotframework
WHERE YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = 2025
```

### Pattern 4: Move Helper Keywords

**Before** (in Test Cases section):
```robotframework
Verify Scenario 1 Cost Values
    [Arguments]    ${results}
    [Documentation]    Verify cost values
    ...
```

**After** (in Keywords section):
```robotframework
*** Keywords ***
# ... existing keywords ...

Verify Scenario 1 Cost Values
    [Arguments]    ${results}
    [Documentation]    Verify cost values
    ...
```

---

## Execution Plan

### Phase 1: Fix High-Priority Tests (Estimated: 30 min)
1. Fix Priority 1 tests (TC008-TC012) - Core validation
2. Fix Priority 2 tests (TC023-TC027, TC032-TC033) - SP execution
3. Test and validate fixes

### Phase 2: Fix Examples and Additional Validations (Estimated: 30 min)
1. Fix Priority 3 tests (TC018-TC020) - Examples
2. Fix Priority 4 tests (TC015-TC016, TC021-TC022, TC028, TC025 dup, TC031)
3. Test and validate fixes

### Phase 3: Fix Helper Keywords (Estimated: 15 min)
1. Move 5 helper keywords to Keywords section
2. Update schema references in helpers
3. Test and validate

### Total Estimated Time: 75 minutes

---

## Success Criteria

### Target Metrics
- **Passing Tests**: 38/38 (100%) - or as many as test data allows
- **Schema Errors**: 0
- **Structure Errors**: 0

### Acceptable Outcome
- **Passing Tests**: 30+/38 (79%+)
- **Remaining Failures**: Only due to missing test data, not schema/structure issues

---

## Recommendations

### Option A: Complete All Fixes Now ✅ RECOMMENDED
**Pros:**
- Full test automation coverage
- Prevents future manual testing
- Catches regressions automatically
- Professional deliverable

**Cons:**
- 75 minutes additional effort

**Recommendation:** DO THIS - The tests are already 70% fixed, finishing will provide complete automation.

### Option B: Fix Only Critical (Priority 1-2)
**Pros:**
- Faster (30 min)
- Covers core functionality

**Cons:**
- Incomplete test coverage
- Examples won't work
- Helper keywords still broken

---

## Next Steps

1. **Immediate**: Apply fixes to Priority 1-2 tests
2. **Follow-up**: Complete Priority 3-5 fixes
3. **Validation**: Run full test suite
4. **Documentation**: Update test results summary

---

**Document Version**: 1.0  
**Created**: April 5, 2026  
**Status**: Ready for Implementation  
**Estimated Completion**: 75 minutes

