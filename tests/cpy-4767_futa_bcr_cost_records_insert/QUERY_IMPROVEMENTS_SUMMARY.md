# CPY-4767 Manual Query Analysis - Improvements Summary

## Date: April 13, 2026

## Overview
The CPY-4767 Manual Query Results Analysis SQL file has been completely refactored to be parameterized, well-documented, and to provide categorized output with progress tracking.

## Key Improvements

### 1. **Parameterization**
The query now uses parameters that can be easily modified at the top of the script:

```sql
DECLARE @PayYear INT = 2026;                    -- Year to analyze
DECLARE @TaxTypeId INT = 13341;                 -- FUTA Tax Type ID
DECLARE @AmountThreshold DECIMAL(18,2) = 0.1;   -- Threshold for amount discrepancies
DECLARE @WageCap DECIMAL(18,2) = 7000.00;       -- FUTA wage cap per employee per year
```

**Benefits:**
- Easy to run for different years
- Can adjust tax type ID without modifying multiple locations
- Configurable threshold for significance filtering
- Configurable wage cap (important for FUTA compliance)

### 2. **Comprehensive Documentation**

#### Header Documentation
- Clear purpose statement
- Author and date information
- Structured with section dividers

#### Inline Comments
- Each major section clearly labeled with separator lines
- Descriptive category names
- Purpose explanation for each analysis query

### 3. **Progress Tracking with PRINT Statements**

The query now provides real-time feedback during execution:

```
================================================================================
CPY-4767: FUTA BCR Cost Records Analysis
================================================================================
Parameters:
  Pay Year: 2026
  Tax Type ID: 13341 (FUTA)
  Amount Threshold: $0.10
  Wage Cap: $7000.00
  Execution Time: 2026-04-13 10:30:45
================================================================================

STEP 1: Extracting billing tax records from Tc_Timecard_Billing_Tax...
  Billing records extracted: 1,234

STEP 2: Extracting cost tax records from Ps_Eor_Tax...
  Cost records extracted: 1,189

STEP 3: Creating helper tables for analysis...
  Distinct billing employees: 156
  Distinct billing timecards: 987

CATEGORY 1: Checking for employees in billing but missing in cost...
  Employees missing in cost: 5

[etc...]
```

### 4. **Categorized Output Results**

All discrepancies are now categorized and combined into a single result set:

#### Category Breakdown

| Category | Description |
|----------|-------------|
| **MISSING_EMPLOYEE_IN_COST** | Employees with billing records but no corresponding cost records |
| **MISSING_TIMECARD_IN_COST** | Timecards with billing records but no corresponding cost records |
| **BILLING_AMOUNT_LESS_THAN_COST** | Billing amount is less than cost amount (timecard level) |
| **BILLED_ON_LESS_THAN_CALCULATED_ON** | Amount_Billed_On is less than Amount_Calculated_On |
| **BILLING_TAXABLE_LESS_THAN_COST** | Billing taxable amount is less than cost taxable amount |
| **BILLING_AMOUNT_LESS_THAN_COST_BY_STATE** | Billing amount less than cost amount (grouped by state) |
| **BILLED_ON_LESS_THAN_CALCULATED_ON_BY_STATE** | Amount_Billed_On less than Amount_Calculated_On (by state) |
| **BILLING_TAXABLE_LESS_THAN_COST_BY_STATE** | Billing taxable less than cost taxable (by state) |
| **COST_AMOUNT_EXCEEDS_WAGE_CAP** | Total Amount_Calculated_On exceeds FUTA wage cap per employee |

#### Output Columns

Each result row includes:
- `Category` - Type of discrepancy
- `Eor_Employee_Id` - Employee identifier
- `Eor_Id` - EOR identifier
- `Timecard_Header_Id` - Timecard identifier (if applicable)
- `Amount_Billed_On` - Billing base amount
- `Billing_Amount` - Calculated billing amount
- `Taxable_Amount` - Billing taxable amount
- `Amount_Calculated_On` - Cost base amount
- `Cost_Amount` - Calculated cost amount
- `Cost_Taxable_Amount` - Cost taxable amount
- `Description` - Human-readable description of the discrepancy

### 5. **State-Aware Analysis**

Categories 6-8 include state-specific analysis:
- Uses appropriate tax state determination logic (Work_State for Eor_Id=1, otherwise COALESCE logic)
- Includes state information in the description
- Ensures state matching between billing and cost records

### 6. **Consolidated Final Output**

All category results are combined using UNION ALL into a single result set:
- Ordered by Category, Eor_Id, Eor_Employee_Id, and Timecard_Header_Id
- Easy to export and analyze
- Can be filtered by category in reporting tools

### 7. **Proper Cleanup**

All temporary tables are dropped at the end:
- Global temp tables (##billing, ##cost, etc.)
- Local temp tables (#results_category1 through #results_category8)

## Usage

### Running the Query

1. **Modify Parameters** (if needed):
   ```sql
   DECLARE @PayYear INT = 2026;                    -- Change to desired year
   DECLARE @TaxTypeId INT = 13341;                 -- Change if analyzing different tax type
   DECLARE @AmountThreshold DECIMAL(18,2) = 0.1;   -- Adjust significance threshold
   DECLARE @WageCap DECIMAL(18,2) = 7000.00;       -- FUTA wage cap (typically $7,000)
   ```

2. **Execute the entire script** in SQL Server Management Studio or your preferred SQL client

3. **Monitor progress** through the PRINT statements in the Messages tab

4. **Review results** in the Results tab - a single result set with all discrepancies categorized

### Filtering Results

To see specific categories:
```sql
-- Add WHERE clause to final SELECT
WHERE Category = 'MISSING_TIMECARD_IN_COST'
```

To see only significant discrepancies:
```sql
-- Already filtered by @AmountThreshold where applicable
-- Can add additional filters as needed
```

## Benefits

1. **Maintainability**: Easy to update parameters without searching through code
2. **Transparency**: Clear progress indicators show what's happening
3. **Completeness**: All discrepancy types in one place
4. **Flexibility**: Can easily filter/sort by category
5. **Auditability**: Descriptions provide context for each discrepancy
6. **Performance**: Uses CTEs for efficient query execution
7. **Debugging**: PRINT statements help identify where issues occur

## File Location
`d:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\CPY-4767-Manual Query Results Analysis.sql`

## Related Documentation
- CPY-4767 Specification Compliance Review
- FUTA BCR Test Suite Documentation
- TC012 Implementation Documentation

