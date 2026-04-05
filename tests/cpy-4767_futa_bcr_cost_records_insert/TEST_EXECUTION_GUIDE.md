# Test Execution Guide
## FUTA BCR Cost Records - CPY-4767

**Last Updated:** April 5, 2026  
**Test Suite:** `futa_bcr_cost_records_tests.robot`  
**Total Tests:** 38  
**Stored Procedure:** `CapsPay.usp_insert_cost_records_based_on_billing`

---

## Environment Configuration

### Available Environments

| Environment | Server | Database | Purpose |
|-------------|--------|----------|---------|
| **DEV** | cpas-db-dev1.dev.aws.castandcrew.com | Caps_Pay_Payroll_Dev_Redesign | Development & Initial Testing |
| **TEST** | cpas-db-qa1.dev.aws.castandcrew.com | Caps_Pay_Payroll_Test | QA Testing & Validation |
| **STAGE** | [To Be Configured] | [To Be Configured] | Pre-Production Validation |
| **PRODUCTION** | [To Be Configured] | [To Be Configured] | Live System |

### Switching Environments

**Robot Framework:** Edit `${ENVIRONMENT}` in test file
```robotframework
${ENVIRONMENT}      DEV    # Change to 'TEST' for TEST environment
```

**Manual SQL Tests:** Edit `USE` statement
```sql
USE Caps_Pay_Payroll_Test;  -- For TEST environment
```

---

## Important: Chronological Processing

**CRITICAL:** All tests and the stored procedure process records based on **`Tc_Timecard_Billing_Tax.Created_On`** timestamp, NOT invoice date or pay period.

**Processing Order:**
1. `eor_id` - Group by EOR (Payroll Company)
2. `eor_employee_id` - Group by Employee within EOR
3. `timecard_header_id` - Group by timecard
4. `bill_record_created_on` (`Tc_Timecard_Billing_Tax.Created_On`) - Billing record creation timestamp

**Why?** This ensures YTD calculations and cap enforcement happen in the exact sequence billing records were created, preventing timing-based errors.

**Tax Type ID:** 13341 (Supplemental BCR / FUTA BCR for CA, CT, NY)

---

## Quick Start

### Step 1: Install Dependencies
```powershell
cd D:\newcaps\tests
pip install -r requirements.txt
```

### Step 2: Verify Setup
```powershell
.\verify_setup.ps1
```

### Step 3: Run Smoke Tests
```powershell
robot --include smoke futa_bcr_cost_records_tests.robot
```
**Expected:** All 3 tests should PASS ✅

---

## Recommended Test Execution Order

### Phase 1: Pre-Deployment Validation (Safe - No Data Changes)
**Duration:** ~5 minutes

```powershell
# 1. Smoke tests (connectivity, schema)
robot --include smoke futa_bcr_cost_records_tests.robot

# 2. Preview mode tests (verify SP works without inserting)
robot --include preview_mode futa_bcr_cost_records_tests.robot

# 3. Chronological processing verification
robot --test TC027_Chronological_Processing_Verification futa_bcr_cost_records_tests.robot

# 4. Parameter validation
robot --include parameter_validation futa_bcr_cost_records_tests.robot
```

**All tests above are SAFE** - they don't modify data.

---

### Phase 2: Critical Business Logic Validation
**Duration:** ~10 minutes

```powershell
# 1. Wage cap enforcement
robot --test TC011_Validate_No_Employee_Exceeds_Cap futa_bcr_cost_records_tests.robot

# 2. Multi-EOR separate caps (CRITICAL!)
robot --test TC031_Multi_EOR_Employee_Separate_Caps futa_bcr_cost_records_tests.robot

# 3. Scenario validation
robot --include scenario1 OR scenario2 OR scenario3 futa_bcr_cost_records_tests.robot
```

---

### Phase 3: Data Modification Tests (Execute Mode)
**Duration:** ~10 minutes  
⚠️ **WARNING:** These tests INSERT data into the database

