# CPY-4767 Manual Query - Quick Reference Guide

## Quick Start

### 1. Modify Parameters (Optional)
```sql
DECLARE @PayYear INT = 2026;                    -- Change year if needed
DECLARE @TaxTypeId INT = 13341;                 -- FUTA Tax Type ID
DECLARE @AmountThreshold DECIMAL(18,2) = 0.1;   -- Minimum difference to report
DECLARE @WageCap DECIMAL(18,2) = 7000.00;       -- FUTA wage cap per employee
```

### 2. Run the Script
Execute the entire SQL file in your SQL client.

### 3. Monitor Progress
Watch the Messages tab for progress updates.

### 4. Review Results
Check the Results tab for the categorized discrepancies.

---

## Output Categories

### Category 1: MISSING_EMPLOYEE_IN_COST
**What it finds:** Employees with billing tax records but no corresponding cost tax records.
**Action:** Investigate why cost records weren't created for these employees.

### Category 2: MISSING_TIMECARD_IN_COST
**What it finds:** Timecards with billing tax records but no corresponding cost tax records.
**Action:** Investigate why specific timecards are missing cost records.

### Category 3: BILLING_AMOUNT_LESS_THAN_COST
**What it finds:** Cases where total billing amount < total cost amount (timecard level).
**Significance:** Only includes differences > threshold (default $0.10).
**Action:** Review why billing is lower than cost for these timecards.

### Category 4: BILLED_ON_LESS_THAN_CALCULATED_ON
**What it finds:** Cases where Amount_Billed_On < Amount_Calculated_On.
**Action:** Investigate base amount discrepancies.

### Category 5: BILLING_TAXABLE_LESS_THAN_COST
**What it finds:** Cases where billing taxable amount < cost taxable amount.
**Action:** Review taxable wage calculations.

### Category 6: BILLING_AMOUNT_LESS_THAN_COST_BY_STATE
**What it finds:** Category 3 but grouped by state with state matching.
**Significance:** Only includes differences > threshold.
**Action:** Review state-specific billing vs cost discrepancies.

### Category 7: BILLED_ON_LESS_THAN_CALCULATED_ON_BY_STATE
**What it finds:** Category 4 but grouped by state with state matching.
**Action:** Investigate state-specific base amount issues.

### Category 8: BILLING_TAXABLE_LESS_THAN_COST_BY_STATE
**What it finds:** Category 5 but grouped by state with state matching.
**Action:** Review state-specific taxable amount discrepancies.

### Category 9: COST_AMOUNT_EXCEEDS_WAGE_CAP_BY_STATE
**What it finds:** Employees where Amount_Calculated_On exceeds $7,000 in ANY SINGLE STATE.
**Significance:** FUTA cap is $7,000 PER STATE - CRITICAL validation for state-specific cap logic.
**Action:** If any violations found, state-specific cap partitioning is NOT working. This is a CRITICAL issue.
**Example:** Employee with $8K in CA (violation) even if only $2K in NY.
**Note:** This validates the core business rule: "$7,000 cap PER STATE per year"

---

## Result Columns Explained

| Column | Description |
|--------|-------------|
| **Category** | Type of discrepancy (see categories above) |
| **Eor_Employee_Id** | Employee ID |
| **Eor_Id** | Employer of Record ID |
| **Timecard_Header_Id** | Timecard ID (NULL for employee-level issues) |
| **Amount_Billed_On** | Base amount for billing calculation |
| **Billing_Amount** | Calculated billing tax amount |
| **Taxable_Amount** | Taxable wages for billing |
| **Amount_Calculated_On** | Base amount for cost calculation |
| **Cost_Amount** | Calculated cost tax amount |
| **Cost_Taxable_Amount** | Taxable wages for cost |
| **Description** | Human-readable explanation with calculated difference |

---

## Common Use Cases

### Find All Issues for a Specific Employee
After running the query, filter results:
```sql
-- Add this to the final SELECT
WHERE Eor_Employee_Id = 12345
```

### Find All Missing Cost Records
```sql
-- Add this to the final SELECT
WHERE Category IN ('MISSING_EMPLOYEE_IN_COST', 'MISSING_TIMECARD_IN_COST')
```

### Find Only Significant Amount Discrepancies
Categories 3 and 6 already filter by threshold. For others, add:
```sql
-- Add this to the final SELECT for categories 4, 5, 7, 8
WHERE Category LIKE '%AMOUNT%'
```

### Export to Excel
1. Run the query
2. Right-click on results grid
3. Select "Save Results As..."
4. Choose CSV or Excel format

---

## Troubleshooting

### No Results Returned
- Check if there are any billing records for the specified @PayYear
- Verify @TaxTypeId is correct (13341 for FUTA)
- Check if cost records exist in Ps_Eor_Tax

### Query Takes Too Long
- Ensure indexes exist on:
  - Timecard_Header_Id columns
  - Invoice_Group_Id columns
  - Tax_Type_Id columns
- Consider adding date range filter beyond just year

### Unexpected Row Counts
- Check PRINT statements in Messages tab
- Verify billing and cost extraction steps show reasonable numbers
- Review the WHERE clauses for each category

---

## Performance Tips

1. **Run during off-peak hours** - Query reads multiple large tables
2. **Use specific year** - Don't remove the year filter
3. **Archive old data** - Consider archiving if tables are very large
4. **Check execution plan** - Look for missing index warnings

---

## File Location
`d:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\CPY-4767-Manual Query Results Analysis.sql`

## Related Files
- `QUERY_IMPROVEMENTS_SUMMARY.md` - Detailed improvements documentation
- CPY-4767 specification documents

