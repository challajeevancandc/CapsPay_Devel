# CPY-4767 Developer Quick Reference - State-Specific Caps

**Version:** 2.4  
**Date:** April 15, 2026  
**Status:** Implementation Ready - Updated for State Extraction from Tax Description

---

## 🎯 The Critical Fix

### MUST partition running totals by STATE (from Tax Description)

```sql
-- ❌ WRONG (Missing State)
PARTITION BY Eor_Id, Eor_Employee_Id

-- ✅ CORRECT (Includes tax_state from Pr_Tax_States)
PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state
```

**Why?** Each state has a separate $7,000 cap.

**State Source:** Single column `tax_state` from `Pr_Tax_States.State_Code` (extracted from tax description)

---

## 📝 Implementation Checklist

### Step 1: Extract State from Tax Description

```sql
-- Join with Pr_Tax_States to get state from description
INNER JOIN CapsPay.Pr_Tax_States tax_states
    ON tax_states.State_Num = RIGHT(tax.Description, 2)
       AND tax_states.State_Code IN (SELECT TRIM(value) FROM STRING_SPLIT(@P_State_Codes, ','))
```

**Action:** Extract state_num from last 2 characters of Description field

**Example:**
- Description: `"SUPPLEMENTAL FUTA BCR - 06"`
- Extracted: `RIGHT(Description, 2)` = `"06"`
- Joined: `State_Num = '06'` → `State_Code = 'CA'`

---

### Step 2: Update Running Total Calculation

```sql
SELECT *,
    SUM(Amount_Billed_On) OVER (
        PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state  -- ← Single tax_state column
        ORDER BY Row_Sequence
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Running_Total
FROM base_data
```

**Action:** Add `tax_state` to PARTITION BY clause (from Pr_Tax_States.State_Code)

---

### Step 3: Populate State Column

```sql
INSERT INTO Ps_Eor_Tax (..., State, ...)
SELECT 
    ...,
    tax_state AS State,  -- ← Use tax_state from Pr_Tax_States (ONLY state column)
    ...
```

**Action:** Use `tax_state` as the single state column (no Work_State, no resident_state)

---

### Step 4: Test Multi-State Scenario

```sql
-- Test data: Employee works in CA and NY
CA: $5K → Cost $5K
NY: $5K → Cost $5K
Total: $10K (NOT $7K!)
```

**Action:** Verify separate caps per state

---

### Step 4: Run Validation Query

```sql
SELECT State, Eor_Employee_Id, SUM(Amount_Calculated_On)
FROM Ps_Eor_Tax
WHERE Tax_Type_Id = 13341 AND Is_Deleted = 0
GROUP BY State, Eor_Employee_Id
HAVING SUM(Amount_Calculated_On) > 7000.01
```

**Expected:** 0 rows (no violations)

---

## 🧪 Critical Test Cases

### TC056: Two States Under Cap
- CA: $5K → $5K cost
- NY: $5K → $5K cost
- **Verify:** Total = $10K

### TC057: One State Exceeds
- CA: $8K → $7K cost (capped)
- NY: $3K → $3K cost (full)
- **Verify:** Total = $10K

### TC059: Multi-State Validation
- CA: $7K, NY: $7K, CT: $7K
- **Verify:** Total = $21K (3 separate caps)

---

## 📖 Reference Example

### Sarah Chen (Example 5)

**Setup:** CO resident, works CA + NY + CT

**Results:**
| State | Billing | Cost | Status |
|-------|---------|------|--------|
| CA | $9K | $7K | Capped |
| NY | $9K | $7K | Capped |
| CT | $3K | $3K | Under |
| **Total** | **$21K** | **$17K** | 3 caps |

**Key:** Each state has separate $7K cap!

---

## ⚡ Performance Indexes

```sql
-- 1. For soft delete
CREATE INDEX IX_Ps_Eor_Tax_Soft_Delete
ON Ps_Eor_Tax (Tax_Type_Id, Is_Deleted, Updated_On)
INCLUDE (Timecard_Header_Id, State, Amount_Calculated_On)
WHERE Is_Deleted = 0;

-- 2. For data collection
CREATE INDEX IX_Billing_Tax_Collection
ON Tc_Timecard_Billing_Tax (Tax_Type_Id, Is_Deleted, Created_On)
INCLUDE (Timecard_Header_Id, Work_State, Amount_Billed_On, Tax_Rate);

-- 3. For lookups
CREATE INDEX IX_Ps_Eor_Tax_Lookup
ON Ps_Eor_Tax (Timecard_Header_Id, Tax_Type_Id, Is_Deleted)
INCLUDE (State) WHERE Is_Deleted = 0;

-- 4. For state cap validation
CREATE INDEX IX_Ps_Eor_Tax_State_Cap
ON Ps_Eor_Tax (Tax_Type_Id, State, Is_Deleted)
INCLUDE (Amount_Calculated_On) WHERE Is_Deleted = 0;
```

---

## 🔍 Where to Find Full Details

**Specification:**
- File: CPY-4767_futa-bcr_cost_records_insert_spec.md v2.3
- Section: Implementation Guidance

**Code Review:**
- File: CPY-4767_CODE_REVIEW_REPORT_V2.md
- Issues: All critical items documented

**Fixes Summary:**
- File: CPY-4767_CODE_REVIEW_FIXES_APPLIED.md
- Checklist: Complete implementation guide

---

## ⚠️ Common Mistakes to Avoid

### ❌ DON'T: Global $7K Cap
```sql
-- This is WRONG
Total across all states capped at $7K
```

### ✅ DO: Per-State $7K Cap
```sql
-- This is CORRECT
CA: Up to $7K
NY: Up to $7K (separate)
CT: Up to $7K (separate)
```

### ❌ DON'T: Forget State Column
```sql
-- Missing State
INSERT INTO Ps_Eor_Tax (Timecard_Header_Id, Amount, ...)
```

### ✅ DO: Include State from Work_State
```sql
-- Include State
INSERT INTO Ps_Eor_Tax (..., State, ...)
SELECT ..., Work_State AS State, ...
```

---

## ✅ Validation Checklist

After implementation:

- [ ] Running total partitions by Eor_Id, Eor_Employee_Id, **State**
- [ ] State column populated from Work_State
- [ ] Multi-state employee test passes
- [ ] Validation query returns 0 rows (no violations)
- [ ] Sarah Chen example test passes
- [ ] TC056-TC060 all pass
- [ ] Performance meets targets (< 200 sec for large dataset)
- [ ] Indexes created

---

## 🎯 Quick Win

**Use the provided SQL samples!**

1. Go to specification → Implementation Guidance
2. Copy window function code
3. Copy INSERT statement
4. Copy validation query
5. Adapt to your stored procedure
6. Test with Sarah Chen scenario
7. ✅ Done!

---

**Quick Reference Card**  
**For:** CPY-4767 State-Specific Cap Implementation  
**Version:** 2.3  
**Date:** April 13, 2026

**Remember:** $7,000 cap PER STATE! 🎯

