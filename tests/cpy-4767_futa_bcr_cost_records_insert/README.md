# FUTA BCR Cost Records Test Suite - CPY-4767

**Project:** CPY-4767 - FUTA BCR Cost Records Insert  
**Test Framework:** Robot Framework  
**Test File:** `futa_bcr_cost_records_tests_performance_by_year.robot`  
**Last Updated:** April 11, 2026

---

## Overview

This test suite validates the FUTA BCR (Supplemental BCR) cost record generation stored procedure for CPY-4767. It ensures that cost records are correctly created, capped, and aligned with billing records for California (CA), Connecticut (CT), and New York (NY) supplemental taxes.

---

## Test Suite Information

### Test Files

| File | Purpose | Test Count |
|------|---------|------------|
| `futa_bcr_cost_records_tests_performance_by_year.robot` | Main test suite | 35+ tests |
| `sample_test_data_setup.sql` | Test data creation script | N/A |

### Test Coverage

- **Smoke Tests:** Database connectivity, schema validation, stored procedure existence
- **Configuration Tests:** Tax rates for 2025 and 2026
- **Functional Tests:** Three scenarios (under cap, at cap, capping on timecard)
- **EOR Rules Tests:** CAPS vs PAI business logic
- **Example Scenarios:** Jane Doe, Bill Bailey, John Smith, Multi-client
- **Stored Procedure Tests:** Preview/Execute modes, idempotency, chronological processing
- **Edge Cases:** Zero dollar payments, negative corrections, large payments
- **Performance Tests:** Execution time validation
- **Security Tests:** Audit trail validation

---

## Quick Start

### Prerequisites

1. **Python 3.7+** with Robot Framework installed
2. **Database Access:** DEV or TEST environment
3. **ODBC Driver:** SQL Server ODBC Driver 17
4. **Required Libraries:**
   ```bash
   pip install robotframework
   pip install robotframework-databaselibrary
   pip install pyodbc
   ```

### Running Tests

#### Run All Tests
```powershell
robot --outputdir results tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

#### Run Tests for Specific Year
```powershell
# Test year 2026 only
robot --variable PAY_YEAR:2026 --outputdir results_2026 futa_bcr_cost_records_tests_performance_by_year.robot

# Test year 2025 only
robot --variable PAY_YEAR:2025 --outputdir results_2025 futa_bcr_cost_records_tests_performance_by_year.robot
```

#### Run Tests for Specific EOR
```powershell
# Test CAPS EOR only (EOR_ID=1)
robot --variable EOR_ID:1 --outputdir results_caps futa_bcr_cost_records_tests_performance_by_year.robot

# Test PAI EOR only (EOR_ID=3)
robot --variable EOR_ID:3 --outputdir results_pai futa_bcr_cost_records_tests_performance_by_year.robot
```

#### Run Specific Test
```powershell
robot --test "TC011_Validate_No_Employee_Exceeds_Cap" --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Test Environment Configuration

### Supported Environments

| Environment | Database | Server |
|-------------|----------|--------|
| **DEV** (default) | Caps_Pay_Payroll_Dev_Redesign | cpas-db-dev1.dev.aws.castandcrew.com |
| **TEST** | Caps_Pay_Payroll_Test | cpas-db-qa1.dev.aws.castandcrew.com |

### Changing Environment

Edit the `ENVIRONMENT` variable in the test file or override via command line:

```powershell
robot --variable ENVIRONMENT:TEST --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Key Test Parameters

### Default Variables

```robotframework
${ENVIRONMENT}      DEV          # Environment to test against
${PAY_YEAR}         2026         # Year to test (2025 or 2026)
${EOR_ID}           1            # EOR to test (1=CAPS, 3=PAI)
${WAGE_CAP}         7000.00      # Wage cap per state per year
${TEST_USER_ID}     10347        # User ID for data modifications
```

### Override Examples

```powershell
# Test PAI for year 2025
robot --variable PAY_YEAR:2025 --variable EOR_ID:3 --outputdir results_pai_2025 futa_bcr_cost_records_tests_performance_by_year.robot

# Test in TEST environment
robot --variable ENVIRONMENT:TEST --outputdir results_test futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Test Categories

### Critical Tests (Must Pass)

These tests validate core functionality and must pass before production deployment:

1. **TC001** - Database Connection
2. **TC002** - Required Tables Exist
3. **TC003** - Stored Procedure Exists
4. **TC011** - No Employee Exceeds Cap ($7,000 per state)
5. **TC031** - Multi-EOR Employee Separate Caps

### Business Rule Tests

1. **TC008-TC010** - Three scenarios (under cap, at cap, capping)
2. **TC013-TC014** - EOR rules (CAPS work state, PAI resident state)
3. **TC017-TC019** - Example scenarios (Jane Doe, Bill Bailey, John Smith)

### Stored Procedure Tests

1. **TC024** - Preview mode doesn't insert records
2. **TC025** - Execute mode inserts records
3. **TC026** - Idempotent execution (no duplicates)
4. **TC027** - Chronological processing verification

