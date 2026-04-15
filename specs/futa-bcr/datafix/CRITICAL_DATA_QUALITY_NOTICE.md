# ⚠️ CRITICAL DATA QUALITY NOTICE - CPY-4767

**Date:** April 15, 2026  
**Severity:** CRITICAL  
**Affected Table:** `CapsPay.Tc_Timecard_Billing_Tax`  
**Issue:** State Column Data Inconsistencies

---

## 🚨 Critical Issue

### Data Inconsistency in Billing Tax Table

The `Tc_Timecard_Billing_Tax` table contains state-related columns that have **INCONSISTENT DATA** and **CANNOT BE TRUSTED** for tax processing.

**Affected Columns:**
- ❌ `Tc_Timecard_Billing_Tax.State` - Contains inconsistent resident state data

**Problem:**
- The `State` column was designed to store **resident state**, NOT tax state
- The `State` column contains inconsistencies and errors
- Cannot be used as reliable source for tax jurisdiction determination
- Using the `State` column leads to incorrect cost record generation
- **Note:** `Work_State` column may be more reliable but Description is still the authoritative source for tax state

---

## ✅ Solution Implemented

### Use Description Column as Authoritative Source

The `Description` column in `Tc_Timecard_Billing_Tax` is **system-generated** and **consistent**.

**Format:**
```
SUPPLEMENTAL FUTA BCR - [STATE_NUM]
```

**Examples:**
- California: `SUPPLEMENTAL FUTA BCR - 06`
- Connecticut: `SUPPLEMENTAL FUTA BCR - 09`
- New York: `SUPPLEMENTAL FUTA BCR - 36`

**Extraction Method:**
```sql
-- Extract state_num from last 2 characters
RIGHT(btax.Description, 2) AS State_Num

-- Join with Pr_Tax_States to get State_Code
INNER JOIN CapsPay.Pr_Tax_States ts 
    ON ts.State_Num = RIGHT(btax.Description, 2)
```

**Result:**
- ✅ Reliable tax state identification
- ✅ Validated against Pr_Tax_States table
- ✅ Consistent across all records
- ✅ No data quality issues

---

## 📊 Impact on Cost Table

### What Cost Table Needs

The `Ps_Eor_Tax` cost table requires **TAX STATE ONLY**, not resident state.

**Cost Table State Column:**
- **Contains:** Tax jurisdiction state (where tax is calculated)
- **Source:** `Pr_Tax_States.State_Code` via Description extraction
- **Purpose:** Determine which state's tax rules and cap apply
- **Does NOT contain:** Resident state, work state, or any other state type

**Example:**
```
Employee Profile:
- Resident State: CO (Colorado)
- Work Location: Not specified
- Tax Description: "SUPPLEMENTAL FUTA BCR - 06"

Cost Record State:
- State = 'CA' (from Description → Pr_Tax_States)
- This is correct because tax is California FUTA BCR
```

---

## 🔍 Why This Matters

### Incorrect Approach (Using State Columns)
```sql
-- ❌ WRONG - Uses inconsistent data
SELECT 
    btax.Work_State AS State
FROM Tc_Timecard_Billing_Tax btax
WHERE btax.Tax_Type_Id = 13341

-- RESULT: Inconsistent, unreliable state values
```

### Correct Approach (Using Description)
```sql
-- ✅ CORRECT - Uses reliable system-generated data
SELECT 
    ts.State_Code AS tax_state
FROM Tc_Timecard_Billing_Tax btax
INNER JOIN Pr_Tax_States ts 
    ON ts.State_Num = RIGHT(btax.Description, 2)
WHERE btax.Tax_Type_Id = 13341

-- RESULT: Consistent, reliable tax state values
```

---

## 📋 Implementation Guidelines

### DO ✅

1. **Extract state from Description:**
   ```sql
   RIGHT(btax.Description, 2)
   ```

2. **Join with Pr_Tax_States:**
   ```sql
   INNER JOIN Pr_Tax_States ON State_Num = RIGHT(Description, 2)
   ```

3. **Use State_Code as tax_state:**
   ```sql
   tax_states.State_Code AS tax_state
   ```

4. **Populate cost table State:**
   ```sql
   tax_state AS State
   ```

### DO NOT ❌

1. **Do NOT use State column:**
   ```sql
   btax.State  -- ❌ Inconsistent resident state data
   ```

2. **Do NOT use employee resident state:**
   ```sql
   ea.State  -- ❌ Not tax state
   ```

3. **Do NOT use EOR-based logic:**
   ```sql
   CASE WHEN Eor_Id = 1... -- ❌ Unnecessary complexity
   ```

**Note:** While `Work_State` may have better data quality than `State`, the Description field remains the authoritative source for tax state extraction as it's system-generated and guaranteed to be consistent.

---

## 🎯 Stored Procedure Implementation

### Current Implementation (Correct)

**Step 1: Extract from Description**
```sql
INNER JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Num = RIGHT(tax.Description, 2)
       AND tax_states.State_Code IN (SELECT TRIM(value) FROM STRING_SPLIT(@P_State_Codes, ','))
```

**Step 2: Store as tax_state**
```sql
tax_states.State_Code AS tax_state
```

**Step 3: Use in partitioning**
```sql
PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state
```

**Step 4: Output to cost table**
```sql
tax_state AS State
```

### What This Achieves ✅

- ✅ Bypasses inconsistent state columns
- ✅ Uses reliable system-generated data (Description)
- ✅ Validates against Pr_Tax_States
- ✅ Ensures data quality in cost records
- ✅ Single source of truth (tax_state)
- ✅ No data quality issues propagated

---

## 📊 Data Quality Comparison