```powershell
# 1. Preview safety test (confirms preview doesn't insert)
robot --test TC024_Preview_Mode_Does_Not_Insert_Records futa_bcr_cost_records_tests.robot

# 2. Execute mode functionality
robot --test TC025_Execute_Mode_Inserts_Records futa_bcr_cost_records_tests.robot

# 3. Idempotent execution (no duplicates)
robot --test TC026_Idempotent_Execution_No_Duplicates futa_bcr_cost_records_tests.robot

# 4. Transaction rollback on error
robot --test TC030_Transaction_Rollback_On_Error futa_bcr_cost_records_tests.robot
```

---

### Phase 4: Full Regression Suite
**Duration:** ~20-30 minutes

```powershell
# Run all 33 tests with detailed reporting
robot --outputdir test_results --loglevel DEBUG futa_bcr_cost_records_tests.robot

# View results
Start-Process .\test_results\report.html
```

---

## Test Categories by Tag

### Safety Level

#### 🟢 **SAFE** (Read-Only - No Data Changes)
```powershell
# All these tests are read-only
robot --include smoke OR configuration OR validation OR chronological futa_bcr_cost_records_tests.robot
```

#### 🟡 **PREVIEW ONLY** (SP Execution but No Inserts)
```powershell
robot --include preview_mode futa_bcr_cost_records_tests.robot
```

#### 🔴 **MODIFIES DATA** (Inserts Records)
```powershell
# CAUTION: These tests insert data
robot --include execute_mode futa_bcr_cost_records_tests.robot
```

---

## Test by Feature

### Stored Procedure Features

#### Preview Mode (Default)
```powershell
# TC024: Preview doesn't insert
# TC032: Preview debug columns
# TC023: Performance in preview
robot --include preview_mode futa_bcr_cost_records_tests.robot
```

#### Execute Mode
```powershell
# TC025: Execute inserts records
# TC026: Idempotent execution
# TC030: Transaction rollback
robot --include execute_mode OR transaction futa_bcr_cost_records_tests.robot
```

#### Chronological Processing
```powershell
# TC027: Verify processing order
robot --include chronological futa_bcr_cost_records_tests.robot
```

#### Multi-EOR Support ⭐ CRITICAL
```powershell
# TC031: Separate caps per EOR
# TC033: EOR filtering
robot --include multi_eor OR eor_filter futa_bcr_cost_records_tests.robot
```

---

## Test by Business Rule

### Wage Cap Enforcement ($7,000)
```powershell
robot --include capping futa_bcr_cost_records_tests.robot
```
**Tests:** TC009, TC010, TC020, TC031

### EOR Business Rules
```powershell
robot --include CAPS OR PAI futa_bcr_cost_records_tests.robot
```
**Tests:** TC013, TC014, TC017-TC019

### Three Scenarios
```powershell
# Scenario 1: YTD < $7000
robot --include scenario1 futa_bcr_cost_records_tests.robot

# Scenario 2: YTD = $7000
robot --include scenario2 futa_bcr_cost_records_tests.robot

# Scenario 3: Caps on timecard
robot --include scenario3 futa_bcr_cost_records_tests.robot
```

### Multi-Client Scenarios
```powershell
robot --include multi_client futa_bcr_cost_records_tests.robot
```
**Tests:** TC015, TC016

---

## Interpreting Test Results

### Success Output
```
TC024_Preview_Mode_Does_Not_Insert_Records          | PASS |
```
✅ Test passed - feature working as expected

### Failure Output
```
TC011_Validate_No_Employee_Exceeds_Cap              | FAIL |
No employee should exceed 7000.00 cap in year 2025. Found 3 violations.
```
❌ Test failed - data integrity issue found

### View Detailed Results
```powershell
# Open HTML report
Start-Process .\report.html

# Open detailed log
Start-Process .\log.html
```

---

## Critical Tests for Production

These tests **MUST PASS** before deploying to production:

### ✅ Must Pass Tests
```powershell
robot --test TC003_Verify_Cost_Generation_Stored_Procedure_Exists futa_bcr_cost_records_tests.robot
robot --test TC011_Validate_No_Employee_Exceeds_Cap futa_bcr_cost_records_tests.robot
robot --test TC024_Preview_Mode_Does_Not_Insert_Records futa_bcr_cost_records_tests.robot
robot --test TC025_Execute_Mode_Inserts_Records futa_bcr_cost_records_tests.robot
robot --test TC026_Idempotent_Execution_No_Duplicates futa_bcr_cost_records_tests.robot
robot --test TC027_Chronological_Processing_Verification futa_bcr_cost_records_tests.robot
robot --test TC030_Transaction_Rollback_On_Error futa_bcr_cost_records_tests.robot
robot --test TC031_Multi_EOR_Employee_Separate_Caps futa_bcr_cost_records_tests.robot
```

