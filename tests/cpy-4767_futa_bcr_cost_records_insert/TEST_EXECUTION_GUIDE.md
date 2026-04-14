# FUTA BCR Cost Records - Test Execution Guide

**Project:** CPY-4767 - FUTA BCR Cost Records Insert  
**Version:** 1.0  
**Last Updated:** April 11, 2026  
**Status:** ✅ Production Ready

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Prerequisites](#prerequisites)
3. [Environment Setup](#environment-setup)
4. [Test Execution Phases](#test-execution-phases)
5. [Critical Test Scenarios](#critical-test-scenarios)
6. [Interpreting Results](#interpreting-results)
7. [Troubleshooting](#troubleshooting)
8. [CI/CD Integration](#cicd-integration)

---

## Quick Start

### Run Full Test Suite (Default: DEV, 2026, CAPS)

```powershell
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

robot --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```

### View Results

```powershell
Start-Process results\report.html
```

---

## Prerequisites

### Software Requirements

| Software | Version | Purpose |
|----------|---------|---------|
| Python | 3.7+ | Test execution engine |
| Robot Framework | 6.0+ | Test framework |
| DatabaseLibrary | 1.2+ | Database connectivity |
| pyodbc | 4.0+ | ODBC driver interface |
| SQL Server ODBC Driver | 17 | Database connection |

### Installation

```powershell
# Install Python packages
pip install robotframework
pip install robotframework-databaselibrary
pip install pyodbc

# Verify installation
robot --version
python -c "import pyodbc; print('pyodbc installed')"
```

### Database Access

- ✅ VPN connection to development/test network
- ✅ Windows Authentication credentials
- ✅ Read access to database tables
- ✅ Execute permission on stored procedures

### Network Requirements

- Access to: `cpas-db-dev1.dev.aws.castandcrew.com` (DEV)
- Access to: `cpas-db-qa1.dev.aws.castandcrew.com` (TEST)
- Port: 1433 (SQL Server default)

---

## Environment Setup

### Environment Variables

The test suite supports two environments:

| Variable | DEV (Default) | TEST |
|----------|---------------|------|
| Database | Caps_Pay_Payroll_Dev_Redesign | Caps_Pay_Payroll_Test |
| Server | cpas-db-dev1.dev.aws.castandcrew.com | cpas-db-qa1.dev.aws.castandcrew.com |

### Selecting Environment

```powershell
# Run in DEV (default)
robot --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot

# Run in TEST
robot --variable ENVIRONMENT:TEST --outputdir results_test futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Test Execution Phases

### Phase 1: Smoke Tests (1-2 minutes)

**Purpose:** Verify basic connectivity and schema

**Tests:**
- TC001: Database Connection
- TC002: Required Tables Exist
- TC003: Stored Procedure Exists

**Command:**
```powershell
robot --include smoke --outputdir results_smoke futa_bcr_cost_records_tests_performance_by_year.robot
```

**Success Criteria:**
- ✅ All 3 tests pass
- ✅ Database connection established
- ✅ All required tables present

**If Fails:** Check database connectivity and permissions

---

### Phase 2: Configuration Tests (1-2 minutes)

**Purpose:** Validate tax rate configuration

**Tests:**
- TC004-TC007: Tax rates for CA, NY, CT (2025-2026)

**Command:**
```powershell
robot --include configuration --outputdir results_config futa_bcr_cost_records_tests_performance_by_year.robot
```

**Success Criteria:**
- ✅ Tax rates match specification
- ✅ CA 2025: 3.7%, NY 2025: 1.1%, CT 2025: 0.8%
- ✅ CA 2026: 3.8%

**If Fails:** Verify tax configuration in database

---

### Phase 3: Functional Tests (10-20 minutes)

**Purpose:** Validate core business logic and three scenarios

**Tests:**
- TC008: Scenario 1 (YTD < $7,000)
- TC009: Scenario 2 (YTD = $7,000)
- TC010: Scenario 3 (YTD caps on current timecard)
- TC011: Validate no employee exceeds cap ⭐ CRITICAL
- TC012: Cost/Billing alignment
- TC013-TC014: EOR rules (CAPS vs PAI)
- TC016-TC019: Example scenarios

**Command:**
```powershell
robot --include functional --outputdir results_functional futa_bcr_cost_records_tests_performance_by_year.robot
```

**Success Criteria:**
- ✅ All scenarios work correctly
- ✅ $7,000 cap enforced PER STATE
- ✅ EOR rules applied correctly (CAPS work state, PAI resident state)

**If Fails:** Review stored procedure logic and specification

---

### Phase 4: Stored Procedure Tests (5-10 minutes)

**Purpose:** Validate preview/execute modes and SP behavior

**Tests:**
- TC024: Preview mode doesn't insert
- TC025: Execute mode inserts
- TC026: Idempotent execution (no duplicates)
- TC027: Chronological processing

**Command:**
```powershell
robot --include stored_procedure --outputdir results_sp futa_bcr_cost_records_tests_performance_by_year.robot
```

**Success Criteria:**
- ✅ Preview mode is read-only
- ✅ Execute mode inserts correctly
- ✅ Running twice produces same results
- ✅ Records processed in correct order

**If Fails:** Check stored procedure transaction control

---

### Phase 5: Edge Cases and Performance (15-30 minutes)

**Purpose:** Test edge cases and performance benchmarks

**Tests:**
- TC022: Negative corrections/reversals
- TC031: Zero dollar payments
- TC032: Large payment boundaries
- TC023: Performance benchmarks

**Command:**
```powershell
robot --include edge_case,performance --outputdir results_edge futa_bcr_cost_records_tests_performance_by_year.robot
```

**Success Criteria:**
- ✅ Edge cases handled gracefully
- ✅ Performance within acceptable limits (<200 seconds)
- ✅ No data integrity issues

**If Fails:** Review edge case handling in stored procedure

---

## Critical Test Scenarios

### 8 Critical Tests (Must Pass for Production)

These tests must pass 100% before production deployment:

#### 1. TC001 - Database Connection ⭐
```powershell
robot --test "TC001_Verify_Database_Connection" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Without database connectivity, nothing works

---

#### 2. TC003 - Stored Procedure Exists ⭐
```powershell
robot --test "TC003_Verify_Cost_Generation_Stored_Procedure_Exists" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Core functionality depends on this SP

---

#### 3. TC008 - Scenario 1 (Under Cap) ⭐
```powershell
robot --test "TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Most common scenario, must work correctly

---

#### 4. TC010 - Scenario 3 (Capping) ⭐
```powershell
robot --test "TC010_Scenario3_YTD_Caps_On_Current_Timecard" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Complex capping logic, per-state enforcement

---

#### 5. TC011 - No Employee Exceeds Cap ⭐⭐⭐
```powershell
robot --test "TC011_Validate_No_Employee_Exceeds_Cap" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Regulatory compliance - $7,000 cap PER STATE must be enforced

---

#### 6. TC024 - Preview Mode Safety ⭐
```powershell
robot --test "TC024_Preview_Mode_Does_Not_Insert_Records" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Preview mode must be read-only (safety feature)

---

#### 7. TC026 - Idempotency ⭐
```powershell
robot --test "TC026_Idempotent_Execution_No_Duplicates" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Must be safe to run multiple times

---

#### 8. TC031 - Multi-EOR Separate Caps ⭐⭐
```powershell
robot --test "TC031_Multi_EOR_Employee_Separate_Caps" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```
**Why Critical:** Employees working for multiple EORs must have separate caps

---

### Running All Critical Tests

```powershell
robot --include critical --outputdir results_critical futa_bcr_cost_records_tests_performance_by_year.robot
```

**Production Deployment Requirement:** All 8 critical tests must show **PASS**

---

## Parameterized Test Execution

### Test Different Years

```powershell
# Test year 2025
robot --variable PAY_YEAR:2025 --outputdir results_2025 futa_bcr_cost_records_tests_performance_by_year.robot

# Test year 2026 (default)
robot --variable PAY_YEAR:2026 --outputdir results_2026 futa_bcr_cost_records_tests_performance_by_year.robot
```

### Test Different EORs

```powershell
# Test CAPS EOR (EOR_ID = 1, default)
robot --variable EOR_ID:1 --outputdir results_caps futa_bcr_cost_records_tests_performance_by_year.robot

# Test PAI EOR (EOR_ID = 3)
robot --variable EOR_ID:3 --outputdir results_pai futa_bcr_cost_records_tests_performance_by_year.robot
```

### Combined Parameters

```powershell
# Test PAI for year 2025 in TEST environment
robot --variable PAY_YEAR:2025 --variable EOR_ID:3 --variable ENVIRONMENT:TEST --outputdir results_pai_2025_test futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Interpreting Results

### Test Report Structure

After test execution, three files are created:

1. **`report.html`** - Executive summary
2. **`log.html`** - Detailed execution log
3. **`output.xml`** - Machine-readable results

### Understanding Report Metrics

**Example Report:**
```
Total Tests: 35
Passed: 33
Failed: 2
Pass Rate: 94.3%
```

**Acceptable Results:**
- ✅ **100% pass rate** - Ready for production
- ⚠️ **95-99% pass rate** - Investigate failures
- ❌ **<95% pass rate** - Not ready for production

### Investigating Failures

1. **Open log.html** in browser
2. **Find failed test** (marked in red)
3. **Expand test details** to see error message
4. **Review SQL queries** and database state
5. **Check specification** for expected behavior

### Common Pass/Fail Patterns

#### All Tests Pass ✅
```
✅ Smoke: 3/3
✅ Configuration: 4/4
✅ Functional: 15/15
✅ Stored Procedure: 7/7
✅ Edge Cases: 6/6
```
**Action:** Proceed with deployment

#### Smoke Tests Fail ❌
```
❌ TC001: Database Connection - FAIL
```
**Action:** Fix database connectivity before proceeding

#### Critical Test Fails ❌
```
❌ TC011: Validate No Employee Exceeds Cap - FAIL
```
**Action:** **DO NOT DEPLOY** - Fix stored procedure capping logic

---

## Troubleshooting

### Issue: Database Connection Timeout

**Symptom:**
```
DatabaseError: Timeout expired
```

**Solutions:**
1. Check VPN connection
2. Verify server is accessible: `Test-NetConnection cpas-db-dev1.dev.aws.castandcrew.com -Port 1433`
3. Increase connection timeout in test file

---

### Issue: ODBC Driver Not Found

**Symptom:**
```
pyodbc.Error: ('01000', "[01000] [Microsoft][ODBC Driver Manager] Data source name not found...")
```

**Solutions:**
1. Install ODBC Driver 17: [Download Link](https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server)
2. Verify installation: `odbcad32.exe`
3. Ensure driver name matches: "ODBC Driver 17 for SQL Server"

---

### Issue: Tests Run Too Slowly

**Symptom:**
```
Test execution taking >60 minutes
```

**Solutions:**
1. Run specific EOR only: `--variable EOR_ID:1`
2. Run specific year only: `--variable PAY_YEAR:2026`
3. Run critical tests only: `--include critical`
4. Check database performance

---

### Issue: Permission Denied

**Symptom:**
```
DatabaseError: The SELECT permission was denied on the object 'Ps_Eor_Tax'
```

**Solutions:**
1. Verify database user has SELECT permissions
2. Verify database user has EXECUTE permission on stored procedure
3. Contact DBA for access

---

## CI/CD Integration

### GitLab CI Example

```yaml
# .gitlab-ci.yml
stages:
  - test

futa_bcr_tests:
  stage: test
  image: python:3.9
  before_script:
    - pip install robotframework robotframework-databaselibrary pyodbc
    - apt-get update && apt-get install -y unixodbc-dev
  script:
    - cd tests/cpy-4767_futa_bcr_cost_records_insert
    - robot --variable ENVIRONMENT:TEST --outputdir ../../test-results futa_bcr_cost_records_tests_performance_by_year.robot
  artifacts:
    when: always
    paths:
      - test-results/
    reports:
      junit: test-results/output.xml
  only:
    - merge_requests
    - main
```

### Jenkins Pipeline Example

```groovy
pipeline {
    agent any
    
    stages {
        stage('Setup') {
            steps {
                bat 'pip install robotframework robotframework-databaselibrary pyodbc'
            }
        }
        
        stage('Run Critical Tests') {
            steps {
                bat '''
                    cd tests\\cpy-4767_futa_bcr_cost_records_insert
                    robot --include critical --variable ENVIRONMENT:TEST --outputdir ..\\..\\test-results futa_bcr_cost_records_tests_performance_by_year.robot
                '''
            }
        }
        
        stage('Publish Results') {
            steps {
                robot outputPath: 'test-results'
            }
        }
    }
    
    post {
        always {
            archiveArtifacts artifacts: 'test-results/**', allowEmptyArchive: true
        }
    }
}
```

### Azure DevOps Pipeline Example

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main
      - develop

pool:
  vmImage: 'windows-latest'

steps:
- task: UsePythonVersion@0
  inputs:
    versionSpec: '3.9'
    
- script: |
    pip install robotframework robotframework-databaselibrary pyodbc
  displayName: 'Install Dependencies'

- script: |
    cd tests\cpy-4767_futa_bcr_cost_records_insert
    robot --include critical --variable ENVIRONMENT:TEST --outputdir $(Build.ArtifactStagingDirectory)\test-results futa_bcr_cost_records_tests_performance_by_year.robot
  displayName: 'Run Critical Tests'

- task: PublishTestResults@2
  inputs:
    testResultsFormat: 'JUnit'
    testResultsFiles: '$(Build.ArtifactStagingDirectory)/test-results/output.xml'
  condition: always()

- task: PublishBuildArtifacts@1
  inputs:
    pathToPublish: '$(Build.ArtifactStagingDirectory)/test-results'
    artifactName: 'TestResults'
  condition: always()
```

---

## Best Practices

### Before Running Tests

1. ✅ Ensure database is accessible
2. ✅ Verify you're in correct environment (DEV/TEST)
3. ✅ Check for any scheduled maintenance windows
4. ✅ Review recent database changes

### During Test Execution

1. ✅ Monitor test progress in console output
2. ✅ Watch for timeout warnings
3. ✅ Note any database performance issues
4. ✅ Don't interrupt test execution

### After Test Execution

1. ✅ Review report.html for summary
2. ✅ Investigate all failures in log.html
3. ✅ Archive test results with date/environment
4. ✅ Document any issues found
5. ✅ Update test data if needed

---

## Test Data Management

### Test Data Requirements

The tests require existing data in the database:
- Cost records (Ps_Eor_Tax)
- Billing records (Tc_Timecard_Billing_Tax)
- Employee records
- Invoice groups

### Creating Test Data

If test data doesn't exist, use the sample setup script:

```powershell
# Run sample data setup (if needed)
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -i sample_test_data_setup.sql -E
```

### Test Data Cleanup

Tests are **read-only** by default (they query data, don't modify it). No cleanup needed unless running execute mode tests.

---

## Performance Benchmarks

### Expected Execution Times

| Test Phase | Test Count | Expected Time |
|------------|------------|---------------|
| Smoke | 3 | 1-2 min |
| Configuration | 4 | 1-2 min |
| Functional | 15 | 10-20 min |
| Stored Procedure | 7 | 5-10 min |
| Edge Cases | 6 | 5-15 min |
| **Full Suite** | **35+** | **20-45 min** |

### Optimization Tips

1. **Run only what you need:**
   ```powershell
   # Instead of full suite
   robot --include critical --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
   ```

2. **Run single EOR:**
   ```powershell
   robot --variable EOR_ID:1 --outputdir results_caps futa_bcr_cost_records_tests_performance_by_year.robot
   ```

3. **Run specific tests:**
   ```powershell
   robot --test "TC011*" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
   ```

---

## Compliance Verification

### Pre-Production Checklist

Before deploying to production, verify:

- [ ] All 35+ tests executed
- [ ] 8 critical tests all PASS
- [ ] Test coverage: 100% of specification scenarios
- [ ] Both EORs tested (CAPS and PAI)
- [ ] Both years tested (2025 and 2026)
- [ ] Edge cases validated
- [ ] Performance within limits
- [ ] Test results documented and archived

### Production Deployment Sign-Off

Required test results for production approval:

```
✅ Test Environment: TEST
✅ Test Date: [Date]
✅ Total Tests: 35+
✅ Pass Rate: 100%
✅ Critical Tests: 8/8 PASS
✅ Performance: < 200 seconds
✅ Compliance: 100%
```

---

## Support and Contact

### Getting Help

- **Test Failures:** Review log.html, check specification
- **Environment Issues:** Contact DevOps team
- **Database Issues:** Contact DBA team
- **Specification Questions:** Review CPY-4767_futa-bcr_cost_records_insert_spec.md

### Reporting Issues

Include in your report:
- Test name and ID (TC###)
- Environment (DEV/TEST)
- Parameters used (PAY_YEAR, EOR_ID)
- Error message from log.html
- Screenshots if applicable

---

**Guide Version:** 1.0  
**Last Updated:** April 11, 2026  
**Maintained By:** QA Team  
**Status:** ✅ Production Ready

