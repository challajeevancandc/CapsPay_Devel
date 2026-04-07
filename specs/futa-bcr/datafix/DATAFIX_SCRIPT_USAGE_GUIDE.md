# Data Fix Script Usage Guide
## CPY-4767: FUTA BCR Cost Records with Before/After Comparison

**Script:** `CPY-4767_DataFix_With_Comparison.sql`  
**Purpose:** Insert missing FUTA BCR cost records with full comparison analysis  
**Date:** April 5, 2026

---

## 🎯 What This Script Does

This comprehensive data fix script provides a **complete before/after comparison** workflow:

### Phase-by-Phase Breakdown:

1. **Phase 1: Read Existing Data**
   - Counts existing billing records
   - Counts existing cost records
   - Summarizes by EOR, Year, and State

2. **Phase 2: Comparison Analysis**
   - Compares billing vs cost record counts
   - Identifies missing cost records
   - Flags mismatches

3. **Phase 3: Preview Data Fix**
   - Runs stored procedure in preview mode
   - Shows what WOULD be inserted
   - No data changes yet

4. **Phase 4: Sample Records**
   - Shows sample billing records needing cost records
   - Shows sample cost records with zero amounts
   - Provides detailed examples

5. **Phase 5: Employee-Level Analysis**
   - YTD subject wages by employee
   - Identifies mismatches
   - Shows top affected employees

6. **Phase 6: Pre-Fix Validation**
   - Checks for cap violations (should be none)
   - Validates data integrity

7. **Phase 7: Execution Decision**
   - Summarizes total records to insert
   - Provides execution recommendations

8. **Phase 8: Execute Data Fix** *(Commented Out)*
   - Actually inserts cost records
   - Tracks execution results
   - Records timing

9. **Phase 9: Post-Fix Validation** *(Commented Out)*
   - Re-validates cap enforcement
   - Verifies all billing records have costs
   - Ensures data integrity

10. **Phase 10: Before/After Comparison** *(Commented Out)*
    - Shows record counts before and after
    - Validates alignment
    - Confirms success

---

## 📋 How to Use This Script

### Step 1: Preview Mode (Safe - Always Run First)

```sql
-- Open the script in SQL Server Management Studio (SSMS)
-- Connect to your target environment:
--   DEV: cpas-db-dev1.dev.aws.castandcrew.com
--   TEST: cpas-db-qa1.dev.aws.castandcrew.com
--   PROD: [Production server]

-- Run the script AS-IS (all execution code is commented out)
-- This will show you:
--   - Current state of billing/cost records
--   - Missing cost records
--   - Preview of what would be inserted
```

**Expected Output:**
- Tables showing existing data
- Comparison summaries
- Preview counts
- No data modifications

---

### Step 2: Review Results

After running in preview mode, review these key outputs:

#### 🔍 Key Tables to Review:

1. **#ExistingBilling** - Current billing records
   ```
   Eor_Id | EOR_Name | Pay_Year | State | Billing_Record_Count | Total_Amount_Billed_On
   ```

2. **#ExistingCost** - Current cost records
   ```
   Eor_Id | EOR_Name | Pay_Year | State | Cost_Record_Count | Total_Amount_Calculated_On
   ```

3. **#ComparisonSummary** - Billing vs Cost comparison
   ```
   Eor_Id | Pay_Year | State | Billing_Records | Cost_Records | Missing_Cost_Records | Status
   ```

4. **#PreviewSummary** - Records to be inserted
   ```
   Eor_Id | EOR_Name | Pay_Year | Records_To_Insert | Total_Cost_Amount
   ```

#### ✅ What to Verify:

- [ ] Missing cost records count makes sense
- [ ] No employees exceed $7,000 cap
- [ ] Total amounts are reasonable
- [ ] States are correct (CA, CT, NY only)
- [ ] Years are correct (2025, 2026)

---

### Step 3: Execute Data Fix (After Review)

**Only after reviewing preview results**, uncomment the execution section:

1. Find the execution section (starts around line 227):
   ```sql
   /*
   -- =====================================================================
   -- PHASE 8: EXECUTE DATA FIX (UNCOMMENT TO RUN)
   -- =====================================================================
   ```

2. Remove the opening `/*` and closing `*/`

3. Run the script again

**This will:**
- Insert the missing cost records
- Track execution results
- Perform post-fix validation
- Show before/after comparison

---

## 📊 Sample Output Explanation

### Phase 1 Output: Existing Billing Records

