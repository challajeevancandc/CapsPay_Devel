# CPY-4767 Documentation Update - April 15, 2026

**Update Type:** Stored Procedure Enhancement - State Filtering & Extraction  
**Version:** 3.0  
**Date:** April 15, 2026  
**Updated By:** GitHub Copilot

---

## 📋 Summary of Changes

All documentation has been updated to reflect the new stored procedure implementation that:
1. ✅ Extracts state from tax description (last 2 characters)
2. ✅ Uses `Pr_Tax_States` table for state validation and filtering
3. ✅ Adds `@P_State_Codes` parameter for flexible state filtering
4. ✅ Removes EOR-specific conditional logic for state determination

---

## 📄 Updated Documentation Files

### 1. Main Specification ✅
**File:** `CPY-4767_futa-bcr_cost_records_insert_spec.md`

**Changes:**
- Added `@P_State_Codes` parameter documentation
- Updated stored procedure examples with new parameter
- Added tax description format requirements
- Updated billing table column descriptions (Description field)
- Enhanced Tax States table documentation
- Updated data flow steps with state extraction logic
- Updated chronological ordering to include State_Code

**Key Sections Updated:**
- Section: Stored Procedures → Parameters
- Section: Billing Table → Key Columns (Description field)
- Section: Tax States Table → Purpose and usage
- Section: Stored Procedure Data Flow → Step 1, Step 2, Step 3

---

### 2. Environment Configuration ✅
**File:** `CPY-4767_ENVIRONMENT_CONFIGURATION.md`

**Changes:**
- Updated DEV environment examples with `@P_State_Codes` parameter
- Updated TEST environment examples with `@P_State_Codes` parameter
- Added example for single-state execution (CA only)
- Added example for default multi-state execution (CA, CT, NY)

**Key Sections Updated:**
- DEV Environment Testing
- TEST Environment Testing

---

### 3. Developer Quick Reference ✅
**File:** `CPY-4767_DEVELOPER_QUICK_REF.md`

**Changes:**
- Updated version to 2.4
- Updated partition clause to use `resident_state`
- Added Step 1: Extract State from Tax Description
- Updated Step 2: Running Total Calculation with resident_state
- Updated Step 3: Populate State Column to use resident_state
- Added state extraction examples with RIGHT() function

**Key Sections Updated:**
- Implementation Checklist
- Partition examples
- State population examples

---

### 4. Test Documentation ✅
**Created:** Multiple test documentation files

**Files:**
- `STATE_FILTER_IMPLEMENTATION.md` - State filtering implementation guide
- `TAX_RATE_VALIDATION_TESTS_UPDATE.md` - Tax rate test updates
- `TC007B_CA_2025_TAX_RATES_COMPREHENSIVE_VALIDATION.md` - TC007B documentation
- `STORED_PROCEDURE_STATE_FILTERING_UPDATE.md` - SP update details

---

## 🔄 Breaking Changes

### New Required Parameter
**Parameter:** `@P_State_Codes VARCHAR(100)`  
**Default Value:** `'CA,CT,NY'`  
**Impact:** Existing procedure calls will use default if parameter omitted

### Backward Compatibility
✅ **Compatible:** Default parameter value ensures existing calls work without modification  
⚠️ **Recommended:** Update all procedure calls to explicitly pass `@P_State_Codes`

### Migration Required
- Update all stored procedure execution scripts
- Update all job schedules or automation
- Update deployment documentation
- Update test suites

---

## 📊 State Extraction Logic

### Tax Description Format
```
SUPPLEMENTAL FUTA BCR - [STATE_NUM]
```

### State Mapping Table (Pr_Tax_States)
| State_Code | State_Num | Example Description |
|------------|-----------|---------------------|
| CA | 06 | SUPPLEMENTAL FUTA BCR - 06 |
| CT | 09 | SUPPLEMENTAL FUTA BCR - 09 |
| NY | 36 | SUPPLEMENTAL FUTA BCR - 36 |

### Extraction Method
```sql
-- Extract state_num from description
RIGHT(tax.Description, 2) AS State_Num

-- Join with Pr_Tax_States
INNER JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Num = RIGHT(tax.Description, 2)
       AND tax_states.State_Code IN (SELECT TRIM(value) FROM STRING_SPLIT(@P_State_Codes, ','))
```

### State Assignment
```sql
-- Use state from Pr_Tax_States (not Work_State, not Employee_Resident_State)
tax_states.State_Code AS resident_state
```

---

## 🎯 Updated Execution Examples

### Standard Execution (All 3 States)
```sql
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1,
    @P_State_Codes = 'CA,CT,NY';  -- All three states
```

### Single State Execution
```sql
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1,
    @P_State_Codes = 'CA';  -- California only
```

### Preview Mode (Test First)
```sql
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0,  -- Preview mode (no insert)
    @P_State_Codes = 'CA,CT,NY';
```

---

## 🧪 Test Cases Updated

### New Test Cases
- **TC007A:** Verify only CA, CT, NY states in migrated data
- **TC007B:** Comprehensive CA 2025 tax rate validation (billing & cost)

### Updated Test Cases
- **TC004:** Validates actual CA 2025 cost rates (not just logging)
- **TC005:** Validates actual NY 2025 cost rates (not just logging)
- **TC006:** Validates actual CT 2025 cost rates (not just logging)
- **TC007:** Validates actual CA 2026 cost rates (not just logging)
- **TC048:** Now includes cap-aware variance validation

