# Quick Commands Reference - Tax Calculation Refactoring

## Verification Commands

### 1. Verify Table Name Changes
```powershell
# Check for remaining SY_TAX_TYPE references (should return nothing)
Select-String -Path "D:\newcaps\specs\taxes\CPY-88\*.md" -Pattern "SY_TAX_TYPE"

# Verify PR_TAX_TYPE references (should return 10 instances)
Select-String -Path "D:\newcaps\specs\taxes\CPY-88\*.md" -Pattern "PR_TAX_TYPE"

# Check all markdown files
Select-String -Path "D:\newcaps\specs\**\*.md" -Pattern "SY_TAX_TYPE" -Recurse

# Check SQL files
Select-String -Path "D:\newcaps\**\*.sql" -Pattern "SY_TAX_TYPE" -Recurse
```

---

## Test Execution Commands

### Recommended: Use Unique Output Files (Maintains History)
```powershell
# Navigate to test directory
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

# Run specific test with unique timestamped files
.\run_tests.ps1 -Scenario tc020 -PayYear 2026 -EorId 1

# Run validation tests
.\run_tests.ps1 -Scenario validation -PayYear 2026 -EorId 1

# Run all capping tests
.\run_tests.ps1 -Scenario capping -PayYear 2025 -EorId 3

# View latest results
start results\report_latest.html
start results\log_latest.html
```

### Basic Test Execution (Legacy - Overwrites Files)
```powershell
# Navigate to test directory
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

# Run all tests (overwrites previous results)
robot --outputdir results futa_bcr_cost_records_tests.robot

# View results
start results\log.html
start results\report.html
```

### Targeted Test Execution
```powershell
# Run specific test case
robot -t "TC010_Scenario3_YTD_Caps_On_Current_Timecard" --outputdir results futa_bcr_cost_records_tests.robot

# Run tests with specific tag
robot --include scenario3 --outputdir results futa_bcr_cost_records_tests.robot

# Run only smoke tests
robot --include smoke --outputdir results futa_bcr_cost_records_tests.robot

# Run validation tests
robot --include validation --outputdir results futa_bcr_cost_records_tests.robot
```

### Debug Mode
```powershell
# Run with verbose logging
robot -L DEBUG --outputdir results futa_bcr_cost_records_tests.robot

# Run with trace logging
robot -L TRACE --outputdir results futa_bcr_cost_records_tests.robot

# Generate detailed log
robot --loglevel DEBUG:INFO --outputdir results futa_bcr_cost_records_tests.robot
```

### Performance Testing
```powershell
# Run performance tests only
robot -t "TC023_Performance_Cost_Generation_Stored_Procedure" --outputdir results futa_bcr_cost_records_tests.robot

# Run with time limit
robot --runtimelimit 60m --outputdir results futa_bcr_cost_records_tests.robot
```

---

## Database Commands

### Test Database Connection
```sql
-- Verify connection to TEST environment
SELECT DB_NAME() AS CurrentDatabase, @@SERVERNAME AS ServerName;

-- Check table exists
SELECT COUNT(*) FROM CapsPay.PR_TAX_TYPE WHERE Is_Deleted = 0;

-- Verify FUTA BCR tax type
SELECT * FROM CapsPay.PR_TAX_TYPE WHERE Tax_Type_Id = 13341;
```

### Manual Cleanup (if needed)
```sql
-- Cleanup test data created by automated tests
UPDATE CapsPay.Ps_Eor_Tax
SET is_deleted = 1,
    updated_on = GETDATE(),
    updated_by = 10347
WHERE tax_type_id = 13341
  AND is_deleted = 0 
  AND updated_by = 10347;

-- Verify cleanup
SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax 
WHERE tax_type_id = 13341 
  AND is_deleted = 0 
  AND updated_by = 10347;
```

### Stored Procedure Testing
```sql
-- Preview mode (no insert)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;

-- Execute mode (with insert)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1;
```

---

## Git Commands (Optional)

### Commit Changes
```bash
# Stage documentation changes
git add specs/taxes/CPY-88/*.md
git add REFACTORING-SUMMARY.md
git add TABLE-NAME-CHANGES.md
git add REFACTORING-VALIDATION-CHECKLIST.md

# Commit with descriptive message
git commit -m "Refactor: Change SY_TAX_TYPE to PR_TAX_TYPE across tax documentation

- Updated 10 table name references in 4 documentation files
- Validated test suite optimization (TC010, TC012 already optimized)
- Confirmed data cleanup script implementation
- Created refactoring summary and validation documentation

Related: CPY-4767"

# Push changes
git push origin feature/cpy-4767-refactor
```

---

## Documentation Review Commands

### Open Documentation Files
```powershell
# Open main refactoring summary
code D:\newcaps\REFACTORING-SUMMARY.md

# Open validation checklist
code D:\newcaps\REFACTORING-VALIDATION-CHECKLIST.md

# Open table name changes reference
code D:\newcaps\TABLE-NAME-CHANGES.md

# Open all tax specs
code D:\newcaps\specs\taxes\CPY-88\*.md
```

---

## Environment Variables (for tests)

### Set Environment
```powershell
# Set test environment
$env:ENVIRONMENT = "TEST"

# Set database details
$env:DB_NAME = "Caps_Pay_Payroll_Test"
$env:DB_HOST = "cpas-db-qa1.dev.aws.castandcrew.com"

# Run tests with environment
robot --variable ENVIRONMENT:TEST --outputdir results futa_bcr_cost_records_tests.robot
```

---

## Common Issues & Fixes

### Issue: Connection Timeout
```powershell
# Increase connection timeout in test file
# Edit line ~102: Connection Timeout=30 → Connection Timeout=60

# Or run with retry
for ($i=1; $i -le 3; $i++) {
    robot --outputdir results futa_bcr_cost_records_tests.robot
    if ($LASTEXITCODE -eq 0) { break }
    Write-Host "Retry attempt $i..."
    Start-Sleep -Seconds 5
}
```

### Issue: Test Data Conflict
```sql
-- Check for existing test data
SELECT * FROM CapsPay.Ps_Eor_Tax 
WHERE tax_type_id = 13341 
  AND updated_by = 10347
  AND is_deleted = 0;

-- Manual cleanup if needed
UPDATE CapsPay.Ps_Eor_Tax
SET is_deleted = 1, updated_on = GETDATE()
WHERE tax_type_id = 13341 AND updated_by = 10347;
```

### Issue: Python/Robot Framework Not Found
```powershell
# Check Python installation
python --version

# Install Robot Framework
pip install robotframework robotframework-databaselibrary

# Install database driver
pip install pyodbc

# Verify installation
robot --version
```

---

## Performance Monitoring

### Check Stored Procedure Performance
```sql
-- Enable execution time
SET STATISTICS TIME ON;

EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;

SET STATISTICS TIME OFF;

-- Check I/O statistics
SET STATISTICS IO ON;

EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;

SET STATISTICS IO OFF;
```

---

## Report Generation

### Generate HTML Test Report
```powershell
# Run tests with custom report name
robot --outputdir results --name "FUTA BCR Cost Records Tests" `
      --report "FUTA_BCR_Test_Report_$(Get-Date -Format 'yyyyMMdd_HHmmss').html" `
      futa_bcr_cost_records_tests.robot

# Generate report from existing output
rebot --outputdir results --name "FUTA BCR Tests" results/output.xml
```

---

**Quick Reference Created:** April 7, 2026  
**Last Updated:** April 7, 2026