---

## Troubleshooting Common Issues

### Issue 1: "Connection failed"
**Solution:**
```powershell
# Test database connection
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -Q "SELECT @@VERSION"
```

### Issue 2: "Stored procedure not found"
**Solution:**
```sql
-- Verify SP exists
SELECT * FROM INFORMATION_SCHEMA.ROUTINES 
WHERE ROUTINE_NAME = 'usp_insert_cost_records_based_on_billing'
AND ROUTINE_SCHEMA = 'CapsPay'
```

### Issue 3: "No test data found"
**Solution:**
```powershell
# Run test data setup script
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -i sample_test_data_setup.sql
```

### Issue 4: "Module not found: DatabaseLibrary"
**Solution:**
```powershell
pip install --upgrade robotframework-databaselibrary
pip install --upgrade pyodbc
```

---

## Test Data Setup

### Using Sample Data
```powershell
# Execute test data setup script
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com `
       -d Caps_Pay_Payroll_Dev_Redesign `
       -E `
       -i sample_test_data_setup.sql
```

### Verify Test Data
```sql
-- Check billing records
SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Tax
WHERE Tax_Type LIKE '%Supplemental BCR%'
AND Work_State IN ('CA', 'CT', 'NY')
AND YEAR(Created_On) IN (2025, 2026);

-- Check cost records
SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax
WHERE Tax_Type_Id IN (
    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type LIKE '%Supplemental BCR%'
);
```

---

## Performance Benchmarks

### Expected Execution Times

| Test | Expected Duration | Threshold |
|------|------------------|-----------|
| TC001-TC003 (Smoke) | < 10 seconds | N/A |
| TC004-TC007 (Config) | < 30 seconds | N/A |
| TC023 (Performance) | < 30 seconds | < 60 seconds |
| TC024-TC027 (SP Tests) | < 2 minutes | N/A |
| Full Suite | < 20 minutes | < 30 minutes |

### Performance Issues
If TC023 exceeds 60 seconds:
1. Check database server load
2. Review query execution plans
3. Verify indexes on temp tables
4. Check MAXRECURSION setting

---

## CI/CD Integration

### Jenkins Example
```groovy
stage('FUTA BCR Tests') {
    steps {
        bat 'robot --outputdir test-results --xunit junit.xml tests/futa_bcr_cost_records_tests.robot'
    }
    post {
        always {
            junit 'test-results/junit.xml'
            publishHTML([
                reportDir: 'test-results',
                reportFiles: 'report.html',
                reportName: 'Robot Framework Report'
            ])
        }
    }
}
```

### Azure DevOps Example
```yaml
- task: PowerShell@2
  displayName: 'Run FUTA BCR Tests'
  inputs:
    targetType: 'inline'
    script: |
      cd tests
      robot --outputdir $(Build.ArtifactStagingDirectory)/test-results futa_bcr_cost_records_tests.robot

- task: PublishTestResults@2
  inputs:
    testResultsFormat: 'JUnit'
    testResultsFiles: '**/output.xml'