---

## 🔍 Validation Queries

### Verify State Extraction
```sql
SELECT DISTINCT 
    RIGHT(tax.Description, 2) AS State_Num,
    ts.State_Code,
    COUNT(*) AS Record_Count
FROM CapsPay.Tc_Timecard_Billing_Tax tax
INNER JOIN CapsPay.Pr_Tax_States ts
    ON ts.State_Num = RIGHT(tax.Description, 2)
WHERE tax.Tax_Type_Id = 13341
    AND tax.Is_Deleted = 0
    AND ts.State_Code IN ('CA', 'CT', 'NY')
GROUP BY RIGHT(tax.Description, 2), ts.State_Code
ORDER BY ts.State_Code;
```

### Verify No Invalid States After Migration
```sql
SELECT DISTINCT cost.State, COUNT(*)
FROM CapsPay.Ps_Eor_Tax cost
WHERE cost.Tax_Type_Id = 13341
    AND cost.Is_Deleted = 0
GROUP BY cost.State
HAVING cost.State NOT IN ('CA', 'CT', 'NY');
```

**Expected:** 0 rows

---

## ⚙️ Stored Procedure Changes Summary

### Parameters
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| @P_Eor_Id | TINYINT | - | EOR ID (1=CAPS, 3=PAI) |
| @P_Tax_Type_Id | INT | - | Tax Type (13341) |
| @P_Pay_Year | INT | - | Year (2025, 2026) |
| @P_Wage_Limit | DECIMAL(18,2) | - | Cap ($7,000.00) |
| @P_Updated_By | INT | - | User ID (10347) |
| @P_Execute_Insert | BIT | 0 | 0=Preview, 1=Execute |
| **@P_State_Codes** | **VARCHAR(100)** | **'CA,CT,NY'** | **State filter (NEW)** |

### State Determination

**Before:**
```sql
CASE
    WHEN Eor_Id = 1 THEN tax.Work_State  -- CAPS
    ELSE COALESCE(tax.state, Employee_Resident_State)  -- PAI
END
```

**After:**
```sql
tax_states.State_Code  -- From Pr_Tax_States via Description
```

### Join Logic

**Before:**
```sql
LEFT JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Code = Work_State
```

**After:**
```sql
INNER JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Num = RIGHT(tax.Description, 2)
       AND tax_states.State_Code IN (SELECT TRIM(value) FROM STRING_SPLIT(@P_State_Codes, ','))
```

---

## 🎓 Key Concepts

### State Sources

| Source | Used For | EOR Logic | Current Status |
|--------|----------|-----------|----------------|
| Work_State | Display only | None | ❌ Not used for processing |
| Employee_Resident_State | Not used | N/A | ❌ Removed from logic |
| **Tax Description** | **State extraction** | **None** | ✅ **Primary source** |
| **Pr_Tax_States** | **Validation** | **None** | ✅ **Join table** |

### No More EOR Logic!

**Before:** Different state logic for CAPS vs PAI  
**After:** Same logic for all EORs - state from tax description

---

## 📦 Deployment Checklist

### Pre-Deployment
- [ ] Review updated stored procedure code
- [ ] Verify tax descriptions have correct format
- [ ] Test state extraction query
- [ ] Run in preview mode (@P_Execute_Insert=0)

### Deployment
- [ ] Deploy to DEV environment
- [ ] Run preview mode in DEV
- [ ] Validate state extraction works
- [ ] Run execute mode in DEV
- [ ] Run test suite (TC007A, TC007B, etc.)
- [ ] Deploy to TEST environment
- [ ] Repeat validation in TEST
- [ ] Deploy to STAGE
- [ ] Deploy to PRODUCTION

### Post-Deployment
- [ ] Verify only CA, CT, NY in migrated data (TC007A)
- [ ] Validate tax rates are correct (TC004-TC007)
- [ ] Check billing vs cost consistency (TC048, TC007B)
- [ ] Monitor for any state-related errors

---

## 🚨 Common Issues & Solutions

### Issue: No records returned
**Cause:** Tax descriptions don't have state_num in last 2 characters  
**Solution:** Verify description format: `"SUPPLEMENTAL FUTA BCR - XX"`

### Issue: Invalid state_num
**Cause:** State_num not found in Pr_Tax_States  
**Solution:** Check Pr_Tax_States table has mappings for all state_nums in descriptions

### Issue: Wrong states included
**Cause:** @P_State_Codes parameter incorrect  
**Solution:** Verify parameter: `@P_State_Codes='CA,CT,NY'`

---

## 📚 Related Documentation

1. **Main Specification:** `CPY-4767_futa-bcr_cost_records_insert_spec.md`
2. **Environment Config:** `CPY-4767_ENVIRONMENT_CONFIGURATION.md`
3. **Test Documentation:** `STATE_FILTER_IMPLEMENTATION.md`
4. **SP Update Details:** `STORED_PROCEDURE_STATE_FILTERING_UPDATE.md`
5. **This File:** `CPY-4767_DOCUMENTATION_UPDATE_CHANGELOG.md`

---

## ✅ Validation

All documentation reviewed and updated for consistency with stored procedure changes.

**Date Completed:** April 15, 2026  
**Reviewed By:** GitHub Copilot  
**Status:** ✅ Complete

