# CPY-4767: FUTA BCR Cost Records Insert - Test Suite

## Overview
This folder contains all testing materials for the FUTA BCR Cost Records feature (CPY-4767), which ensures proper cost record generation for Supplemental BCR taxes in CA, CT, and NY states.

---

## Important: Chronological Processing

**CRITICAL CONCEPT:**  
Records are processed based on **`Tc_Timecard_Billing_Tax.Created_On`** timestamp, **NOT** invoice date or pay period date.

**Processing Order:**
1. `eor_id` - Group by EOR (Payroll Company)
2. `eor_employee_id` - Group by Employee within EOR
3. `timecard_header_id` - Group by timecard
4. `bill_record_created_on` (`Tc_Timecard_Billing_Tax.Created_On`) - Billing record creation timestamp

**Why This Matters:**
- Ensures YTD calculations match the actual order billing records were created
- Prevents cap miscalculations due to out-of-order processing
- Aligns with how the system originally processed billing records

---

## Folder Contents

### 📋 Test Files

#### `futa_bcr_cost_records_tests.robot`
**Type:** Robot Framework Test Suite  
**Purpose:** Automated test suite with 33 test cases  
**Coverage:**
- Smoke tests (database, schema, stored procedure)
- Configuration tests (tax rates for 2025/2026)
- Functional tests (3 scenarios, EOR rules, multi-client)
- Validation tests (data integrity, cap enforcement)
- Stored procedure tests (preview/execute modes, transaction control)
- Example scenario tests (Jane Doe, Bill Bailey, John Smith)

**Run Tests:**
```powershell
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert
robot futa_bcr_cost_records_tests.robot
```

---

#### `sample_test_data_setup.sql`
**Type:** SQL Script  
**Purpose:** Creates test data for the test suite  
**Contents:**
- Test employees (CA residents, non-CA residents, multi-EOR)
- Test billing records for CA, CT, NY
- Test cost records with various scenarios
- Test tax rate configurations

**Execute:**
```powershell
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -i sample_test_data_setup.sql
```

---

### 📚 Documentation Files

#### `TEST_EXECUTION_GUIDE.md`
**Purpose:** Quick start and execution guide  
**Contents:**
- Quick start steps
- Recommended execution order (4 phases)
- Test categories by safety level
- Critical tests for production
- Troubleshooting guide
- Complete test reference table

**Best For:** Daily testing, QA validation, CI/CD setup

---

#### `CPY-4767_Test_Updates_Summary.md`
**Purpose:** Detailed change log and update summary  
**Contents:**
- Test case updates breakdown
- New test cases added (8 new)
- Test coverage analysis
- Comparison before/after updates

**Best For:** Understanding what changed in v2.0

---

## Quick Start

### 1. Install Dependencies
```powershell
cd D:\newcaps\tests
pip install -r requirements.txt
```

### 2. Setup Test Data
```powershell
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -i sample_test_data_setup.sql
```

### 3. Run Smoke Tests
```powershell
robot --include smoke futa_bcr_cost_records_tests.robot
```

---

## Test Categories

### By Safety Level

#### 🟢 Safe (Read-Only)
- Smoke tests
- Configuration tests
- Validation tests
- Preview mode tests

#### 🟡 Preview Only
- Preview mode execution (no inserts)
- Performance tests

#### 🔴 Modifies Data
- Execute mode tests
- Transaction tests

---

## Key Features Tested

### ✅ Stored Procedure Features
- **Preview Mode** (default, safe)
- **Execute Mode** (inserts data)
- **Multi-EOR Support** (separate caps per EOR)
- **Chronological Processing** (by `Tc_Timecard_Billing_Tax.Created_On`)
- **Transaction Control** (BEGIN/COMMIT/ROLLBACK)
- **Error Handling** (automatic rollback)
- **Idempotent Design** (no duplicates on re-run)
- **EOR Parameter Filtering**

**Important Note:**  
All chronological processing uses `Tc_Timecard_Billing_Tax.Created_On` timestamp, not invoice dates. This ensures records are processed in the exact order they were created in the system.

### ✅ Business Rules Tested
- $7,000 wage cap per EOR + Employee + Tax
- Three scenarios (under cap, at cap, capping)
- EOR rules (CAPS work state, PAI resident state)
- Billing vs Cost calculations
- Multi-client scenarios
- Billing pool behavior

---

## Related Documentation

