# CPY-4767 State Filter Implementation Summary

**Date:** April 15, 2026  
**Requirement:** Ensure data migration only processes CA, CT, and NY states

---

## Business Requirement

Per CPY-4767 specification:
> "For 2025 and 2026, the CAPS payroll system had 2 issues related to the Supplemental Tax for **these 3 states: CA, CT and NY**."

**Critical:** Data migration must ONLY process records for California (CA), Connecticut (CT), and New York (NY) states.

---

## Implementation Changes

### 1. SQL Script Update ✅

**File:** `D:\newcaps\Scripts\cpy-4767_futa_bcr_liability_records_insert.sql`

**Change:** Added state filter to WHERE clause (Line 48)

```sql
WHERE ps.Is_Deleted = 0
  AND tax.Tax_Type_Id = @P_Tax_Type_Id
  AND ig.Is_Sent_TO_Accounting = 1
  AND ps.Pay_Year = @P_Pay_Year
  AND ISNULL(tax.Amount,0.00) != 0
  AND tax.Work_State IN ('CA', 'CT', 'NY')  -- NEW: Only migrate CA, CT, NY states
```

**Effect:**
- ✅ Only billing records with `Work_State` = 'CA', 'CT', or 'NY' will be processed
- ✅ All other states are automatically excluded from migration
- ✅ Prevents accidental data migration for non-applicable states

---

### 2. Test Case Addition ✅

**File:** `D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot`

**New Test:** `TC007A_Verify_Only_CA_CT_NY_States_In_Migrated_Data`

**Location:** Inserted after TC007 (line ~1117)

**Purpose:** Validates that migrated cost data contains ONLY the three required states

**Test Logic:**
1. Query all distinct states in FUTA BCR cost data for the test year
2. Verify no invalid states exist (states other than CA, CT, NY)
3. Report which expected states are present
4. **FAIL** if any invalid state is found
5. **PASS** if only CA, CT, and NY are present

**Query Used:**
```sql
SELECT DISTINCT cost.State
FROM CapsPay.Ps_Eor_Tax cost WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK) 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK) 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
INNER JOIN CapsPay.Pr_Invoice_Group ig WITH (NOLOCK) 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
WHERE cost.Tax_Type_Id = ${FUTA_BCR_TAX_TYPE_ID}
    AND YEAR(ig.Pay_Date) = ${PAY_YEAR}
    AND ig.Eor_Id = ${EOR_ID}
    AND cost.Is_Deleted = 0
ORDER BY cost.State
```

**Tags:**
- `critical` - Critical validation test
- `data_validation` - Data integrity check
- `state_filter` - State filtering validation
- `smoke` - Should be run in smoke tests

---

## Test Execution

### Running the State Filter Test

**Individual test:**
```bash
robot --test TC007A_Verify_Only_CA_CT_NY_States_In_Migrated_Data \
      --variable PAY_YEAR:2026 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

**With smoke tests:**
```bash
robot --include smoke \
      --variable PAY_YEAR:2026 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

### Expected Output

**Success Case:**
```
========================================
TC007A: Verify State Filter (CA, CT, NY Only)
========================================
Found 3 distinct state(s) in FUTA BCR data
  - CA
  - CT
  - NY

✅ TC007A PASSED: All states are valid (CA, CT, NY only)
  ✓ CA: Present
  ✓ CT: Present
  ✓ NY: Present
========================================
```

**Failure Case (if invalid state found):**
```
========================================
TC007A: Verify State Filter (CA, CT, NY Only)
========================================
Found 4 distinct state(s) in FUTA BCR data
  - CA
  - CT
  - FL  <- INVALID
  - NY

⚠️  ERROR: Found 1 INVALID state(s): FL
    Expected: CA, CT, NY only
========================================

TC007A FAILED: Migration contains 1 invalid state(s): FL. 
Only CA, CT, and NY should be present.
```

---

## Validation Strategy

### Pre-Migration Validation
1. Review billing records to ensure only CA, CT, NY have FUTA BCR tax (Tax_Type_Id = 13341)
2. Verify no other states have billing records for this tax type

### Post-Migration Validation
1. Run TC007A test case after migration
2. Verify state count and state codes
3. Confirm each expected state exists (if applicable for the year)

### Continuous Monitoring
- Include TC007A in regression test suite
- Run with every data migration or update
- Alert on any state filter violations

---

## Database Schema Impact

### Tables Affected
- **Source:** `CapsPay.Tc_Timecard_Billing_Tax` (filtered by `Work_State`)
- **Target:** `CapsPay.Ps_Eor_Tax` (validates `State` column)

### Field Mapping
- `Tc_Timecard_Billing_Tax.Work_State` → `Ps_Eor_Tax.State`
- Both fields use 2-character state codes (e.g., 'CA', 'CT', 'NY')

---

## Rollback Plan

If incorrect states are migrated:

1. **Identify affected records:**
```sql
SELECT cost.Eor_Tax_Id, cost.State, cost.Timecard_Header_Id
FROM CapsPay.Ps_Eor_Tax cost
WHERE cost.Tax_Type_Id = 13341  -- FUTA BCR
  AND cost.State NOT IN ('CA', 'CT', 'NY')
  AND YEAR(cost.Created_On) IN (2025, 2026)
```

2. **Soft delete invalid records:**
```sql
UPDATE CapsPay.Ps_Eor_Tax
SET Is_Deleted = 1,
    Updated_On = GETDATE(),
    Updated_By = 10347
WHERE Tax_Type_Id = 13341
  AND State NOT IN ('CA', 'CT', 'NY')
  AND YEAR(Created_On) IN (2025, 2026)
```

3. **Re-run migration** with corrected filter

---

## Compliance & Documentation

### Specification Compliance
✅ Meets CPY-4767 requirement: "Supplemental Tax for these 3 states: CA, CT and NY"  
✅ Prevents data integrity issues with non-applicable states  
✅ Automated validation ensures ongoing compliance

### Test Coverage
- **Unit Level:** SQL filter in migration script
- **Integration Level:** TC007A validates end-to-end state filtering
- **Regression Level:** Included in smoke test suite

---

## Related Files

### Modified Files
1. `D:\newcaps\Scripts\cpy-4767_futa_bcr_liability_records_insert.sql` - Added state filter
2. `D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot` - Added TC007A

### Documentation Files
1. `D:\newcaps\specs\futa-bcr\datafix\CPY-4767_futa-bcr_cost_records_insert_spec.md` - Specification
2. `D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\STATE_FILTER_IMPLEMENTATION.md` - This file

---

## Contact & Support

**Developer:** GitHub Copilot  
**Date Implemented:** April 15, 2026  
**Jira Ticket:** CPY-4767  
**Priority:** Critical - Data Integrity