```
Eor_Id | EOR_Name | Pay_Year | State | Billing_Record_Count | Total_Amount_Billed_On | Total_Billing_Tax
-------|----------|----------|-------|----------------------|------------------------|------------------
1      | CAPS     | 2025     | CA    | 150                  | 1050000.00             | 38850.00
1      | CAPS     | 2025     | CT    | 45                   | 315000.00              | 2520.00
1      | CAPS     | 2025     | NY    | 80                   | 560000.00              | 6160.00
```

**This shows:** Number of billing records that exist for each EOR/Year/State combination

---

### Phase 2 Output: Comparison

```
Eor_Id | Pay_Year | State | Billing_Records | Cost_Records | Missing_Cost_Records | Status
-------|----------|-------|-----------------|--------------|----------------------|------------------
1      | 2025     | CA    | 150             | 120          | 30                   | ⚠️ Partial Cost Records
1      | 2025     | CT    | 45              | 0            | 45                   | ❌ No Cost Records
```

**This shows:** Which EOR/Year/State combinations have missing cost records

**Interpretation:**
- **✅ Match**: Billing count = Cost count (good!)
- **⚠️ Partial**: Some cost records exist, but not all
- **❌ No Cost Records**: Zero cost records exist

---

### Phase 3 Output: Preview Summary

```
Eor_Id | EOR_Name | Pay_Year | Records_To_Insert | Total_Cost_Amount_Calculated_On | Total_Cost_Amount
-------|----------|----------|-------------------|----------------------------------|------------------
1      | CAPS     | 2025     | 30                | 210000.00                        | 7770.00
3      | PAI      | 2025     | 15                | 105000.00                        | 3885.00
```

**This shows:** How many records the stored procedure will insert and the total amounts

---

### Phase 5 Output: Employee YTD Analysis

```
Eor_Id | EOR_Name | Pay_Year | Eor_Employee_Id | Billing_YTD | Cost_YTD | Difference | Status
-------|----------|----------|-----------------|-------------|----------|------------|------------------
1      | CAPS     | 2025     | 12345           | 15000.00    | 7000.00  | 8000.00    | ⚠️ Mismatch
1      | CAPS     | 2025     | 67890           | 7000.00     | 0.00     | 7000.00    | ❌ No Cost Records
```

**This shows:** Employees whose billing and cost totals don't match

**Expected:**
- Billing YTD can exceed $7,000 (billed across multiple clients)
- Cost YTD should never exceed $7,000 (capped per employee+EOR)
- Difference indicates missing cost records

---

## ⚠️ Important Notes

### Before Running in PRODUCTION:

1. ✅ **Always run in DEV first**
   - Test the preview mode
   - Verify results make sense
   - Check sample records

2. ✅ **Then run in TEST environment**
   - Validate with QA team
   - Review actual data
   - Confirm no issues

3. ✅ **Backup production data**
   - Although stored procedure uses transactions
   - Extra safety for production

4. ✅ **Review preview carefully**
   - Check record counts
   - Verify amounts are reasonable
   - Ensure no cap violations

5. ✅ **Execute during maintenance window**
   - Minimize user impact
   - Monitor execution
   - Be ready to rollback if needed

---

## 🔍 Validation Checks

### Pre-Fix Checks (Phase 6):
- ✅ No employees should exceed $7,000 cap in existing data
- ✅ Identifies data quality issues

### Post-Fix Checks (Phase 9):
- ✅ No employees exceed $7,000 cap after fix
- ✅ All billing records have cost records
- ✅ Billing/cost alignment verified

---

## 📊 Expected Results

### Typical Scenario:

**Before Fix:**
- Billing Records: 500
- Cost Records: 350
- Missing: 150

**After Fix:**
- Billing Records: 500
- Cost Records: 500
- Missing: 0 ✅

**Status:** ✅ All billing records now have cost records

---

## 🎯 Success Criteria

After running the full script with execution phase:

- [ ] Preview phase shows expected record counts
- [ ] No employees exceed $7,000 cap (before fix)
- [ ] Execution completes without errors
- [ ] All billing records have cost records (after fix)
- [ ] No employees exceed $7,000 cap (after fix)
- [ ] Before/after comparison shows correct alignment

---

## 🚨 Troubleshooting

### Issue: "No records to insert"
**Possible Causes:**
- All cost records already exist
- No billing records in the system for Tax Type 13341
- Filters too restrictive (check Pay_Year, Eor_Id, States)

**Solution:**
- Review Phase 1 output to confirm billing records exist
- Check if cost records were already created
- Verify Tax Type ID is correct (13341)

---

### Issue: "Some employees exceed $7,000 cap"
**Possible Causes:**
- Data corruption in existing cost records
- Manual data entry errors
- Previous calculation errors