### Specifications
📄 **Main Spec:** [CPY-4767_futa-bcr_cost_records_insert_spec.md](../../specs/futa-bcr/datafix/CPY-4767_futa-bcr_cost_records_insert_spec.md)  
📄 **Validation Report:** [sp_validation_report.md](../../specs/futa-bcr/datafix/sp_validation_report.md)  
📄 **Project Structure:** [CPY-4767_PROJECT_STRUCTURE.md](../../specs/futa-bcr/datafix/CPY-4767_PROJECT_STRUCTURE.md)

### Implementation
💾 **Stored Procedure:** [CapsPay.usp_insert_cost_records_based_on_billing.sql](../../CapsPayDB/Stored Procedures/CapsPay.usp_insert_cost_records_based_on_billing.sql)

### General Test Documentation
📖 **Tests README:** [../README.md](../README.md)

---

## Environment Configuration

### DEV Environment
- **Server:** cpas-db-dev1.dev.aws.castandcrew.com
- **Database:** Caps_Pay_Payroll_Dev_Redesign
- **Purpose:** Development and initial testing

### TEST Environment
- **Server:** cpas-db-qa1.dev.aws.castandcrew.com
- **Database:** Caps_Pay_Payroll_Test
- **Purpose:** QA testing and validation

### Switching Environments

#### Robot Framework Tests
Edit the `${ENVIRONMENT}` variable in `futa_bcr_cost_records_tests.robot`:
```robotframework
# Set to 'DEV' or 'TEST'
${ENVIRONMENT}      DEV
```

#### Manual SQL Tests
Edit the `USE` statement in `CPY-4767_Manual_Test_Script.sql`:
```sql
-- DEV Environment
USE Caps_Pay_Payroll_Dev_Redesign;

-- TEST Environment
-- USE Caps_Pay_Payroll_Test;
```

---

### Recommended Order

#### Phase 1: Pre-Deployment (Safe)
```powershell
robot --include smoke futa_bcr_cost_records_tests.robot
robot --include preview_mode futa_bcr_cost_records_tests.robot
robot --include chronological futa_bcr_cost_records_tests.robot
```

#### Phase 2: Critical Business Logic
```powershell
robot --include critical futa_bcr_cost_records_tests.robot
robot --test TC031_Multi_EOR_Employee_Separate_Caps futa_bcr_cost_records_tests.robot
```

#### Phase 3: Execute Mode (Modifies Data)
```powershell
robot --include execute_mode futa_bcr_cost_records_tests.robot
```

#### Phase 4: Full Regression
```powershell
robot --outputdir test_results futa_bcr_cost_records_tests.robot
Start-Process .\test_results\report.html
```

---

## Critical Tests for Production Sign-Off

These 8 tests **MUST PASS** before production deployment:

1. ✅ **TC003** - Stored procedure exists
2. ✅ **TC011** - No employee exceeds $7,000 cap
3. ✅ **TC024** - Preview mode doesn't insert
4. ✅ **TC025** - Execute mode inserts correctly
5. ✅ **TC026** - Idempotent execution (no duplicates)
6. ✅ **TC027** - Chronological processing verified
7. ✅ **TC030** - Transaction rollback works
8. ✅ **TC031** - Multi-EOR separate caps ⭐ MOST CRITICAL

---

## File Structure

```
cpy-4767_futa_bcr_cost_records_insert/
├── README.md (this file)
├── futa_bcr_cost_records_tests.robot (33 test cases)
├── sample_test_data_setup.sql (test data creation)
├── TEST_EXECUTION_GUIDE.md (execution guide)
└── CPY-4767_Test_Updates_Summary.md (change log)
```

---

## Version History

| Version | Date | Test Count | Key Changes |
|---------|------|------------|-------------|
| v2.0 | 2026-04-05 | 33 | Updated for `usp_insert_cost_records_based_on_billing`, added 8 new tests, clarified Created_On usage |
| v1.0 | 2026-04-04 | 25 | Initial test suite |

---

## Support

### For Test Execution Issues
See: [TEST_EXECUTION_GUIDE.md](./TEST_EXECUTION_GUIDE.md)

### For Test Updates
See: [CPY-4767_Test_Updates_Summary.md](./CPY-4767_Test_Updates_Summary.md)

### For Specifications
See: [CPY-4767_futa-bcr_cost_records_insert_spec.md](../../specs/futa-bcr/datafix/CPY-4767_futa-bcr_cost_records_insert_spec.md)

---

**Last Updated:** April 5, 2026  
**Status:** Active  
**Ticket:** CPY-4767

