# CPY-4767 Specification Update Summary

**Date:** April 5, 2026  
**Updated By:** AI Assistant  
**Purpose:** Add complete table documentation from stored procedure

## Updates Made to CPY-4767_futa-bcr_cost_records_insert_spec.md

### 1. Expanded Database Tables Section

#### Added Supporting Tables Used by Stored Procedure:

**Previously:** Only listed 3 core tables
- Tc_Timecard_Billing_Tax
- Ps_Eor_Tax
- Aa_Eor

**Now Includes:** All 8 tables used by `usp_insert_cost_records_based_on_billing`

1. **Core Tables (3):**
   - CapsPay.Tc_Timecard_Billing_Tax - Billing tax records
   - CapsPay.Ps_Eor_Tax - Cost (liability) tax records
   - CapsPay.Aa_Eor - EOR configuration

2. **Supporting Tables (5):**
   - CapsPay.Ps_Pay_Sheet - Links timecards to invoice groups, contains pay period info
   - CapsPay.Pr_Invoice_Group - **Contains Eor_Id and Client_Id** (critical!)
   - CapsPay.Tc_Timecard_Header - Timecard header information
   - CapsPay.Pr_Tax_Type - Tax type definitions
   - CapsPay.Pr_Tax_States - State tax code mappings for geocode generation

### 2. Added Table Relationships Diagram

Visual representation of JOIN path:
```
Ps_Pay_Sheet
    └─ Invoice_Group_Id → Pr_Invoice_Group (contains Eor_Id, Client_Id)
    └─ Pay_Sheet_Id → Tc_Timecard_Header
                          └─ Timecard_Header_Id → Tc_Timecard_Billing_Tax (billing)
                          └─ Timecard_Header_Id → Ps_Eor_Tax (cost)
```

### 3. Added Important Schema Notes

Critical information for developers:

1. **Eor_Id Location:** Only in `Pr_Invoice_Group` (NOT in Ps_Pay_Sheet or Ps_Eor_Tax)
2. **JOIN Path:** Must always JOIN through `Ps_Pay_Sheet` → `Pr_Invoice_Group` to access Eor_Id
3. **Employee Identification:** Use `Ps_Pay_Sheet.Eor_Employee_Id`
4. **State Column Names:**
   - Billing uses: `Work_State`
   - Cost uses: `State`

### 4. Added Stored Procedure Data Flow Section

New detailed documentation of how `usp_insert_cost_records_based_on_billing` works:

**Step 1: Data Collection**
- Shows complete JOIN hierarchy
- Lists all filter criteria
- Explains exclusion of existing cost records

**Step 2: Chronological Ordering**
- Documents exact ROW_NUMBER() ordering
- Explains importance of Created_On timestamp

**Step 3: Running Total Calculation**
- Explains recursive CTE logic
- Shows cap enforcement rules
- Documents running total tracking

**Step 4: Output/Insert**
- Distinguishes Preview vs Execute modes
- Shows which columns are inserted

**Step 5: Transaction Control**
- Documents transaction behavior
- Explains error handling and rollback

## Key Benefits of These Updates

### For Developers:
1. ✅ Complete understanding of all tables involved
2. ✅ Clear JOIN paths (critical for Eor_Id access)
3. ✅ Column name differences between billing and cost tables
4. ✅ Step-by-step stored procedure logic

### For Testers:
1. ✅ Understanding of data flow for test validation
2. ✅ Knowledge of which fields to verify in each table
3. ✅ Clear cap enforcement logic to test

### For Database Administrators:
1. ✅ Complete table dependency map
2. ✅ Index requirements (chronological ordering)
3. ✅ Transaction scope understanding

## Schema Corrections Documented

The specification now clearly documents that:

| Common Misconception | Actual Reality |
|---------------------|----------------|
| ❌ Eor_Id is in Ps_Pay_Sheet | ✅ Eor_Id is ONLY in Pr_Invoice_Group |
| ❌ Eor_Id is in Ps_Eor_Tax | ✅ Must JOIN through Pr_Invoice_Group |
| ❌ State column is consistent | ✅ Work_State (billing) vs State (cost) |
| ❌ EOR_ID 2 is PAI | ✅ EOR_ID 3 is PAI (2 doesn't exist) |

## Files Modified

1. **CPY-4767_futa-bcr_cost_records_insert_spec.md**
   - Expanded "Database Tables" section
   - Added "Table Relationships" diagram
   - Added "Important Schema Notes"
   - Added "Stored Procedure Data Flow" section

## Related Documentation

These updates support and align with:
- Test suite: `tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot`
- Stored procedure: `CapsPayDB/Stored Procedures/CapsPay.usp_insert_cost_records_based_on_billing.sql`
- Test schema fixes applied today (April 5, 2026)

## Validation

The specification now accurately reflects:
- ✅ All tables referenced in stored procedure code (lines 73-87)
- ✅ Correct JOIN hierarchy
- ✅ Proper Eor_Id access pattern
- ✅ Column name mappings
- ✅ Complete data flow

---

**Status:** Complete  
**Next Steps:** Update test queries to use correct schema (already in progress)