**Solution:**
- Review specific employees flagged
- Investigate with business team
- May need separate data cleanup script

---

### Issue: "Billing without cost after fix"
**Possible Causes:**
- Execution didn't complete
- Transaction rolled back
- New billing records added during execution

**Solution:**
- Review execution error messages
- Check transaction logs
- Re-run the script (it's idempotent)

---

## 🔧 Customization Options

### Run for Specific EOR Only:

**Option 1: CAPS Only (EOR_ID = 1)**
```sql
-- In Phase 1, change:
AND ig.Eor_Id IN (1, 3)  -- Change to:
AND ig.Eor_Id = 1  -- CAPS only
```

**Option 2: PAI Only (EOR_ID = 3)**
```sql
AND ig.Eor_Id = 3  -- PAI only
```

---

### Run for Specific Year Only:

**Option: 2025 Only**
```sql
-- In Phase 1, change:
AND ps.Pay_Year IN (2025, 2026)  -- Change to:
AND ps.Pay_Year = 2025  -- 2025 only
```

---

### Run for Specific State Only:

**Option: CA Only**
```sql
-- In Phase 1, change:
AND btax.Work_State IN ('CA', 'CT', 'NY')  -- Change to:
AND btax.Work_State = 'CA'  -- CA only
```

---

## 📈 Performance Expectations

### Preview Phase (Phases 1-7):
- Small dataset (<1000 records): 10-30 seconds
- Medium dataset (1000-10000): 30-90 seconds
- Large dataset (>10000): 1-5 minutes

### Execution Phase (Phases 8-10):
- Depends on records to insert
- Typically 2-3x preview time
- Includes validation queries

**Total Time:** Usually 5-15 minutes for complete run

---

## ✅ Quality Assurance Checklist

### Before Execution:
- [ ] Script reviewed by development team
- [ ] Tested in DEV environment
- [ ] Tested in TEST environment
- [ ] QA sign-off received
- [ ] Preview results reviewed
- [ ] Backup plan documented

### After Execution:
- [ ] All validations passed
- [ ] No cap violations
- [ ] Billing/cost alignment confirmed
- [ ] Execution results logged
- [ ] Business team notified

---

## 📚 Related Documents

1. **Specification:** `CPY-4767_futa-bcr_cost_records_insert_spec.md`
2. **Parameter Standards:** `CPY-4767_PARAMETER_STANDARDS.md`
3. **Environment Config:** `CPY-4767_ENVIRONMENT_CONFIGURATION.md`
4. **SP Code Review:** `SP_CODE_REVIEW.md`
5. **Test Suite:** `tests/cpy-4767_futa_bcr_cost_records_insert/`

---

## 🎓 Example Usage Workflow

### In DEV Environment:

```sql
-- 1. Connect to DEV
USE Caps_Pay_Payroll_Dev_Redesign;

-- 2. Run preview script (as-is, execution commented out)
-- [Paste entire script]

-- 3. Review all phase outputs
-- 4. Verify results make sense

-- 5. If satisfied, uncomment execution section and run
```

### In TEST Environment:

```sql
-- 1. Connect to TEST
USE Caps_Pay_Payroll_Test;

-- 2. Run preview first
-- [Paste script with execution commented]

-- 3. Review with QA team
-- 4. Uncomment execution and run
-- 5. Validate post-fix results
```

### In PRODUCTION Environment:

```sql
-- 1. Connect to PRODUCTION
USE [Production_Database_Name];

-- 2. Run preview one final time
-- 3. Review with business stakeholders
-- 4. During approved maintenance window:
--    - Uncomment execution section
--    - Run full script
--    - Monitor progress
--    - Validate results
-- 5. Document results for audit trail
```

---

## 📊 Output Interpretation Guide

### Good Signs ✅:
- Billing_Records = Cost_Records (after fix)
- No employees exceed $7,000 cap
- All validations pass
- Execution completes without errors

### Warning Signs ⚠️:
- Large discrepancy in record counts
- Multiple employees near $7,000 cap
- Unusual amounts

### Red Flags ❌:
- Employees exceeding $7,000 cap
- Validation failures
- Execution errors
- Transaction rollbacks

---

## 🎯 Success Metrics

**Data Fix is Successful When:**

1. ✅ All billing records have corresponding cost records
2. ✅ No employees exceed $7,000 YTD cap
3. ✅ Cost amounts calculated correctly
4. ✅ All validations pass
5. ✅ Before/after comparison shows proper alignment

---

**Created:** April 5, 2026  
**Ticket:** CPY-4767  
**Version:** 1.0  
**Status:** ✅ Ready for use

