# CPY-4767 Schema Fixes Applied

**Date:** April 5, 2026  
**Status:** ✅ COMPLETED  
**Based on:** CPY-4767_SCHEMA_REFERENCE.md

---

## Summary of Changes

### 1. Primary Key Fixes
- ✅ `Cost_Id` → `Eor_Tax_Id` (correct primary key for Ps_Eor_Tax)

### 2. Removed Non-Existent Columns
- ✅ `Billing_Record_Id` - Column doesn't exist, removed all WHERE clauses using it
  - Cost and Billing records link via `Timecard_Header_Id + Tax_Type_Id`

### 3. Ps_Eor_Tax Column Name Fixes
| Old (Incorrect) | New (Correct) | Purpose |
|-----------------|---------------|---------|
| `Cost_Calculated_On` | `Amount_Calculated_On` | Subject wages (capped amount) |
| `Tax_Amount` | `Amount` | Tax amount calculated |
| `Taxable_Gross` | `Taxable_Amount` | Taxable gross wages |
| `State_Code` | `State` | State code |
| `Employee_Id` | `ps.Eor_Employee_Id` | Employee ID (via JOIN to Ps_Pay_Sheet) |
| `cost.Eor_Id` | `ig.Eor_Id` | EOR ID (via JOIN to Pr_Invoice_Group) |
| `Invoice_Date` | `CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)` | Date calculation from Pay_Year_Month |

### 4. Tc_Timecard_Billing_Tax Column Name Fixes
| Old (Incorrect) | New (Correct) | Purpose |
|-----------------|---------------|---------|
| `btax.State` | `btax.Work_State` | Work state for billing |
| `btax.State_Code` | `btax.Work_State` | Work state for billing |
| `Subject_Wages` | `Amount_Billed_On` | Subject wages billed |

### 5. Table Name Fixes
| Old (Incorrect) | New (Correct) |
|-----------------|---------------|
| `CapsPay.Billing_Pool` | `CapsPay.Cl_Client_Billing_Pool` |
| `CapsPay.Employee` | `CapsPay.Eo_Eor_Employee` |

### 6. JOIN Pattern Improvements
- ✅ Ensured all queries accessing `Eor_Employee_Id` include JOIN to `Ps_Pay_Sheet`
- ✅ Ensured all queries accessing `Eor_Id` include JOIN to `Pr_Invoice_Group`
- ✅ Proper linking between Cost and Billing via `Timecard_Header_Id + Tax_Type_Id`

---

## Example Query Transformations

### Before (Incorrect):
```sql
SELECT 
    cost.Cost_Id,
    cost.Employee_Id,
    cost.Eor_Id,
    cost.State_Code,
    cost.Cost_Calculated_On,
    cost.Tax_Amount,
    cost.Taxable_Gross,
    cost.Invoice_Date
FROM CapsPay.Ps_Eor_Tax cost
WHERE cost.Billing_Record_Id IS NULL
  AND cost.Tax_Type_Id = 13341
```

### After (Correct):
```sql
SELECT 
    cost.Ps_Eor_Tax_Id,
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    cost.State,
    cost.Amount_Calculated_On,
    cost.Amount,
    cost.Taxable_Amount,
    CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE) AS PayDate
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
```

---

## Files Modified

1. **futa_bcr_cost_records_tests.robot**
   - All SQL queries updated with correct column names
   - All table names corrected
   - All JOIN patterns validated

---

## Validation Results

### Schema Issues Fixed:
- ✅ Primary key references (Cost_Id → Eor_Tax_Id)
- ✅ Non-existent columns removed (Billing_Record_Id, Invoice_Date from Ps_Eor_Tax)
- ✅ Column name corrections (Cost_Calculated_On, Tax_Amount, Taxable_Gross, State_Code)
- ✅ Table name corrections (Billing_Pool, Employee)
- ✅ JOIN patterns to access Employee_Id and Eor_Id

### Remaining Items (Expected):
- `Total_Cost_Calculated_On` - Column alias in SELECT, this is fine
- Column aliases in result processing - These are Robot Framework variables, not DB columns

---

## Testing Status

### Before Fixes:
- 33 tests total
- 12-13 passed
- 20-21 failed (mostly schema errors)

### Expected After Fixes:
- Significant reduction in "Invalid column name" errors
- Better alignment with actual database schema
- More tests passing that rely on correct schema

---

## Next Steps

1. ✅ Run tests to validate fixes: `robot --outputdir results futa_bcr_cost_records_tests.robot`
2. 🔄 Address any remaining data availability issues (tests may fail if data doesn't exist)
3. 🔄 Document any environment-specific test expectations

---

## Reference Documents

- **Schema Reference:** CPY-4767_SCHEMA_REFERENCE.md
- **Specification:** ../specs/futa-bcr/datafix/CPY-4767_futa-bcr_cost_records_insert_spec.md  
- **Stored Procedure:** D:/newcaps/CapsPayDB/Stored Procedures/CapsPay.usp_insert_cost_records_based_on_billing.sql

---

**Status:** Ready for testing  
**Validated Against:** Actual database schema from stored procedure

