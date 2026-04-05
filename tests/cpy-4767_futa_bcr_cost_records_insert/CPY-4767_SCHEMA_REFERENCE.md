# CPY-4767 Schema Reference - Correct Column Names

**Date:** April 5, 2026  
**Source:** `CapsPay.usp_insert_cost_records_based_on_billing.sql`  
**Purpose:** Reference for correct column names in test queries

---

## Table: CapsPay.Ps_Eor_Tax (Cost Table)

### Actual Columns (From Stored Procedure INSERT statement):
```sql
Timecard_Header_Id          BIGINT       -- Links to Tc_Timecard_Header
Tax_Type_Id                 INT          -- Links to Pr_Tax_Type  
State_W4_Effective_Date     DATE/DATETIME (nullable)
Is_Employee_Tax             BIT
Is_Supplemental_Pay         BIT
Is_Pending                  BIT
Country                     VARCHAR(50)
State                       VARCHAR(50)   -- ⚠️ NOT "State_Code"
Amount                      DECIMAL(18,2) -- ⚠️ NOT "Tax_Amount"
Amount_Calculated_On        DECIMAL(18,2) -- ⚠️ NOT "Cost_Calculated_On"
Taxable_Amount              DECIMAL(18,2) -- ⚠️ NOT "Taxable_Gross"
Tax_Rate                    DECIMAL(18,6)
Geocode                     VARCHAR(50)
Pay_Year_Month              INT          -- Format: YYYYMM
Orig_Pay_Year_Month         INT (nullable)
Tax_Type                    VARCHAR(100)
Is_Deleted                  BIT
Update_Count                INT
Created_On                  DATETIME
Updated_On                  DATETIME
Updated_By                  INT
Timecard_Header_Void_Id     BIGINT (nullable)
Is_Courtesy_Tax             BIT
Is_Tax_Relief               BIT
```

### Primary Key:
```sql
Eor_Tax_Id   INT IDENTITY(1,1)  -- Auto-increment primary key
```

### Important Notes:
- ❌ NO `Billing_Record_Id` column
- ❌ NO `Cost_Id` column (primary key is `Eor_Tax_Id`)
- ❌ NO `Employee_Id` column directly (must join through Tc_Timecard_Header → Ps_Pay_Sheet)
- ❌ NO `Invoice_Date` column (use Pay_Year_Month or join to invoice)

---

## Table: CapsPay.Tc_Timecard_Billing_Tax (Billing Table)

### Actual Columns (From Stored Procedure SELECT statement):
```sql
Timecard_Billing_Tax_Id    BIGINT (primary key)
Timecard_Header_Id         BIGINT       -- Links to Tc_Timecard_Header
Tax_Type_Id                INT          -- Links to Pr_Tax_Type
Work_State                 VARCHAR(50)  -- ⚠️ NOT "State" or "State_Code"
Amount                     DECIMAL(18,2) -- Tax amount calculated
Amount_Billed_On           DECIMAL(18,2) -- ⚠️ Subject wages - NOT "Subject_Wages"
Taxable_Amount             DECIMAL(18,2) -- Taxable gross wages
Tax_Rate                   DECIMAL(18,6)
Created_On                 DATETIME     -- ⚠️ Use for chronological ordering
Is_Deleted                 BIT
... (other audit fields)
```

---

## Join Relationships

### To Get Employee_Id:
```sql
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
-- Now you have access to: ps.Eor_Employee_Id, ps.Eor_Id
```

### To Get EOR Information:
```sql
INNER JOIN CapsPay.Aa_Eor eor 
    ON eor.eor_id = ps.Eor_Id
-- Now you have: eor.corp_code, eor.corp_name
```

### To Get Invoice/Client Information:
```sql
INNER JOIN CapsPay.Pr_Invoice_Group ig 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
-- Now you have: ig.Client_Id, ig.Invoice_Date (if column exists)
```

### To Match Billing to Cost:
```sql
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax
    ON cost.Timecard_Header_Id = btax.Timecard_Header_Id
    AND cost.Tax_Type_Id = btax.Tax_Type_Id
-- ⚠️ NOT via Billing_Record_Id (doesn't exist)
```

---

## Correct Query Patterns

