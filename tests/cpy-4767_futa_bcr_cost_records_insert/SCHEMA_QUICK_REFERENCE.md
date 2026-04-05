# CPY-4767 Schema Quick Reference Card

## Essential JOIN Patterns

### 🔑 Accessing Eor_Id (EOR Company)
```sql
FROM CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
-- Access: ig.Eor_Id (1=CAPS, 3=PAI)
```

### 📅 Accessing Invoice Date
```sql
FROM CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
-- Access: ig.Pay_Date (the invoice date)
```

### 👤 Accessing Employee Information
```sql
FROM CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Eo_Eor_Employee e ON e.Eor_Employee_Id = ps.Eor_Employee_Id
INNER JOIN CapsPay.Eo_Eor_Employee_Master em ON em.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
-- Access: e.Resident_State, em.First_Name, em.Last_Name, em.SSN
```

### 🔗 Linking Cost and Billing Records
```sql
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax
  ON btax.Timecard_Header_Id = cost.Timecard_Header_Id
  AND btax.Tax_Type_Id = cost.Tax_Type_Id
-- NO Billing_Record_Id column exists!
```

### 💰 Complete Cost Record Query
```sql
SELECT
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    ig.Client_Id,
    ig.Pay_Date AS Invoice_Date,
    cost.State,
    cost.Amount_Calculated_On,
    cost.Amount AS Tax_Amount,
    cost.Taxable_Amount
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.State IN ('CA', 'CT', 'NY')
  AND ig.Eor_Id = 1  -- CAPS
  AND YEAR(ig.Pay_Date) = 2026
  AND cost.Is_Deleted = 0
```

### 📊 Billing Pool Query
```sql
SELECT
    bp.Billing_Pool_Id,
    bp.Billing_Pool_Name,
    COUNT(DISTINCT ig.Client_Id) AS ClientCount
FROM CapsPay.Cl_Client_Billing_Pool bp
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Billing_Pool_Id = bp.Billing_Pool_Id
WHERE bp.Is_Deleted = 0
GROUP BY bp.Billing_Pool_Id, bp.Billing_Pool_Name
```

## Column Name Reference

### Ps_Eor_Tax (Cost Table)
| Concept | Column Name | Notes |
|---------|-------------|-------|
| Primary Key | `Eor_Tax_Id` | NOT Cost_Id |
| State | `State` | NOT State_Code |
| Subject Wages | `Amount_Calculated_On` | NOT Cost_Calculated_On |
| Tax Amount | `Amount` | NOT Tax_Amount |
| Taxable Wages | `Taxable_Amount` | NOT Taxable_Gross |
| Tax Rate | `Tax_Rate` | Stored as decimal (e.g., 3.7 for 3.7%) |

### Tc_Timecard_Billing_Tax (Billing Table)
| Concept | Column Name | Notes |
|---------|-------------|-------|
| Primary Key | `Timecard_Billing_Tax_Id` | |
| State | `Work_State` | Different from cost! |
| Subject Wages | `Amount_Billed_On` | |
| Tax Amount | `Amount` | |
| Taxable Wages | `Taxable_Amount` | |
| Creation Time | `Created_On` | Used for chronological ordering |

### Pr_Invoice_Group (Invoice/EOR/Client)
| Concept | Column Name | Notes |
|---------|-------------|-------|
| EOR ID | `Eor_Id` | 1=CAPS, 3=PAI |
| Client ID | `Client_Id` | |
| Invoice Date | `Pay_Date` | The invoice date! |
| Accounting Flag | `Is_Sent_To_Accounting` | Must be 1 |
| Billing Pool | `Billing_Pool_Id` | For pool grouping |

### Ps_Pay_Sheet (Pay Period)
| Concept | Column Name | Notes |
|---------|-------------|-------|
| Employee ID | `Eor_Employee_Id` | Key for employee |
| Invoice Group Link | `Invoice_Group_Id` | Links to Pr_Invoice_Group |
| Pay Period | `Pay_Year_Month` | YYYYMM format |
| Pay Year | `Pay_Year` | Calendar year |

## Table Hierarchy

