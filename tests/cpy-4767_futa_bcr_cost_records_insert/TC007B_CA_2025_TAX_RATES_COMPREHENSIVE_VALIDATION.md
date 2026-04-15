# TC007B - California 2025 Tax Rates Comprehensive Validation

**Test Case:** `TC007B_Verify_CA_2025_Tax_Rates_Billing_And_Cost_Match`  
**Created:** April 15, 2026  
**Type:** Critical Tax Rate Validation  
**Tags:** `critical`, `tax_rates`, `2025`, `CA`, `billing_cost_validation`, `comprehensive`

---

## Purpose

This test case provides **comprehensive validation** of California FUTA BCR tax rates for 2025 by checking:

1. ✅ **Billing tax rates** match specification
2. ✅ **Cost tax rates** match specification  
3. ✅ **Billing and cost rates are consistent** with each other

Unlike TC004 which only validates cost table rates, TC007B validates **both billing and cost tables** and ensures they are synchronized.

---

## What It Validates

### Expected CA 2025 Tax Rates (Per Specification)

| Period | Rate | Percentage | Effective Dates |
|--------|------|------------|-----------------|
| Initial | 0.037000 | 3.7% | May 28 - Dec 15, 2025 |
| Eliminated | 0.000000 | 0.0% | Dec 16, 2025+ |

### Validation Steps

#### Part 1: Billing Tax Rates
- Queries `Tc_Timecard_Billing_Tax` table
- Checks for CA records in 2025
- Validates each rate against specification
- Reports: rate, record count, date range
- Identifies: valid initial rate, valid eliminated rate, invalid rates

#### Part 2: Cost Tax Rates
- Queries `Ps_Eor_Tax` table
- Checks for CA records in 2025
- Validates each rate against specification
- Reports: rate, record count, date range
- Identifies: valid initial rate, valid eliminated rate, invalid rates

#### Part 3: Consistency Check
- Compares billing vs cost findings
- Detects missing cost data (migration issue)
- Ensures rates are synchronized
- Reports comprehensive summary

---

## Test Logic

### Queries

**Billing Query:**
```sql
SELECT DISTINCT
    btax.Tax_Rate,
    COUNT(*) AS Record_Count,
    MIN(ig.Pay_Date) AS Earliest_Date,
    MAX(ig.Pay_Date) AS Latest_Date
FROM CapsPay.Tc_Timecard_Billing_Tax btax WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch
INNER JOIN CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig
INNER JOIN CapsPay.Pr_Tax_States st
WHERE btax.Tax_Type_Id = 13341
    AND st.State_Code = 'CA'
    AND YEAR(ig.Pay_Date) = 2025
GROUP BY btax.Tax_Rate
```

**Cost Query:**
```sql
SELECT DISTINCT
    cost.Tax_Rate,
    COUNT(*) AS Record_Count,
    MIN(ig.Pay_Date) AS Earliest_Date,
    MAX(ig.Pay_Date) AS Latest_Date
FROM CapsPay.Ps_Eor_Tax cost WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch
INNER JOIN CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig
WHERE cost.Tax_Type_Id = 13341
    AND cost.State = 'CA'
    AND YEAR(ig.Pay_Date) = 2025
GROUP BY cost.Tax_Rate
```

### Validation Rules

1. **Rate Matching:** `abs(actual_rate - expected_rate) <= 0.0001`
2. **Expected Rates:** 3.7% OR 0.0% (both are valid for 2025)
3. **Invalid Rates:** Any rate that doesn't match 3.7% or 0.0%
4. **Consistency:** If billing exists, cost should exist (post-migration)

### Pass/Fail Criteria

**PASS if:**
- All billing rates are valid (3.7% or 0.0%)
- All cost rates are valid (3.7% or 0.0%)
- No inconsistencies detected
- OR no data found (acceptable pre-migration)