### Pattern 1: Get Cost Records with Employee Info
```sql
SELECT 
    cost.Ps_Eor_Tax_Id,
    cost.Timecard_Header_Id,
    cost.Tax_Type_Id,
    cost.State,
    cost.Amount,
    cost.Amount_Calculated_On,
    cost.Taxable_Amount,
    cost.Tax_Rate,
    cost.Pay_Year_Month,
    ps.Eor_Employee_Id,
    ig.Eor_Id
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN capspay.pr_invoice_group ig 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
  AND ps.Eor_Employee_Id = @employee_id;
```

### Pattern 2: Get YTD Subject Wages
```sql
SELECT ISNULL(SUM(cost.Amount_Calculated_On), 0) AS YTD_Subject_Wages
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
WHERE ps.Eor_Employee_Id = @employee_id
  AND ps.Eor_Id = @eor_id
  AND cost.Tax_Type_Id = 13341
  AND cost.State = @state
  AND YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = @year
  AND cost.Is_Deleted = 0;
```

### Pattern 3: Match Billing to Cost
```sql
SELECT 
    cost.Ps_Eor_Tax_Id,
    cost.Amount,
    cost.Amount_Calculated_On,
    btax.Timecard_Billing_Tax_Id,
    btax.Amount AS Billing_Amount,
    btax.Amount_Billed_On AS Billing_Subject_Wages
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax
    ON cost.Timecard_Header_Id = btax.Timecard_Header_Id
    AND cost.Tax_Type_Id = btax.Tax_Type_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
  AND btax.Is_Deleted = 0;
```

### Pattern 4: Find Employees At Cap
```sql
SELECT 
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    cost.State,
    YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) AS Year,
    SUM(cost.Amount_Calculated_On) AS Total_Subject_Wages
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN capspay.pr_invoice_group ig 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.State IN ('CA', 'CT', 'NY')
  AND cost.Is_Deleted = 0
GROUP BY ps.Eor_Employee_Id, ps.Eor_Id, cost.State, 
         YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE))
HAVING SUM(cost.Amount_Calculated_On) = 7000;
```

---

## Column Name Mapping Reference

Use this as a quick reference when fixing queries:

| Old (Incorrect) | New (Correct) | Table |
|-----------------|---------------|-------|
| Cost_Id | Eor_Tax_Id | Ps_Eor_Tax |
| Employee_Id | Eor_Employee_Id | Ps_Pay_Sheet (via join) |
| Cost_Calculated_On | Amount_Calculated_On | Ps_Eor_Tax |
| Tax_Amount | Amount | Ps_Eor_Tax |
| Taxable_Gross | Taxable_Amount | Ps_Eor_Tax |
| State_Code | State | Ps_Eor_Tax |
| State_Code | Work_State | Tc_Timecard_Billing_Tax |
| Subject_Wages | Amount_Billed_On | Tc_Timecard_Billing_Tax |
| Billing_Id | Timecard_Billing_Tax_Id | Tc_Timecard_Billing_Tax |
| Billing_Record_Id | (Remove - use Timecard_Header_Id + Tax_Type_Id) | N/A |
| Invoice_Date | Pay_Year_Month or join to get date | Ps_Eor_Tax |

---

## Test vs Actual Schema Comparison

### Test File Assumes:
```sql
CapsPay.Ps_Eor_Tax (
    Cost_Id,                    -- ❌ Wrong
    Billing_Record_Id,          -- ❌ Doesn't exist
    Employee_Id,                -- ❌ Wrong
    Cost_Calculated_On,         -- ❌ Wrong
    Tax_Amount,                 -- ❌ Wrong
    Taxable_Gross,              -- ❌ Wrong
    State_Code,                 -- ❌ Wrong
    Invoice_Date                -- ❌ Doesn't exist
)
```

### Actual Schema:
```sql
CapsPay.Ps_Eor_Tax (
    Eor_Tax_Id,                 -- ✅ Primary key
    Timecard_Header_Id,         -- ✅ Link to timecard
    Tax_Type_Id,                -- ✅ Link to tax type
    State,                      -- ✅ State code
    Amount,                     -- ✅ Tax amount
    Amount_Calculated_On,       -- ✅ Subject wages (capped)
    Taxable_Amount,             -- ✅ Taxable gross
    Pay_Year_Month,             -- ✅ Pay period
    Updated_By                  -- ✅ User ID (10347)
)
-- Plus: Get Eor_Employee_Id from Ps_Pay_Sheet via join
```

---

**Status:** Schema mismatches identified  
**Action Required:** Fix all test queries  
**Alternative:** Use manual SQL testing (already correct)

