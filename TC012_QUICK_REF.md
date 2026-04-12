# TC012 Quick Reference

## Test Case: TC012_Validate_Cost_Billing_Alignment

### Purpose
Validates that cost and billing records are properly aligned - every billing record should have a corresponding cost record for the same timecard.

### Enhancement
✅ **Independent Implementation**: Creates its own queries instead of using SUITE_COMMON_COST_DATA

---

## Quick Run Commands

### Run for CAPS (2026)
```powershell
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --test TC012_Validate_Cost_Billing_Alignment tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

### Run for PAI (2026)
```powershell
robot --variable PAY_YEAR:2026 --variable EOR_ID:3 --test TC012_Validate_Cost_Billing_Alignment tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Test Flow

```
1. Query Database → Get TOP 30 employee IDs
2. For each employee:
   ├─ Query cost records (timecard IDs)
   ├─ Query billing records (timecard IDs)
   └─ Compare: Find billing records without cost
3. Report results and PASS/FAIL
```

---

## Validation Rule

**Rule**: Every billing record must have a corresponding cost record  
**Link**: Billing and cost records are linked by `Timecard_Header_Id`

---

## Expected Output

### Success
```
[1/3] Getting sample employee IDs via SQL query...
✓ Found 30 distinct employees from cost records
✓ Testing all 30 employees

[2/3] Validating alignment per employee...
  ✓ Employee 12345: All aligned (Billing: 15, Cost: 15)
  ✓ Employee 12346: All aligned (Billing: 8, Cost: 8)
  ...

[3/3] Final Alignment Results:
Total Employees Tested: 30
Employees with Missing Cost Records: 0
Total Missing Cost Records: 0

✓ All billing records have corresponding cost records
```

### Failure
```
  ⚠ Employee 12348: 3 billing records missing cost
    - Timecard: 789012, State: CA
    - Timecard: 789013, State: NY
    
Final Alignment Results:
Total Missing Cost Records: 5
Employees with Missing Cost Records: 2

FAIL: Found 5 missing cost records across 2 employees
```

---

## Key Changes

### Old Approach
- Used SUITE_COMMON_COST_DATA (preloaded)
- Looped through all records to extract employee IDs
- Filtered in Robot code

### New Approach
- Direct SQL query for TOP 30 employee IDs
- No dependency on suite data
- Filtered at database level

---

## Files

**Test File**: `futa_bcr_cost_records_tests_performance_by_year.robot`  
**Documentation**: `TC012_INDEPENDENT_QUERY_IMPLEMENTATION.md`

---

## Status

✅ Independent queries implemented  
✅ No syntax errors  
✅ Ready for testing