```

---

## Test Reports

### HTML Reports Location
```
D:\newcaps\tests\
├── report.html       # Summary report
├── log.html          # Detailed log
└── output.xml        # Machine-readable results
```

### Custom Output Directory
```powershell
robot --outputdir custom_results futa_bcr_cost_records_tests.robot
```

---

## Debugging Failed Tests

### Enable Debug Logging
```powershell
robot --loglevel DEBUG --include failed_tag futa_bcr_cost_records_tests.robot
```

### Run Single Failed Test
```powershell
robot --test "TC031_Multi_EOR_Employee_Separate_Caps" --loglevel DEBUG futa_bcr_cost_records_tests.robot
```

### Check Test Log
1. Open `log.html` in browser
2. Navigate to failed test
3. Expand SQL query results
4. Review assertion details

---

## Best Practices

### Before Running Tests
1. ✅ Verify database connection
2. ✅ Confirm test data exists
3. ✅ Run smoke tests first
4. ✅ Use preview mode tests before execute mode

### After Running Tests
1. ✅ Review test report
2. ✅ Investigate any failures
3. ✅ Document test results
4. ✅ Archive test artifacts

### For Production Deployment
1. ✅ Run full regression suite
2. ✅ All critical tests must pass
3. ✅ Document test results in deployment checklist
4. ✅ Keep test artifacts for audit

---

## Contact & Support

- **Test Suite Owner:** QA Team
- **Specification Owner:** Business Analyst Team
- **Database Issues:** DBA Team
- **CI/CD Issues:** DevOps Team

---

## Appendix: All Test Cases Quick Reference

| Test | Description | Tags | Safe? |
|------|-------------|------|-------|
| TC001 | Database connection | smoke | ✅ |
| TC002 | Tables exist | smoke, schema | ✅ |
| TC003 | SP exists | smoke, schema | ✅ |
| TC004 | CA 2025 rates | configuration, CA | ✅ |
| TC005 | NY 2025 rates | configuration, NY | ✅ |
| TC006 | CT 2025 rates | configuration, CT | ✅ |
| TC007 | CA 2026 rates | configuration, CA | ✅ |
| TC008 | Scenario 1 | scenario1, functional | ✅ |
| TC009 | Scenario 2 | scenario2, capping | ✅ |
| TC010 | Scenario 3 | scenario3, capping | ✅ |
| TC011 | No cap exceeded | validation, critical | ✅ |
| TC012 | Cost-billing aligned | validation | ✅ |
| TC013 | CAPS work state | eor_rules, CAPS | ✅ |
| TC014 | PAI resident state | eor_rules, PAI | ✅ |
| TC015 | Billing pool | billing_pool | ✅ |
| TC016 | Multi-client cost cap | multi_client, example4 | ✅ |
| TC017 | Jane Doe example | example1, CA_resident | ✅ |
| TC018 | Bill Bailey example | example2, CAPS | ✅ |
| TC019 | John Smith example | example3, PAI | ✅ |
| TC020 | Post-cap zero values | capping, post_cap | ✅ |
| TC021 | Taxable gross continues | capping, taxable_gross | ✅ |
| TC022 | Rate by date | tax_rates, date_based | ✅ |
| TC023 | Performance (preview) | performance, preview | ✅ |
| TC024 | Preview no insert | preview_mode, safety | ✅ |
| TC025 | Execute inserts | execute_mode, insert | ⚠️ |
| TC026 | Idempotent | idempotent, data_integrity | ⚠️ |
| TC027 | Chronological order | chronological, validation | ✅ |
| TC028 | No orphaned records | data_integrity | ✅ |
| TC029 | Billing-cost comparison | validation | ✅ |
| TC030 | Transaction rollback | transaction, error_handling | ⚠️ |
| TC031 | Multi-EOR caps | multi_eor, critical | ✅ |
| TC032 | Preview debug columns | preview_mode, debugging | ✅ |
| TC033 | EOR filtering | parameter_validation | ✅ |

**Legend:**
- ✅ Safe (Read-only)
- ⚠️ Modifies data (Execute mode or error testing)

---

## Success Criteria

### For Development Environment
- All 33 tests should PASS
- No data integrity violations
- Performance within thresholds

### For Production Deployment
**Minimum Requirements:**
- ✅ All smoke tests pass (TC001-TC003)
- ✅ All critical tests pass (TC011, TC031)
- ✅ All preview mode tests pass (TC023-TC024, TC032)
- ✅ All execute mode tests pass (TC025-TC026, TC030)
- ✅ Chronological processing verified (TC027)
- ✅ EOR parameter filtering works (TC033)

**Optional but Recommended:**
- All scenario tests pass (TC008-TC010)
- All EOR rule tests pass (TC013-TC014)
- All example scenarios pass (TC017-TC019)

---

**End of Guide**  
For detailed test descriptions, see: [README.md](./README.md)  
For test updates summary, see: [CPY-4767_Test_Updates_Summary.md](./CPY-4767_Test_Updates_Summary.md)

