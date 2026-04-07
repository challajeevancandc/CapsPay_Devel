# FUTA BCR Cost Records - Test Updates Summary
## CPY-4767

**Date:** April 5, 2026  
**Updated Files:** `futa_bcr_cost_records_tests.robot`  
**Stored Procedure:** `CapsPay.usp_insert_cost_records_based_on_billing`

---

## Important: Created_On vs Invoice_Date

**CRITICAL UPDATE:**  
All processing uses **`Tc_Timecard_Billing_Tax.Created_On`** timestamp for chronological ordering, NOT invoice_date.

**Reason:** The `Created_On` field represents when the billing record was actually created in the system, ensuring records are processed in their true historical order for accurate YTD calculations and cap enforcement.

**Processing Order:** `eor_id → eor_employee_id → timecard_header_id → Created_On`

---

## Test Suite Updates

### Updated Test Cases

#### TC003 - Stored Procedure Existence Check ✅ UPDATED
- **Old:** Checked for `usp_get_cost_records_based_on_billing`
- **New:** Checks for `usp_insert_cost_records_based_on_billing`
- **Validation:** Confirms renamed stored procedure exists in database

#### TC023 - Performance Test ✅ UPDATED
- **Old:** Simple execution without parameters
- **New:** Full parameterized execution in preview mode
- **Improvements:**
  - Uses all required parameters: `@P_Eor_Id`, `@P_Tax_Type_Id`, `@P_Pay_Year`, `@P_Wage_Limit`, `@P_Updated_By`
  - Defaults to preview mode (`@P_Execute_Insert = 0`)
  - Tests performance of preview mode specifically

#### TC027 - Chronological Processing ✅ NEW TEST CASE
- **Purpose:** Verifies records are processed in specification-compliant order
- **Validation:** Checks ROW_NUMBER ordering matches: `eor_id → eor_employee_id → timecard_header_id → created_on`
- **Tags:** `chronological`, `processing_order`, `validation`

---

### New Test Cases Added

#### TC024 - Preview Mode Safety Test ✅ NEW
- **Purpose:** Verify preview mode does NOT insert records
- **Method:**
  1. Count cost records before preview
  2. Execute SP with `@P_Execute_Insert = 0`
  3. Count cost records after preview
  4. Assert counts are equal (no changes)
- **Tags:** `preview_mode`, `stored_procedure`, `safety`

#### TC025 - Execute Mode Functionality ✅ NEW
- **Purpose:** Verify execute mode DOES insert records
- **Method:**
  1. Count missing cost records
  2. Execute SP with `@P_Execute_Insert = 1`
  3. Count missing cost records after
  4. Assert count decreased (records inserted)
- **Tags:** `execute_mode`, `stored_procedure`, `insert`

#### TC026 - Idempotent Operation Test ✅ NEW
- **Purpose:** Verify SP can run multiple times without creating duplicates
- **Method:**
  1. Execute SP in execute mode
  2. Count cost records
  3. Execute SP again
  4. Assert count unchanged (no duplicates)
- **Tags:** `idempotent`, `stored_procedure`, `data_integrity`

#### TC028 - Orphaned Records Check ✅ RENUMBERED
- **Old Number:** TC024
- **New Number:** TC028
- **Purpose:** Detect cost records without valid billing records

#### TC030 - Transaction Rollback Test ✅ NEW
- **Purpose:** Verify automatic rollback on error
- **Method:**
  1. Execute SP with invalid parameters
  2. Verify transaction rolls back
  3. Assert no records inserted
- **Tags:** `transaction`, `error_handling`, `rollback`

#### TC031 - Multi-EOR Employee Test ✅ NEW (CRITICAL)
- **Purpose:** Verify employees working for multiple EORs have separate $7,000 caps
- **Validation:** Each EOR has independent cap enforcement
- **Business Rule:** Cost cap per EOR + Employee (not just Employee)
- **Tags:** `multi_eor`, `cost_capping`, `critical`