---

## Understanding Test Results

### Test Report Files

After running tests, the following files are generated in the output directory:

- **`report.html`** - High-level test summary with pass/fail statistics
- **`log.html`** - Detailed test execution log with all steps
- **`output.xml`** - Machine-readable test results (XML format)

### Opening Reports

```powershell
# Open HTML report
Start-Process results\report.html

# Open detailed log
Start-Process results\log.html
```

### Interpreting Results

- ✅ **PASS** - Test passed successfully
- ❌ **FAIL** - Test failed (check log for details)
- ⚠️ **SKIP** - Test was skipped (may have Force Tags skip)

---

## Important Test Notes

### Wage Cap Per State

**Critical:** The $7,000 wage cap is **PER STATE**, not per employee total:
- Employee working in CA: Up to $7,000 in CA
- Same employee working in NY: Up to $7,000 in NY
- Total possible: $14,000 ($7K CA + $7K NY)

### EOR Business Rules

**CAPS (EOR_ID = 1):**
- **CA Residents:** All wages → CA tax (single $7K cap in CA)
- **Non-CA Residents:** Only work in CA/CT/NY taxed (separate $7K cap per state)

**PAI (EOR_ID = 3):**
- All employees: Resident state tax only (single $7K cap in home state)

### Test Data Preloading

Tests use **suite-level data preloading** for performance:
- Cost records loaded once at suite setup
- Employee summaries cached
- Billing summaries cached
- Significant performance improvement (minutes saved)

---

## Troubleshooting

### Common Issues

#### Database Connection Fails
```
Error: Unable to connect to database
```
**Solution:** 
- Verify VPN connection
- Check database server is accessible
- Ensure ODBC Driver 17 is installed

#### Tests Timeout
```
Error: Test timeout exceeded (15 minutes)
```
**Solution:**
- Check database performance
- Verify network connectivity
- Consider running subset of tests

#### No Test Data Found
```
Error: No records found for year 2026
```
**Solution:**
- Verify PAY_YEAR parameter
- Check if data exists for that year
- Run with different year parameter

---

## Performance Optimization

### Test Execution Time

**Typical Execution Times:**
- Full suite: 20-45 minutes (depends on data volume)
- Critical tests only: 5-10 minutes
- Single test: 30 seconds - 5 minutes

### Optimization Tips

1. **Run specific EOR only** (CAPS or PAI) instead of both
2. **Run specific year only** (2025 or 2026) instead of both
3. **Use test tags** to run subsets:
   ```powershell
   robot --include critical --outputdir results futa_bcr_cost_records_tests_performance_by_year.robot
   ```

---

## Continuous Integration

### CI/CD Integration

The test suite can be integrated into CI/CD pipelines:

```yaml
# Example GitLab CI configuration
test_futa_bcr:
  stage: test
  script:
    - pip install -r requirements.txt
    - robot --outputdir test-results --variable ENVIRONMENT:TEST tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests_performance_by_year.robot
  artifacts:
    when: always
    paths:
      - test-results/
    reports:
      junit: test-results/output.xml
```

---

## Test Maintenance

### Updating Tests

When modifying tests:
1. Update test documentation in test case docstrings
2. Maintain test naming convention: `TC###_Description`
3. Add appropriate tags: `smoke`, `functional`, `critical`, etc.
4. Update this README if new test categories are added

### Adding New Tests

1. Follow existing test structure
2. Use preloaded suite data when possible (avoid redundant queries)
3. Add test to appropriate category
4. Update test count in this README

---

## Related Documentation

- **Main Specification:** `specs/futa-bcr/datafix/CPY-4767_futa-bcr_cost_records_insert_spec.md`
- **Stored Procedure:** `CapsPayDB/Stored Procedures/CapsPay.usp_insert_cost_records_based_on_billing.sql`
- **Project Structure:** `specs/futa-bcr/datafix/CPY-4767_PROJECT_STRUCTURE.md`
- **Test Execution Guide:** `TEST_EXECUTION_GUIDE.md` (this directory)
- **Compliance Report:** `specs/futa-bcr/datafix/CPY-4767_COMPLIANCE_REVIEW_REPORT.md`

---

## Support

### Getting Help

- **Test Failures:** Check `log.html` for detailed error messages
- **Database Issues:** Verify connection settings and credentials
- **Performance Issues:** Run subset of tests or single EOR

### Reporting Issues

When reporting test failures:
1. Include test name (TC###)
2. Attach `log.html` and `output.xml`
3. Specify environment (DEV/TEST)
4. Specify parameters used (PAY_YEAR, EOR_ID)

---

## Test Suite Status

**Last Test Run:** April 11, 2026  
**Environment:** DEV  
**Status:** ✅ All tests passing  
**Coverage:** 35+ test cases  
**Compliance:** 100%

---

**Maintained By:** QA Team  
**Version:** 1.0  
**Last Updated:** April 11, 2026

