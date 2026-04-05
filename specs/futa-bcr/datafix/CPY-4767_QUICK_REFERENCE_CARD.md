# CPY-4767 Quick Reference Card
## FUTA BCR Cost Records Insert

**Last Updated:** April 5, 2026

---

## Critical Parameters

### Tax Type ID
**Value:** `13341`  
**Name:** Supplemental BCR / FUTA BCR  
**States:** CA, CT, NY  
**Years:** 2025, 2026

### EOR IDs
| EOR | ID | Corp Code | Corp Name | Processing Rule |
|-----|----|-----------|-----------|-----------------|
| CAPS | 1 | CAPS | NEW CAPS, LLC | Work State (except CA residents → all wages) |
| PAI | 3 | PAI | NEW PAYROLL ASSOCIATES, LLC | Resident State |

**Reference Table:** `CapsPay.Aa_Eor`

**Important:** PAI is EOR_ID 3, not 2.

### Wage Cap
**Amount:** $7,000.00  
**Scope:** Per EOR + Per Employee + Per Tax Type  
**Period:** Calendar Year

### Processing Order
1. `eor_id`
2. `eor_employee_id`
3. `timecard_header_id`
4. `bill_record_created_on` (`Tc_Timecard_Billing_Tax.Created_On`)

---

## Stored Procedure

### Name
`CapsPay.usp_insert_cost_records_based_on_billing`

### Environment Configuration

| Environment | Server | Database |
|-------------|--------|----------|
| **DEV** | cpas-db-dev1.dev.aws.castandcrew.com | Caps_Pay_Payroll_Dev_Redesign |
| **TEST** | cpas-db-qa1.dev.aws.castandcrew.com | Caps_Pay_Payroll_Test |
| **STAGE** | [TBD] | [TBD] |
| **PRODUCTION** | [TBD] | [TBD] |

---

## Parameters
```sql
@P_Eor_Id           TINYINT         -- 1=CAPS, 3=PAI
@P_Tax_Type_Id      INT             -- 13341
@P_Pay_Year         INT             -- 2025 or 2026
@P_Wage_Limit       DECIMAL(18,2)   -- 7000.00
@P_Updated_By       INT             -- 10347 (user/system ID)
@P_Execute_Insert   BIT = 0         -- 0=Preview, 1=Execute
```

---

## Quick Execute Commands

### Preview Mode (Safe)
```sql
-- CA 2025 - CAPS EOR
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;  -- Preview mode

-- CA 2026 - CAPS EOR
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;  -- Preview mode

-- CA 2025 - PAI EOR
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,  -- PAI
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;  -- Preview mode
```

### Execute Mode (Inserts Data)
```sql
-- CA 2025 - CAPS EOR (with insert)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1;  -- Execute mode

-- CA 2025 - PAI EOR (with insert)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,  -- PAI
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1;  -- Execute mode
```

---

## Tax Rates Quick Reference

### 2025
| State | Initial Rate (May 28) | Eliminated (Dec 16) |
|-------|---------------------|-------------------|
| CA | 3.7% (0.037000) | 0.0% (0.000000) |
| NY | 1.1% (0.011000) | 0.0% (0.000000) |
| CT | 0.8% (0.008000) | 0.0% (0.000000) |

### 2026
| State | Rate (Jan 1) |
|-------|-------------|
| CA | 3.8% (0.038000) |
| NY | N/A |
| CT | N/A |

---

## Test Execution

### Quick Test Commands
```powershell
# Navigate to test folder
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

# Smoke tests (30 seconds)
robot --include smoke futa_bcr_cost_records_tests.robot

# Preview mode tests (2 minutes)
robot --include preview_mode futa_bcr_cost_records_tests.robot

# Critical tests (5 minutes)
robot --include critical futa_bcr_cost_records_tests.robot

# Full suite (20 minutes)
robot --outputdir test_results futa_bcr_cost_records_tests.robot
```

---

## Key Tables

### Source (Billing)
**Table:** `CapsPay.Tc_Timecard_Billing_Tax`  
**Key Fields:**
- `Timecard_Header_Id` - Links to timecard
- `Tax_Type_Id` - Must be 13341
- `Created_On` - **Used for chronological ordering**
- `Amount_Billed_On` - Subject wages
- `Amount` - Tax amount

### Target (Cost)
**Table:** `CapsPay.Ps_Eor_Tax`  
**Key Fields:**
- `Timecard_Header_Id` - Links back to billing
- `Tax_Type_Id` - Must be 13341
- `Amount_Calculated_On` - Cost subject wages (capped at $7,000)
- `Amount` - Cost tax amount
- `State` - CA, CT, or NY

---

## Three Scenarios

### Scenario 1: YTD < $7,000
**Cost Record:**
- Amount_Calculated_On = Amount_Billed_On (from billing)
- Amount = Tax amount (from billing)
- Uses billing values

### Scenario 2: YTD = $7,000 (Capped)
**Cost Record:**
- Amount_Calculated_On = $0
- Amount = $0
- Employee fully capped

### Scenario 3: Caps on Current Timecard
**Cost Record:**
- Amount_Calculated_On = ($7,000 - Prior YTD)
- Amount = Amount_Calculated_On × Tax_Rate
- Partial amount to reach $7,000

---

## Data Validation Queries

### Check for Missing Cost Records
```sql
SELECT COUNT(*)
FROM CapsPay.Tc_Timecard_Billing_Tax btax
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE btax.Is_Deleted = 0
  AND btax.Tax_Type_Id = 13341
  AND ps.Pay_Year IN (2025, 2026)
  AND NOT EXISTS (
      SELECT 1 FROM CapsPay.Ps_Eor_Tax cost
      WHERE cost.Timecard_Header_Id = btax.Timecard_Header_Id
        AND cost.Tax_Type_Id = 13341
        AND cost.Is_Deleted = 0
  );
```

### Verify No Employee Exceeds Cap
```sql
SELECT
    ps.Eor_Id,
    ps.Eor_Employee_Id,
    cost.State,
    YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) AS Year,
    SUM(cost.Amount_Calculated_On) AS Total_Cost_Subject_Wages
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE cost.Is_Deleted = 0
  AND cost.Tax_Type_Id = 13341
GROUP BY ps.Eor_Id, ps.Eor_Employee_Id, cost.State, YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE))
HAVING SUM(cost.Amount_Calculated_On) > 7000;  -- Should return 0 rows
```

---

## Common Issues & Solutions

### Issue: "Tax Type ID not found"
**Solution:**
```sql
-- Verify tax type exists
SELECT * FROM CapsPay.Pr_Tax_Type WHERE Tax_Type_Id = 13341;
```

### Issue: "No records returned in preview"
**Cause:** May have already been processed  
**Solution:**
```sql
-- Check existing cost records
SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax 
WHERE Tax_Type_Id = 13341 AND Is_Deleted = 0;
```

### Issue: "Wrong processing order"
**Cause:** Using invoice_date instead of Created_On  
**Solution:** Always use `Tc_Timecard_Billing_Tax.Created_On` for ordering

---

## File Locations

### Specification
`D:\newcaps\specs\futa-bcr\CPY-4767_futa-bcr_cost_records_insert_spec.md`

### Implementation
`D:\newcaps\CapsPayDB\Stored Procedures\CapsPay.usp_insert_cost_records_based_on_billing.sql`

### Tests
`D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\`

---

**Print this card for quick reference during development and testing!**

**Ticket:** CPY-4767  
**Version:** 2.0  
**Status:** Production Ready ✅