#### TC032 - Preview Debug Columns ✅ NEW
- **Purpose:** Verify preview mode returns additional debugging columns
- **Debug Columns:**
  - `Eor_Id`
  - `Eor_Employee_Id`
  - `Client_Id`
  - `Row_Sequence`
  - `Running_Total_Capped`
  - `Cumulative_Amount_Billed_On`
- **Tags:** `preview_mode`, `debugging`, `columns`

#### TC033 - EOR Parameter Filtering ✅ NEW
- **Purpose:** Verify `@P_Eor_Id` parameter correctly filters records
- **Method:**
  1. Execute for EOR 1 (CAPS)
  2. Execute for EOR 2 (PAI)
  3. Assert different results for different EORs
- **Tags:** `parameter_validation`, `eor_filter`

---

## Test Coverage Summary

### Total Test Cases: 33

#### By Category:
- **Smoke Tests:** 3 (TC001-TC003)
- **Configuration Tests:** 4 (TC004-TC007)
- **Scenario Tests:** 3 (TC008-TC010)
- **Validation Tests:** 3 (TC011-TC012, TC028)
- **EOR Rules Tests:** 2 (TC013-TC014)
- **Billing Pool Tests:** 1 (TC015)
- **Multi-Client Tests:** 1 (TC016)
- **Example Tests:** 3 (TC017-TC019)
- **Capping Tests:** 2 (TC020-TC021)
- **Tax Rate Tests:** 1 (TC022)
- **Stored Procedure Tests:** 6 (TC023-TC027, TC033) ⭐ NEW
- **Error Handling Tests:** 1 (TC030) ⭐ NEW
- **Multi-EOR Tests:** 1 (TC031) ⭐ NEW
- **Debug Tests:** 1 (TC032) ⭐ NEW

#### By Priority:
- **Critical:** 5 tests
- **High:** 12 tests
- **Medium:** 16 tests

---

## Key Testing Features

### ✅ Preview Mode Testing
- TC023: Performance in preview mode
- TC024: Preview safety (no inserts)
- TC032: Preview debug columns

### ✅ Execute Mode Testing
- TC025: Execute mode inserts records
- TC026: Idempotent execution (no duplicates)
- TC030: Transaction rollback on error

### ✅ Business Rule Testing
- TC031: Multi-EOR separate caps ⭐ CRITICAL
- TC027: Chronological processing order
- TC033: EOR parameter filtering

### ✅ Data Integrity Testing
- TC011: No employee exceeds cap
- TC012: Cost-billing alignment
- TC028: No orphaned records
- TC026: No duplicate inserts

---

## Test Execution Recommendations

### Phase 1: Smoke Tests (Quick Validation)
```bash
robot --include smoke tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** < 1 minute  
**Tests:** TC001-TC003 (3 tests)

### Phase 2: Preview Mode Tests (Safety First)
```bash
robot --include preview_mode tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** 2-3 minutes  
**Tests:** TC023, TC024, TC032 (3 tests)

### Phase 3: Parameter Validation
```bash
robot --include parameter_validation tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** 2-3 minutes  
**Tests:** TC033 (1 test)

### Phase 4: Critical Business Rules
```bash
robot --include critical tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** 5-10 minutes  
**Tests:** TC011, TC031 (2 tests)

