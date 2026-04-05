# CPY-4767 Resident State Documentation and Test Updates

## Summary
Updated documentation and test cases to properly reference the `CapsPay.Eo_Eor_Employee_Address` table for employee resident state information.

## Changes Made

### 1. Documentation Updates (CPY-4767_futa-bcr_cost_records_insert_spec.md)

#### Added Employee Address Table Documentation
- **Table Name:** `CapsPay.Eo_Eor_Employee_Address`
- **Purpose:** Employee address information including resident state
- **Key Columns:**
  - `Eor_Employee_Address_Id` - Primary key
  - `State` - Resident state code
  - `Country` - Resident country
- **Join Path:** `Ps_Pay_Sheet.Eor_Employee_Address_Res_Id` → `Eo_Eor_Employee_Address.Eor_Employee_Address_Id`

#### Updated Table Relationships Diagram
```
Ps_Pay_Sheet
    └─ Invoice_Group_Id → Pr_Invoice_Group (contains Eor_Id, Client_Id)
    └─ Eor_Employee_Address_Res_Id → Eo_Eor_Employee_Address (contains resident State, Country)
    └─ Pay_Sheet_Id → Tc_Timecard_Header
                          └─ Timecard_Header_Id → Tc_Timecard_Billing_Tax (billing records)
                          └─ Timecard_Header_Id → Ps_Eor_Tax (cost records)
```

#### Added Important Schema Note
**Note #5:** "Employee Resident State: Join `Ps_Pay_Sheet.Eor_Employee_Address_Res_Id` → `Eo_Eor_Employee_Address.Eor_Employee_Address_Id` to get resident `State` and `Country`"

---

### 2. Test Case Updates (futa_bcr_cost_records_tests.robot)

#### TC013_EOR_CAPS_Work_State_Calculation
**Documentation Updated:**
- Old: "NOTE: This test requires employee resident state data"
- New: "NOTE: Resident state data from CapsPay.Eo_Eor_Employee_Address table (joined via Ps_Pay_Sheet.Eor_Employee_Address_Res_Id)"

#### TC014_EOR_PAI_Resident_State_Calculation
**Documentation Updated:**
- Old: "NOTE: This test requires employee resident state data"
- New: "NOTE: Resident state data from CapsPay.Eo_Eor_Employee_Address table (joined via Ps_Pay_Sheet.Eor_Employee_Address_Res_Id)"

#### TC018_Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR
**SQL Query Updated:**

**Old Query:**
```sql
SELECT
    ps.Eor_Employee_Id,
    CONCAT(em.First_Name, ' ', em.Last_Name) AS Employee_Name,
    e.Resident_State,  -- ❌ OLD: From Eo_Eor_Employee table
    ...
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Eo_Eor_Employee e ON e.Eor_Employee_Id = ps.Eor_Employee_Id
    ...
WHERE e.Resident_State != 'CA'
```

**New Query:**
```sql
SELECT
    ps.Eor_Employee_Id,
    CONCAT(em.First_Name, ' ', em.Last_Name) AS Employee_Name,
    ea.State AS Resident_State,  -- ✅ NEW: From Eo_Eor_Employee_Address table
    ...
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Eo_Eor_Employee_Address ea ON ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    INNER JOIN CapsPay.Eo_Eor_Employee e ON e.Eor_Employee_Id = ps.Eor_Employee_Id
    ...
WHERE ea.State != 'CA'
```

#### TC019_John_Smith_Example_PAI_EOR_Resident_State
**SQL Query Updated:**

**Old Query:**
```sql
SELECT
    ps.Eor_Employee_Id,
    CONCAT(em.First_Name, ' ', em.Last_Name) AS Employee_Name,
    e.Resident_State,  -- ❌ OLD: From Eo_Eor_Employee table
    ...
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Eo_Eor_Employee e ON e.Eor_Employee_Id = ps.Eor_Employee_Id
    ...
WHERE e.Resident_State = 'NY'
```

**New Query:**
```sql
SELECT
    ps.Eor_Employee_Id,
    CONCAT(em.First_Name, ' ', em.Last_Name) AS Employee_Name,
    ea.State AS Resident_State,  -- ✅ NEW: From Eo_Eor_Employee_Address table
    ...
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Eo_Eor_Employee_Address ea ON ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    INNER JOIN CapsPay.Eo_Eor_Employee e ON e.Eor_Employee_Id = ps.Eor_Employee_Id
    ...
WHERE ea.State = 'NY'
```

---

## Impact Analysis

### Why This Change Is Important

1. **Data Accuracy:** The `Eo_Eor_Employee_Address` table is the authoritative source for employee residential address information
2. **Proper Join Path:** Uses the correct foreign key relationship through `Ps_Pay_Sheet.Eor_Employee_Address_Res_Id`
3. **EOR Tax Rules:** 
   - **CAPS (EOR 1):** Calculates on work state (except CA residents on all states)
   - **PAI (EOR 3):** Calculates on resident state
4. **Test Reliability:** Ensures test cases query the correct resident state data

### Tables Involved

| Table | Purpose | Key Column |
|-------|---------|------------|
| `Ps_Pay_Sheet` | Links timecards to employees and addresses | `Eor_Employee_Address_Res_Id` |
| `Eo_Eor_Employee_Address` | Stores employee residential address | `State`, `Country` |
| `Eo_Eor_Employee` | Employee record per EOR | `Eor_Employee_Id` |
| `Eo_Eor_Employee_Master` | Master employee information | `First_Name`, `Last_Name`, `SSN` |

---

## Validation

### All Changes Validated
- ✅ Documentation updated with correct table information
- ✅ Table relationships diagram updated
- ✅ Schema notes updated with join path
- ✅ Test case TC013 documentation updated
- ✅ Test case TC014 documentation updated
- ✅ Test case TC018 SQL query updated
- ✅ Test case TC019 SQL query updated
- ✅ No errors in Robot Framework test file

### Files Modified
1. `D:/newcaps/specs/futa-bcr/datafix/CPY-4767_futa-bcr_cost_records_insert_spec.md`
2. `D:/newcaps/tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot`

---

## Next Steps

### Recommended Actions
1. ✅ Review documentation changes
2. ✅ Review test case SQL query changes
3. 🔄 Run test suite to verify queries execute correctly
4. 🔄 Validate test results match expected behavior

### Test Execution Commands
```bash
# Run all resident state tests
robot --include resident_state tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot

# Run specific test cases
robot --test TC018_Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot
robot --test TC019_John_Smith_Example_PAI_EOR_Resident_State tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot

# Run EOR rules tests
robot --include eor_rules tests/cpy-4767_futa_bcr_cost_records_insert/futa_bcr_cost_records_tests.robot
```

---

## Date
**Updated:** April 5, 2026
**Issue:** CPY-4767 - FUTA BCR Cost Records Insert
**Task:** Add resident state table documentation and update test cases

---

## Related Schema Updates

Following the resident state updates, a comprehensive schema review was conducted:

- **Schema Reference:** `tests/cpy-4767_futa_bcr_cost_records_insert/CPY-4767_SCHEMA_REFERENCE.md`
- **Schema Fixes:** `tests/cpy-4767_futa_bcr_cost_records_insert/CPY-4767_SCHEMA_FIXES_APPLIED.md`
- **Review Summary:** `tests/cpy-4767_futa_bcr_cost_records_insert/CPY-4767_SCHEMA_REVIEW_SUMMARY.md`

All test queries have been updated to use correct column names and proper JOIN patterns to access the resident state information via `Eo_Eor_Employee_Address` table.

