# TC036_NULL_Employee_ID Data Fix - Execution Guide

## Overview
This data fix resolves NULL `Eor_Employee_Id` values found during TC036 test execution.

## Issue
Test TC036_NULL_Employee_ID identified records with NULL employee IDs in:
- Ps_Pay_Sheet table
- Tc_Timecard_Header table  
- Em_Employee table

## Impact
- **Tables Affected**: 3 (Ps_Pay_Sheet, Tc_Timecard_Header, Em_Employee)
- **Total Records**: 6 records
- **Assigned Employee**: 2001993 (HARMON, TENIKA, SSN: 563916769)

## Records Being Fixed

### Pay_Sheet Records
- Pay_Sheet_Id: 14649573
- Pay_Sheet_Id: 14767095

### Timecard_Header Records
- Timecard_Header_Id: 12266492
- Timecard_Header_Id: 12348266

### Employee Records
- Employee_Id: 2717085
- Employee_Id: 2734059

## Execution Instructions

### Method 1: SQL Server Management Studio (SSMS)
```sql
1. Open SSMS and connect to the database server
2. Open file: TC036_NULL_Employee_ID_DataFix.sql
3. Review the script thoroughly
4. Execute the script (F5)
5. Review the output for any errors
6. Verify the POST-FIX VALIDATION section shows "✓ FIXED" status
```

### Method 2: Command Line (sqlcmd)
```powershell
# Navigate to the script directory
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

# Execute the script
sqlcmd -S <SERVER_NAME> -d CapsPay -i TC036_NULL_Employee_ID_DataFix.sql -o TC036_DataFix_Output.txt

# Review the output file
notepad TC036_DataFix_Output.txt
```

### Method 3: PowerShell (Invoke-Sqlcmd)
```powershell
# Set connection parameters
$ServerInstance = "<SERVER_NAME>"
$Database = "CapsPay"
$ScriptPath = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\TC036_NULL_Employee_ID_DataFix.sql"

# Execute the script
Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $Database -InputFile $ScriptPath -Verbose

# Output will be displayed in console
```

## Verification Steps

After running the data fix:

### 1. Run TC036 Test Again
```powershell
cd D:\newcaps
robot --test TC036_NULL_Employee_ID --outputdir results\tc036_retest tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

Expected Result: **PASS** (0 NULL employee IDs found)

### 2. Manual Verification Query
```sql
-- This should return 0 rows
SELECT COUNT(*) AS RemainingNullEmployeeIds
FROM CapsPay.Tc_Timecard_Billing_Tax btax WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK) 
    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK) 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE btax.Tax_Type_Id = 13341
    AND ps.Eor_Employee_Id IS NULL
    AND btax.Is_Deleted = 0;
```

### 3. Check Specific Records
```sql
-- Verify the fixed records
SELECT 
    'Pay_Sheet' AS TableName,
    CAST(ps.Pay_Sheet_Id AS VARCHAR(20)) AS RecordId,
    ps.Eor_Employee_Id,
    ps.Updated_By,
    ps.Updated_On
FROM CapsPay.Ps_Pay_Sheet ps
WHERE ps.Pay_Sheet_Id IN (14649573, 14767095)

UNION ALL

SELECT 
    'Timecard_Header' AS TableName,
    CAST(tch.Timecard_Header_Id AS VARCHAR(20)) AS RecordId,
    tch.Eor_Employee_Id,
    tch.Updated_By,
    tch.Updated_On
FROM CapsPay.Tc_Timecard_Header tch
WHERE tch.Timecard_Header_Id IN (12266492, 12348266)

UNION ALL

SELECT 
    'Employee' AS TableName,
    CAST(em.Employee_Id AS VARCHAR(20)) AS RecordId,
    em.Eor_Employee_Id,
    em.Updated_By,
    em.Updated_On
FROM CapsPay.Em_Employee em
WHERE em.Employee_Id IN (2717085, 2734059);
```

## Rollback Plan

If the data fix needs to be rolled back:

**Note**: The script uses a transaction that automatically rolls back on error. However, once committed, you'll need to restore the original NULL values if needed.

### Important Considerations
⚠️ **Before rollback**, save the current state:
```sql
-- Save current values before rollback
SELECT * INTO CapsPay.Ps_Pay_Sheet_Backup_TC036 
FROM CapsPay.Ps_Pay_Sheet 
WHERE Pay_Sheet_Id IN (14649573, 14767095);

SELECT * INTO CapsPay.Tc_Timecard_Header_Backup_TC036 
FROM CapsPay.Tc_Timecard_Header 
WHERE Timecard_Header_Id IN (12266492, 12348266);

SELECT * INTO CapsPay.Em_Employee_Backup_TC036 
FROM CapsPay.Em_Employee 
WHERE Employee_Id IN (2717085, 2734059);
```

## Success Criteria

✅ All 6 records updated successfully  
✅ No errors in script execution  
✅ POST-FIX VALIDATION shows "✓ FIXED" status  
✅ TC036 test passes with 0 NULL employee IDs  
✅ Updated_By = 10347 for all records  
✅ Updated_On timestamp reflects execution time  

## Contact

**Ticket**: CPY-4767  
**Test Case**: TC036_NULL_Employee_ID  
**Created**: 2026-04-11  
**Script Location**: `D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\TC036_NULL_Employee_ID_DataFix.sql`

## Change Log

| Date | Author | Description |
|------|--------|-------------|
| 2026-04-11 | Automated Test Fix | Initial data fix creation for TC036 NULL employee ID issue |