**FAIL if:**
- Any invalid billing rate found
- Any invalid cost rate found
- Billing exists but cost is missing (post-migration)

**SKIP if:**
- Testing year is not 2025 (graceful skip)

---

## Sample Output

### Success Case
```
========================================
TC007B: Comprehensive CA 2025 Tax Rate Validation
========================================
Expected CA 2025 Rates:
  Initial (May 28-Dec 15): 3.7%
  Eliminated (Dec 16+): 0.0%

--- Part 1: Billing Tax Rates ---
Billing: Found 2 distinct rate(s)
  Rate 0.0%: 45 records (2025-12-16 to 2025-12-31)
    ✅ Eliminated rate
  Rate 3.7%: 2345 records (2025-05-28 to 2025-12-15)
    ✅ Initial rate

--- Part 2: Cost Tax Rates ---
Cost: Found 2 distinct rate(s)
  Rate 0.0%: 45 records (2025-12-16 to 2025-12-31)
    ✅ Eliminated rate
  Rate 3.7%: 2345 records (2025-05-28 to 2025-12-15)
    ✅ Initial rate

--- Part 3: Billing vs Cost Consistency ---

========================================
Validation Summary:
  Billing rates found: 2
    Initial (3.7%): True
    Eliminated (0.0%): True
    Invalid: 0
  Cost rates found: 2
    Initial (3.7%): True
    Eliminated (0.0%): True
    Invalid: 0

✅ TC007B PASSED: CA 2025 tax rates validated successfully
  ✓ Billing rates are correct
  ✓ Cost rates are correct
  ✓ Billing and cost are consistent
========================================
```

### Failure Case (Invalid Rate)
```
========================================
TC007B: Comprehensive CA 2025 Tax Rate Validation
========================================

--- Part 1: Billing Tax Rates ---
Billing: Found 3 distinct rate(s)
  Rate 0.0%: 45 records (2025-12-16 to 2025-12-31)
    ✅ Eliminated rate
  Rate 3.7%: 2345 records (2025-05-28 to 2025-12-15)
    ✅ Initial rate
  Rate 5.0%: 123 records (2025-06-01 to 2025-06-30)
    ⚠️  INVALID

--- Part 2: Cost Tax Rates ---
Cost: Found 2 distinct rate(s)
  Rate 0.0%: 45 records (2025-12-16 to 2025-12-31)
    ✅ Eliminated rate
  Rate 3.7%: 2345 records (2025-05-28 to 2025-12-15)
    ✅ Initial rate

========================================
Validation Summary:
  Billing rates found: 3
    Initial (3.7%): True
    Eliminated (0.0%): True
    Invalid: 1
  Cost rates found: 2
    Initial (3.7%): True
    Eliminated (0.0%): True
    Invalid: 0

⚠️  ISSUES DETECTED:
  - Billing has invalid rate: 5.0%
========================================

TC007B FAILED: Found 1 issue(s) with CA 2025 tax rates. See details above.
```

### Failure Case (Missing Cost Data)
```
========================================
TC007B: Comprehensive CA 2025 Tax Rate Validation
========================================

--- Part 1: Billing Tax Rates ---
Billing: Found 2 distinct rate(s)
  Rate 0.0%: 45 records (2025-12-16 to 2025-12-31)
    ✅ Eliminated rate
  Rate 3.7%: 2345 records (2025-05-28 to 2025-12-15)
    ✅ Initial rate

--- Part 2: Cost Tax Rates ---
Cost: Found 0 distinct rate(s)

--- Part 3: Billing vs Cost Consistency ---

========================================
Validation Summary:
  Billing rates found: 2
    Initial (3.7%): True
    Eliminated (0.0%): True
    Invalid: 0
  Cost rates found: 0
    Initial (3.7%): False
    Eliminated (0.0%): False
    Invalid: 0

⚠️  ISSUES DETECTED:
  - Billing data exists but NO cost data found (migration issue)
========================================

TC007B FAILED: Found 1 issue(s) with CA 2025 tax rates. See details above.
```