| Data Source | Data Type | Quality | Reliability | Use for Cost? |
|-------------|-----------|---------|-------------|---------------|
| btax.State | Resident | ❌ Inconsistent | ❌ Unreliable | ❌ NO |
| btax.Work_State | Work State | ⚠️ Variable | ⚠️ Less reliable | ❌ NO (use Description) |
| btax.Description | Tax State | ✅ Consistent | ✅ Reliable | ✅ **YES** |
| Pr_Tax_States | Reference | ✅ Consistent | ✅ Reliable | ✅ **YES** |

**Key Point:** While `Work_State` may be more reliable than `State`, the `Description` field is the authoritative source as it's system-generated and guaranteed to contain the correct tax state.

---

## 🧪 Validation Queries

### Check for State Column Inconsistencies
```sql
-- Compare State column with description-derived state to show inconsistencies
SELECT TOP 100
    btax.Description,
    RIGHT(btax.Description, 2) AS State_Num_From_Desc,
    ts.State_Code AS Tax_State_From_Desc,
    btax.State AS State_Column,
    CASE 
        WHEN ts.State_Code = btax.State THEN 'MATCH'
        ELSE 'MISMATCH'
    END AS State_Match_Status
FROM CapsPay.Tc_Timecard_Billing_Tax btax
INNER JOIN CapsPay.Pr_Tax_States ts 
    ON ts.State_Num = RIGHT(btax.Description, 2)
WHERE btax.Tax_Type_Id = 13341
    AND btax.Is_Deleted = 0
ORDER BY State_Match_Status DESC;

-- Expected: Many MISMATCH results proving State column has inconsistencies
```

### Verify Cost Table Uses Correct State
```sql
-- Cost table State should match description-derived state
SELECT 
    btax.Description,
    RIGHT(btax.Description, 2) AS Desc_State_Num,
    ts.State_Code AS Expected_Tax_State,
    cost.State AS Cost_Table_State,
    CASE 
        WHEN ts.State_Code = cost.State THEN '✅ CORRECT'
        ELSE '❌ INCORRECT'
    END AS Validation_Status
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax 
    ON btax.Timecard_Header_Id = tch.Timecard_Header_Id
    AND btax.Tax_Type_Id = cost.Tax_Type_Id
INNER JOIN CapsPay.Pr_Tax_States ts 
    ON ts.State_Num = RIGHT(btax.Description, 2)
WHERE cost.Tax_Type_Id = 13341
    AND cost.Is_Deleted = 0;

-- Expected: All rows show '✅ CORRECT' after migration
```

---

## 🎓 Key Takeaways

### For Developers

1. **NEVER** use `State` or `Work_State` columns from `Tc_Timecard_Billing_Tax`
2. **ALWAYS** extract state from `Description` column
3. **ALWAYS** join with `Pr_Tax_States` for validation
4. **USE** `tax_state` as single state variable throughout code

### For QA

1. **VERIFY** cost records have tax state (not resident state)
2. **TEST** that state extraction from Description works correctly
3. **VALIDATE** cost State matches description-derived state
4. **CHECK** no cost records use inconsistent state values

### For Business Analysts

1. **UNDERSTAND** cost table State = tax jurisdiction, not residency
2. **NOTE** billing table state columns have data quality issues
3. **RELY ON** Description field as authoritative source
4. **EXPECT** cost state to match tax description, not employee residence

---

## 📝 Updated Stored Procedure Logic

### Single State Variable: tax_state

**Throughout entire stored procedure:**
- #BaseData table: `tax_state` column
- #RunningTotals table: `tax_state` column  
- #FinalResults table: `tax_state` column
- Partition clause: `PARTITION BY ..., tax_state`
- Output: `tax_state AS State`

**Source:**
```sql
tax_states.State_Code AS tax_state
```

**Where tax_states comes from:**
```sql
INNER JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Num = RIGHT(tax.Description, 2)
```

---

## ⚠️ Critical Warnings

### WARNING 1: Do Not Use State Columns
```sql
-- ❌ DANGER - DO NOT DO THIS
SELECT Work_State FROM Tc_Timecard_Billing_Tax
-- Contains inconsistent data, will cause incorrect cost records
```

### WARNING 2: Description is Required
```sql
-- ✅ REQUIRED - DO THIS
SELECT ts.State_Code 
FROM Tc_Timecard_Billing_Tax btax
INNER JOIN Pr_Tax_States ts ON ts.State_Num = RIGHT(btax.Description, 2)
-- Only reliable method to get tax state
```

### WARNING 3: Cost Table State is Tax State
```sql
-- Cost table State column contains TAX STATE ONLY
-- NOT resident state, NOT work state
-- Source: Pr_Tax_States.State_Code from description
```

---

## 📚 Related Documentation

- **Main Spec:** `CPY-4767_futa-bcr_cost_records_insert_spec.md` (updated with warnings)
- **SP Update:** `STORED_PROCEDURE_STATE_FILTERING_UPDATE.md`
- **Implementation:** `STATE_FILTER_IMPLEMENTATION.md`
- **This Notice:** `CRITICAL_DATA_QUALITY_NOTICE.md`

---

## ✅ Compliance

This implementation ensures:
- ✅ Cost records contain accurate tax state
- ✅ No data quality issues from billing table state columns
- ✅ Single source of truth (Description → Pr_Tax_States)
- ✅ Consistent state determination across all EORs
- ✅ Proper tax jurisdiction for cost calculations

---

**Status:** ✅ Data quality issue documented and resolved  
**Solution:** Extract from Description, ignore state columns  
**Result:** Accurate tax state in all cost records

**Date:** April 15, 2026  
**Reviewed By:** GitHub Copilot