### Phase 5: Execute Mode Tests (Actual Data Changes)
```bash
robot --include execute_mode tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** 5-10 minutes  
**Tests:** TC025, TC026, TC030 (3 tests)

### Phase 6: Full Regression Suite
```bash
robot tests/futa_bcr_cost_records_tests.robot
```
**Estimated Time:** 15-20 minutes  
**Tests:** All 33 tests

---

## New Test Tags

| Tag | Purpose | Test Cases |
|-----|---------|------------|
| `preview_mode` | Preview mode functionality | TC023, TC024, TC032 |
| `execute_mode` | Execute mode functionality | TC025, TC026 |
| `multi_eor` | Multi-EOR scenarios | TC031 |
| `transaction` | Transaction control | TC030 |
| `error_handling` | Error handling and rollback | TC030 |
| `idempotent` | Idempotent operations | TC026 |
| `parameter_validation` | Parameter filtering | TC033 |
| `eor_filter` | EOR filtering | TC033 |
| `chronological` | Processing order | TC027 |

---

## Critical Tests for Production

Before deploying to production, these tests MUST pass:

1. ✅ **TC003** - Stored procedure exists
2. ✅ **TC011** - No employee exceeds $7,000 cap
3. ✅ **TC024** - Preview mode doesn't insert
4. ✅ **TC025** - Execute mode inserts correctly
5. ✅ **TC026** - Idempotent (no duplicates)
6. ✅ **TC027** - Chronological processing
7. ✅ **TC030** - Transaction rollback works
8. ✅ **TC031** - Multi-EOR separate caps

---

## Running Tests Locally

### Prerequisites
```bash
pip install -r requirements.txt
```

### Database Connection
Update variables in test file if needed:
```robotframework
${DB_NAME}          Caps_Pay_Payroll_Dev_Redesign
${DB_HOST}          cpas-db-dev1.dev.aws.castandcrew.com
${DB_DRIVER}        ODBC Driver 17 for SQL Server
```

### Execute Tests
```bash
# All tests
robot tests/futa_bcr_cost_records_tests.robot

# Specific tag
robot --include preview_mode tests/futa_bcr_cost_records_tests.robot

# Generate detailed report
robot --outputdir test_results tests/futa_bcr_cost_records_tests.robot
```

---

## Test Data Requirements

### Minimum Test Data Needed:
1. At least 2 EORs (CAPS and PAI)
2. Employees with various wage levels:
   - Below cap ($0-$6,999)
   - At cap ($7,000)
   - Above cap (multiple timecards totaling > $7,000)
3. Billing records for CA, CT, NY states
4. Records from both 2025 and 2026
5. Some billing records without cost records (for insert testing)
6. Employee working for multiple EORs (for TC031)
7. Employee working for multiple clients (for Example 4 testing)

### Sample Data Setup Script:
See `D:\newcaps\tests\sample_test_data_setup.sql` for test data creation

---

## Known Limitations

1. **Rate Change Testing:** TC022 assumes billing records have correct historical rates
2. **Billing Pool Testing:** TC015 requires billing pool configuration in database
3. **Multi-EOR Testing:** TC031 requires employees assigned to multiple EORs
4. **Performance Testing:** TC023 threshold set to 60 seconds - adjust if needed

---

## Continuous Integration

### Jenkins Pipeline Stages (Recommended)
1. **Smoke Tests** - Fast validation (< 1 min)
2. **Preview Tests** - Safety validation (2-3 min)
3. **Business Rule Tests** - Critical logic (5-10 min)
4. **Full Regression** - Complete suite (15-20 min)

### Alerts
- Failed critical tests → Block deployment
- Failed non-critical tests → Warning only
- Performance degradation → Notify team

---

## Updates vs Original Version

| Aspect | Before | After |
|--------|--------|-------|
| **Total Tests** | 25 | 33 (+8 new) |
| **SP Name** | `usp_get_cost_records_based_on_billing` | `usp_insert_cost_records_based_on_billing` |
| **Preview Testing** | ❌ None | ✅ 3 tests |
| **Execute Testing** | ❌ None | ✅ 3 tests |
| **Multi-EOR Testing** | ❌ None | ✅ 1 test (critical) |
| **Idempotent Testing** | ❌ None | ✅ 1 test |
| **Transaction Testing** | ❌ None | ✅ 1 test |
| **Chronological Testing** | ❌ None | ✅ 1 test |

---

**Summary:** ✅ Test suite fully updated to reflect all stored procedure improvements and new features!

**Updated By:** AI Test Suite Generator  
**Review Status:** Ready for QA validation