```
┌─────────────────────────────────────────────────────────────────┐
│                     Pr_Invoice_Group                            │
│  Eor_Id | Client_Id | Pay_Date | Billing_Pool_Id               │
└──────────────────────┬──────────────────────────────────────────┘
                       │
                       │ Invoice_Group_Id
                       │
┌──────────────────────▼──────────────────────────────────────────┐
│                     Ps_Pay_Sheet                                │
│  Eor_Employee_Id | Pay_Year_Month | Pay_Year                    │
└──────────────────────┬──────────────────────────────────────────┘
                       │
                       │ Pay_Sheet_Id
                       │
┌──────────────────────▼──────────────────────────────────────────┐
│                   Tc_Timecard_Header                            │
│  Timecard_Header_Id | Timecard_Header_Adjusted_From_Id         │
└────────────┬────────────────────┬───────────────────────────────┘
             │                    │
             │ Timecard_Header_Id │ Timecard_Header_Id
             │                    │
┌────────────▼──────────┐  ┌──────▼────────────────────────────┐
│ Tc_Timecard_Billing   │  │     Ps_Eor_Tax                    │
│      _Tax              │  │     (Cost Records)                │
│  (Billing Records)     │  │                                   │
│  Work_State            │  │  State                            │
│  Amount_Billed_On      │  │  Amount_Calculated_On             │
│  Created_On            │  │  Amount                           │
└────────────────────────┘  └───────────────────────────────────┘
```

## Common Query Patterns

### YTD Calculation for Employee + EOR
```sql
SELECT ISNULL(SUM(cost.Amount_Calculated_On), 0) AS YTD
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE ps.Eor_Employee_Id = @EmployeeId
  AND ig.Eor_Id = @EorId
  AND cost.Tax_Type_Id = 13341
  AND cost.State = 'CA'
  AND YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = 2026
  AND cost.Is_Deleted = 0
```

### Find Missing Cost Records
```sql
SELECT COUNT(*) AS MissingCount
FROM CapsPay.Tc_Timecard_Billing_Tax btax
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
WHERE btax.Tax_Type_Id = 13341
  AND btax.Work_State IN ('CA', 'CT', 'NY')
  AND ps.Pay_Year = 2026
  AND btax.Is_Deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM CapsPay.Ps_Eor_Tax cost
    WHERE cost.Timecard_Header_Id = btax.Timecard_Header_Id
      AND cost.Tax_Type_Id = btax.Tax_Type_Id
      AND cost.Is_Deleted = 0
  )
```

### Employee with Multiple Clients
```sql
SELECT
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    COUNT(DISTINCT ig.Client_Id) AS ClientCount,
    SUM(cost.Amount_Calculated_On) AS Total_Cost
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
GROUP BY ps.Eor_Employee_Id, ig.Eor_Id
HAVING COUNT(DISTINCT ig.Client_Id) > 1
```

## ⚠️ Common Mistakes to Avoid

### ❌ DON'T DO THIS:
```sql
-- WRONG: Eor_Id doesn't exist here
SELECT ps.Eor_Id FROM CapsPay.Ps_Pay_Sheet ps

-- WRONG: Invoice_Date doesn't exist here
SELECT cost.Invoice_Date FROM CapsPay.Ps_Eor_Tax cost

-- WRONG: Column doesn't exist
SELECT cost.Billing_Record_Id FROM CapsPay.Ps_Eor_Tax cost

-- WRONG: Table doesn't exist
FROM CapsPay.Employee

-- WRONG: Table doesn't exist
FROM CapsPay.Billing_Pool

-- WRONG: PAI is Eor_Id 3, not 2
WHERE Eor_Id = 2  -- PAI
```

### ✅ DO THIS INSTEAD:
```sql
-- CORRECT: Get Eor_Id from Pr_Invoice_Group
SELECT ig.Eor_Id 
FROM CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id

-- CORRECT: Get invoice date from Pr_Invoice_Group
SELECT ig.Pay_Date
FROM CapsPay.Ps_Pay_Sheet ps
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id

-- CORRECT: Link via Timecard_Header_Id + Tax_Type_Id
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax
  ON btax.Timecard_Header_Id = cost.Timecard_Header_Id
  AND btax.Tax_Type_Id = cost.Tax_Type_Id

-- CORRECT: Employee tables
FROM CapsPay.Eo_Eor_Employee e
INNER JOIN CapsPay.Eo_Eor_Employee_Master em 
  ON em.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id

-- CORRECT: Billing pool table
FROM CapsPay.Cl_Client_Billing_Pool bp

-- CORRECT: PAI is Eor_Id 3
WHERE ig.Eor_Id = 3  -- PAI
```

## Key Constants

| Constant | Value | Notes |
|----------|-------|-------|
| CAPS Eor_Id | 1 | NEW CAPS, LLC |
| PAI Eor_Id | 3 | NEW PAYROLL ASSOCIATES, LLC |
| Tax Type ID | 13341 | FUTA BCR / Supplemental BCR |
| Wage Cap | $7,000.00 | Per calendar year |
| CA Rate 2025 | 3.7% | Until Dec 16, 2025 |
| CA Rate 2026 | 3.8% | Effective Jan 1, 2026 |
| Updated By | 10347 | System user for SP execution |

---

**Print this page for quick reference when writing queries!**