---

## Running the Test

### Run TC007B specifically:
```bash
robot --test TC007B_Verify_CA_2025_Tax_Rates_Billing_And_Cost_Match \
      --variable PAY_YEAR:2025 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

### Run with other CA tests:
```bash
robot --include CA \
      --variable PAY_YEAR:2025 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

### Run all 2025 tax rate tests:
```bash
robot --include tax_rates --include 2025 \
      --variable PAY_YEAR:2025 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

### Run critical tests (includes TC007B):
```bash
robot --include critical \
      --variable PAY_YEAR:2025 \
      --variable EOR_ID:1 \
      futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Comparison with Other Tests

### TC004 vs TC007B

| Feature | TC004 | TC007B |
|---------|-------|--------|
| Validates Billing Rates | ❌ No | ✅ Yes |
| Validates Cost Rates | ✅ Yes | ✅ Yes |
| Checks Consistency | ❌ No | ✅ Yes |
| Detects Missing Cost | ❌ No | ✅ Yes |
| Scope | Cost only | Both tables |
| Type | Basic | Comprehensive |

### When to Use Each Test

**Use TC004 when:**
- Quick validation of cost table only
- Part of larger test suite
- Basic smoke testing

**Use TC007B when:**
- Full validation needed
- Post-migration verification
- Debugging data inconsistencies
- Critical validation checkpoint

---

## Key Features

### 1. Dual Table Validation
- Validates both source (billing) and target (cost) tables
- Ensures migration completeness

### 2. Consistency Checking
- Detects when billing exists but cost is missing
- Critical for post-migration validation

### 3. Detailed Reporting
- Shows rates from both tables side-by-side
- Clear indication of which table has issues
- Comprehensive summary statistics

### 4. Multiple Rate Support
- Handles 2025's two-rate scenario (3.7% and 0.0%)
- Validates both rate periods

### 5. Smart Skip Logic
- Gracefully skips if testing wrong year
- Passes if no data (pre-migration acceptable)

---

## Troubleshooting

### Test Fails with "Invalid Rate"
**Cause:** Incorrect tax rate in billing or cost table  
**Action:** Check rate configuration, verify migration logic

### Test Fails with "Missing Cost Data"
**Cause:** Cost records not generated/migrated  
**Action:** Run cost generation stored procedure

### Test Passes but Shows Warning
**Cause:** One of the expected rates (3.7% or 0.0%) not found  
**Action:** Check if data covers both rate periods (May-Dec 15 and Dec 16+)

---

## Benefits

1. ✅ **Complete Coverage:** Validates both billing and cost
2. ✅ **Detects Migration Issues:** Finds missing cost records
3. ✅ **Data Quality:** Ensures rates are correct in both tables
4. ✅ **Consistency:** Verifies billing and cost are synchronized
5. ✅ **Specification Compliance:** Validates against CPY-4767 spec
6. ✅ **Debugging Friendly:** Clear output shows exact issues

---

## Related Test Cases

- **TC004:** Validates CA 2025 cost rates only
- **TC005:** Validates NY 2025 cost rates only
- **TC006:** Validates CT 2025 cost rates only
- **TC007:** Validates CA 2026 cost rates only
- **TC007A:** Validates state filter (CA, CT, NY only)

---

## Specification Reference

**Document:** CPY-4767_futa-bcr_cost_records_insert_spec.md  
**Section:** Tax Rates - 2025 Tax Rates  
**CA 2025 Rates:**
- Initial: 0.037000 (3.7%) - Effective May 28, 2025
- Eliminated: 0.000000 (0.0%) - Effective Dec 16, 2025

---

## Maintenance Notes

- Test is year-specific (2025 only)
- Adjust expected rates if specification changes
- Tolerance of 0.0001 for floating-point comparison
- Both billing and cost queries use same filters for consistency

