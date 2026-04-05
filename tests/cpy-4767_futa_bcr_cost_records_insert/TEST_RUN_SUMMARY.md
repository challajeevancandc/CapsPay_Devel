# CPY-4767 FUTA BCR Test Run Summary
**Date:** April 5, 2026  
**Time:** 02:41 - 02:46 (5 minutes duration)  
**Environment:** DEV (Caps_Pay_Payroll_Dev_Redesign)

## Test Execution Results

### Overall Summary
- **Total Tests:** 33
- **Passed:** 12 tests (36%)
- **Failed:** 21 tests (64%)

### ✅ Passing Tests (12)

#### Smoke Tests (3/3) ✓
1. **TC001** - Database Connection ✅
2. **TC002** - Required Tables Exist ✅
3. **TC003** - Stored Procedure Exists ✅

#### Configuration Tests (4/4) ✓
4. **TC004** - CA 2025 Tax Rates ✅
5. **TC005** - NY 2025 Tax Rates ✅
6. **TC006** - CT 2025 Tax Rates ✅
7. **TC007** - CA 2026 Tax Rates ✅

#### EOR Rules Tests (2/2) ✓
13. **TC013** - CAPS Work State Calculation ✅
14. **TC014** - PAI Resident State Calculation ✅

#### Example Scenarios (1/3) ✓
17. **TC017** - Jane Doe Example ✅

#### Transaction Tests (1/1) ✓
30. **TC030** - Transaction Rollback on Error ✅

#### Stored Procedure Tests (1/8) ✓
23. **TC023** - Performance Test (Preview Mode) ✅

### ❌ Failing Tests (21)

#### Schema Mismatch Issues (Most Common Failure)
**Root Cause:** Test queries reference columns that don't exist in the actual database schema:
- `State_Code` should be `State`
- `Eor_Id` should be referenced through JOIN with `Ps_Pay_Sheet` table
- `Invoice_Date` doesn't exist in `Ps_Eor_Tax` table
- `Employee_Id` needs proper JOIN path
- `Cost_Calculated_On` should be `Amount_Calculated_On`
- `Taxable_Gross` should be `Taxable_Amount`

**Affected Tests:**
- **TC008** - Scenario 1 (YTD < Cap)
- **TC009** - Scenario 2 (YTD = Cap)
- **TC010** - Scenario 3 (Capping on Current Timecard)
- **TC011** - Validation: No Employee Exceeds Cap
- **TC016** - Multi-Client Cost Cap
- **TC020** - Cost Record After Cap Has Zero Values
- **TC021** - Taxable Gross Continues After Cap
- **TC022** - Tax Rate Application By Date
- **TC024** - Preview Mode Does Not Insert
- **TC025** - Execute Mode Inserts Records
- **TC026** - Idempotent Execution
- **TC027** - Chronological Processing
- **TC028** - Data Integrity - Orphaned Records
- **TC029** - Billing vs Cost Tax Amount Comparison
- **TC031** - Multi-EOR Employee Separate Caps
- **TC032** - Preview Returns Debug Columns
- **TC033** - EOR Parameter Filtering

#### Missing Database Objects
- **TC015** - Billing Pool (Table: `CapsPay.Billing_Pool` doesn't exist)
- **TC018** - Bill Bailey Example (Table: `CapsPay.Employee` doesn't exist)
- **TC019** - John Smith Example (Table: `CapsPay.Employee` doesn't exist)

#### Data Issues
- **TC012** - Cost/Billing Alignment: **13,047 missing cost records** detected ⚠️

## Next Steps

### Immediate Actions Required

1. **Schema Alignment**
   - Update all test queries to use correct column names from actual schema
   - Fix all `State_Code` → `State` references
   - Fix all JOIN paths to properly access EOR and Employee data
   - Update date field references to match actual schema

2. **Fix Data Issues**
   - Investigate 13,047 missing cost records  
   - Run the stored procedure `usp_insert_cost_records_based_on_billing` to create missing records

3. **Schema Reference Document**
   - Create definitive schema reference based on actual database
   - Document correct column names and relationships
   - Update test suite to match reality

### Test Categories Status

| Category | Passed | Failed | Total | Status |
|----------|--------|--------|-------|--------|
| Smoke Tests | 3 | 0 | 3 | ✅ All Pass |
| Configuration | 4 | 0 | 4 | ✅ All Pass |
| Functional/Scenarios | 1 | 2 | 3 | ⚠️ Needs Fix |
| EOR Rules | 2 | 0 | 2 | ✅ All Pass |
| Validation | 0 | 5 | 5 | ❌ All Fail (Schema) |
| Multi-Client | 0 | 2 | 2 | ⚠️ Needs Fix |
| Examples | 1 | 2 | 3 | ⚠️ Needs Fix |
| Stored Procedure | 1 | 7 | 8 | ❌ Most Fail (Schema) |
| Transaction | 1 | 0 | 1 | ✅ All Pass |
| Data Integrity | 0 | 1 | 1 | ❌ Data Issue |

## Test Environment Details

**Database:**
- Server: cpas-db-dev1.dev.aws.castandcrew.com
- Database: Caps_Pay_Payroll_Dev_Redesign
- Driver: ODBC Driver 17 for SQL Server
- Authentication: Trusted_Connection (Windows Auth)

**Test Framework:**
- Robot Framework: 6.1.1
- DatabaseLibrary: 2.4.1
- Python: 3.9.11
- pyodbc: 5.0.1

## Critical Finding

⚠️ **13,047 billing records are missing corresponding cost records**

This is the core issue that the stored procedure `usp_insert_cost_records_based_on_billing` is designed to fix. Before running comprehensive validation tests, the stored procedure needs to be executed to create these missing records.

## Test Reports

- **HTML Report:** `test_results/report.html`
- **XML Output:** `test_results/output.xml`
- **Log File:** `test_results/log.html`

---

**Status:** Schema alignment work required before full test suite can pass  
**Priority:** Update test queries to match actual database schema  
**Blocker:** 13,047 missing cost records need to be created via stored procedure

