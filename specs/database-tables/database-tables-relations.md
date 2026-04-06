# CapsPay Database Tables - Structure and Relations

## Table Overview

This document describes the key tables in the CapsPay database system, their structure, relationships, and usage in the FUTA BCR tax calculation process.

---

## 1. CapsPay.Eo_Eor_Employee_Master

**Purpose:** Master table containing core employee information across all EORs (Employer of Record).

### Key Columns:
- `Eor_Employee_Master_Id` (PK) - Unique identifier for employee master record
- `First_Name` - Employee's first name
- `Last_Name` - Employee's last name
- `SSN` - Social Security Number
- `Is_Deleted` - Soft delete flag (0 = active, 1 = deleted)

### Relationships:
- **One-to-Many** with `Eo_Eor_Employee` (via `Eor_Employee_Master_Id`)

### Usage in FUTA BCR:
- Used to get employee name information
- Joined through `Eo_Eor_Employee` table
- Example: `CONCAT(em.First_Name, ' ', em.Last_Name) AS Employee_Name`

---

## 2. CapsPay.Eo_Eor_Employee

**Purpose:** EOR-specific employee records. Links master employee data to specific Employer of Record contexts.

### Key Columns:
- `Eor_Employee_Id` (PK)
- `Eor_Employee_Master_Id` (FK)
- `Eor_Id` (FK) - Employer of Record (1=CAPS, 2=PAI, 3=PAI_ALT)
- `Is_Deleted`

### Relationships:
- **Many-to-One** with `Eo_Eor_Employee_Master`
- **One-to-Many** with `Ps_Pay_Sheet`

### Usage in FUTA BCR:
- Critical for determining which EOR rules apply
- CAPS (Eor_Id=1): Uses work state for non-CA residents
- PAI (Eor_Id=2,3): Uses resident state for all

---

## 3. CapsPay.Ps_Pay_Sheet

**Purpose:** Core payroll document linking employees to invoice groups and timecards.

### Key Columns:
- `Pay_Sheet_Id` (PK)
- `Invoice_Group_Id` (FK)
- `Eor_Employee_Id` (FK)
- `Eor_Employee_Address_Res_Id` (FK)
- `Pay_Year`
- `Is_Deleted`

### Relationships:
- **Many-to-One** with `Pr_Invoice_Group`
- **Many-to-One** with `Eo_Eor_Employee`
- **One-to-Many** with `Tc_Timecard_Header`

### Usage in FUTA BCR:
- Central hub connecting employees, invoices, and timecards
- Provides resident address link for state determination

---

## 4. CapsPay.Pr_Invoice_Group

**Purpose:** Groups invoices/payments by client, EOR, and billing cycle.

### Key Columns:
- `Invoice_Group_Id` (PK)
- `Client_Id` (FK)
- `Eor_Id` (FK)
- `Pay_Date` - Critical for chronological processing
- `Is_Deleted`

### Relationships:
- **One-to-Many** with `Ps_Pay_Sheet`

### Usage in FUTA BCR:
- Most selective filter for query optimization (start here)
- Pay_Date used for YTD ordering
- Eor_Id determines tax calculation rules

---

## 5. CapsPay.Tc_Timecard_Header

**Purpose:** Header record for individual timecards.

### Key Columns:
- `Timecard_Header_Id` (PK)
- `Pay_Sheet_Id` (FK)
- `Is_Deleted`

### Relationships:
- **Many-to-One** with `Ps_Pay_Sheet`
- **One-to-Many** with `Tc_Timecard_Day`
- **One-to-Many** with `Tc_Timecard_Gross`
- **One-to-Many** with `Ps_Eor_Tax`

### Usage in FUTA BCR:
- Bridge between pay sheets and tax records

---

## 6. CapsPay.Tc_Timecard_Gross

**Purpose:** Stores gross earnings breakdown by earning code.

### Key Columns:
- `Timecard_Gross_Id` (PK)
- `Timecard_Header_Id` (FK)
- `Earning_Code_Id` (FK)
- `Amount`
- `Hours`
- `Is_Deleted`

### Usage in FUTA BCR:
- Source data for subject wage calculations

---

## 7. CapsPay.Tc_Timecard_Day

**Purpose:** Daily breakdown of timecard information.

### Key Columns:
- `Timecard_Day_Id` (PK)
- `Timecard_Header_Id` (FK)
- `Work_Date`
- `Project_Location_Id` (FK)
- `Hours`
- `Is_Deleted`

### Relationships:
- **Many-to-One** with `Tc_Timecard_Header`
- **Many-to-One** with `Cl_Project_Location`

