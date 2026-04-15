# TC056 SQL Syntax Error Fix - Summary

## Problem Identified
TC056_PAI_Employee_Works_Multiple_States was failing with SQL syntax error:
```
ProgrammingError: ('42000', "[42000] [Microsoft][ODBC Driver 17 for SQL Server][SQL Server]
Incorrect syntax near ','. (102) (SQLExecDirectW); 
[42000] Incorrect syntax near the keyword 'with'. If this statement is a common table expression, 
an xmlnamespaces clause or a change tracking context clause, the previous statement must be 
terminated with a semicolon. (319)")
```

## Root Cause
Line 5984 in the robot file had:
```sql
STRING_AGG(DISTINCT pet.State, ',') WITHIN GROUP (ORDER BY pet.State) AS cost_states
```

**SQL Server does NOT support DISTINCT directly inside STRING_AGG().**
This is invalid syntax in T-SQL.

## Solution Applied
Modified the query in TC056 (lines 5979-5997) to use a CTE (Common Table Expression):

### Before (BROKEN):
```sql
SELECT
    COUNT(DISTINCT pet.State) AS cost_state_count,
    STRING_AGG(DISTINCT pet.State, ',') WITHIN GROUP (ORDER BY pet.State) AS cost_states,
    SUM(pet.Amount_Calculated_On) AS total_cost
FROM CapsPay.Ps_Eor_Tax pet WITH (NOLOCK)
...
```

### After (FIXED):
```sql
;WITH DistinctStates AS (
    SELECT DISTINCT pet.State, ps.Eor_Employee_Id, pet.Amount_Calculated_On
    FROM CapsPay.Ps_Eor_Tax pet WITH (NOLOCK)
    ...
)
SELECT
    COUNT(DISTINCT State) AS cost_state_count,
    STRING_AGG(State, ',') WITHIN GROUP (ORDER BY State) AS cost_states,
    SUM(Amount_Calculated_On) AS total_cost
FROM DistinctStates;
```

## Key Changes
1. Added CTE to handle DISTINCT operation separately
2. Removed DISTINCT from STRING_AGG() call
3. Added semicolon (;) before WITH keyword for proper SQL statement termination
4. Applied STRING_AGG on the already-distinct result set from the CTE

## How to Verify
Run the test using:
```powershell
robot --test TC056_PAI_Employee_Works_Multiple_States `
      --outputdir test_results_tc056 `
      D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

## File Modified
- D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
  (Lines 5979-5997)

## Expected Result
TC056 should now execute without SQL syntax errors. The query will:
1. First select distinct states from the data using the CTE
2. Then aggregate those distinct states with STRING_AGG
3. Return the same logical result as the broken query intended, but with valid SQL syntax