### Usage in FUTA BCR:
- Provides work location for work state determination

---

## 8. CapsPay.Cl_Project_Location

**Purpose:** Project location information including geocoded work state.

### Key Columns:
- `Project_Location_Id` (PK)
- `Project_Id` (FK)
- `Work_State` - Geocoded state where work performed
- `Address`, `City`, `State`, `Zip`
- `Is_Deleted`

### Usage in FUTA BCR:
- Critical for work state determination
- CAPS EOR: Primary state for non-CA residents

---

## 9. CapsPay.Pa_Batch

**Purpose:** Batch processing control for payroll operations.

### Key Columns:
- `Batch_Id` (PK)
- `Batch_Type`
- `Status`
- `Created_Date`
- `Processed_Date`
- `Is_Deleted`

### Usage in FUTA BCR:
- Tracks FUTA BCR tax calculation batch runs
- Used for audit trail and reprocessing

---

## 10. CapsPay.Ps_Eor_Tax

**Purpose:** Cost-side tax records. Stores calculated tax amounts for each timecard.

### Key Columns:
- `Ps_Eor_Tax_Id` (PK)
- `Timecard_Header_Id` (FK)
- `Tax_Type_Id` (FK) - 13341 = FUTA BCR
- `State` - State for which tax is calculated
- `Amount_Calculated_On` - Subject wages amount
- `Amount` - Calculated tax amount
- `Tax_Rate`
- `Pay_Year_Month` - Period (YYYYMM format)
- `Created_On` - **CRITICAL for YTD ordering**
- `Is_Deleted`

### Relationships:
- **Many-to-One** with `Tc_Timecard_Header`
- **Many-to-One** with `Pr_Tax_Type`

### Usage in FUTA BCR:
- **PRIMARY TABLE** for cost tax records
- Tax_Type_Id = 13341 for FUTA BCR Supplemental
- State determination:
  - CAPS: Work state OR CA (for CA residents)
  - PAI: Resident state always
- Amount_Calculated_On tracks toward $7000 cap
- **Created_On timestamp ensures correct chronological YTD calculations**
- Cap: SUM(Amount_Calculated_On) per employee+EOR+state+year <= $7000
- After cap: Amount_Calculated_On = 0

**IMPORTANT:** YTD calculations MUST use `Created_On` for ordering, NOT Pay_Date!

---

## 11. CapsPay.Pr_Tax_Type

**Purpose:** Master list of tax types in the system.

### Key Columns:
- `Tax_Type_Id` (PK)
- `Tax_Type_Code` - e.g., 'FUTA_BCR'
- `Tax_Type_Name`
- `Is_Active`
- `Is_Deleted`

### Key Tax Types:
- **13341** - FUTA BCR Supplemental

---

## Common Query Patterns

### 1. YTD Calculation (OPTIMIZED)
```sql
SELECT 
    Eor_Employee_Id,
    SUM(Amount_Calculated_On) OVER (
        PARTITION BY Eor_Employee_Id, Eor_Id, State, YEAR(Pay_Date)
        ORDER BY Created_On  -- Critical!
        ROWS UNBOUNDED PRECEDING
    ) AS Running_Total
FROM Ps_Eor_Tax
WHERE Tax_Type_Id = 13341
```

### 2. Optimized Join Order
```sql
FROM Pr_Invoice_Group ig     -- Most selective first
INNER JOIN Ps_Pay_Sheet ps
INNER JOIN Tc_Timecard_Header tch
INNER JOIN Ps_Eor_Tax cost
WHERE ig.Eor_Id = @EorId
  AND ig.Pay_Date >= '2025-01-01' 
  AND ig.Pay_Date < '2027-01-01'
```

---

## Performance Guidelines

### Date Filtering:
❌ Avoid: `YEAR(Pay_Date) = 2025`  
✅ Use: `Pay_Date >= '2025-01-01' AND Pay_Date < '2026-01-01'`

### Join Order:
1. Pr_Invoice_Group (most selective)
2. Ps_Pay_Sheet
3. Tc_Timecard_Header
4. Ps_Eor_Tax

### YTD Calculations:
- Use window functions (not correlated subqueries)
- Order by `Created_On` (not Pay_Date)

---

## Key Business Rules

### FUTA BCR:
1. **Cap:** $7000 per employee per EOR per state per year
2. **State Logic:**
   - CAPS: Work state (CA residents always CA)
   - PAI: Resident state (always)
3. **Ordering:** Use `Created_On` timestamp
4. **After Cap:** Records created with $0 Amount_Calculated_On

---

Last Updated: April 6, 2026
