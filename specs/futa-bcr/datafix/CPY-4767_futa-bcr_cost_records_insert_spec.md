# FUTA BCR Cost Records - CPY-4767

## Business Goal
The payroll system should have a corresponding cost (liability) record for every billing record per tax.

## Issue
For 2025 and 2026, the CAPS payroll system had 2 issues related to the Supplemental Tax for these 3 states: CA, CT and NY.

1. A Billing record for Supplemental tax was created without a related Cost record.
2. A Cost record was created for the related billing record but the Cost record was created with a $0 cost rate which then calculated and save a Cost amount of $0.

## Technical Implementation Details

### Database Tables

#### Core Tables

##### Cost Table: `CapsPay.Ps_Eor_Tax`
Stores cost (liability) tax records per timecard.

**Key Columns:**
- `Eor_Tax_Id` (PK) - Auto-increment primary key  
- `Timecard_Header_Id` - Links to Tc_Timecard_Header
- `Tax_Type_Id` - Links to Pr_Tax_Type (13341 for FUTA BCR)
- `State` - State code (CA, CT, NY) - ⚠️ NOT "State_Code"
- `Amount` - Tax amount calculated - ⚠️ NOT "Tax_Amount"
- `Amount_Calculated_On` - Subject wages (capped) - ⚠️ NOT "Cost_Calculated_On"
- `Taxable_Amount` - Taxable gross wages - ⚠️ NOT "Taxable_Gross"
- `Tax_Rate` - Tax rate applied
- `Pay_Year_Month` - Pay period (YYYYMM format)
- `Is_Deleted` - Soft delete flag
- `Updated_By` - User ID (10347)

**Important:** 
- ❌ NO `Employee_Id` column (must join to Ps_Pay_Sheet.Eor_Employee_Id)
- ❌ NO `Eor_Id` column (must join to Pr_Invoice_Group.Eor_Id)
- ❌ NO `Billing_Record_Id` column (link via Timecard_Header_Id + Tax_Type_Id)
- ❌ NO `Invoice_Date` column (use Pay_Year_Month or join to invoice)

##### Billing Table: `CapsPay.Tc_Timecard_Billing_Tax`
Stores billing tax records per timecard.

**Key Columns:**
- `Timecard_Billing_Tax_Id` (PK) - Primary key
- `Timecard_Header_Id` - Links to Tc_Timecard_Header
- `Tax_Type_Id` - Links to Pr_Tax_Type
- `Work_State` - Work state for billing - ⚠️ NOT "State" or "State_Code"
- `Amount` - Tax amount billed
- `Amount_Billed_On` - Subject wages - ⚠️ NOT "Subject_Wages"
- `Taxable_Amount` - Taxable gross wages
- `Tax_Rate` - Tax rate applied
- `Created_On` - Creation timestamp (used for chronological ordering)
- `Is_Deleted` - Soft delete flag

##### EOR Reference Table: `CapsPay.Aa_Eor`
Employer of Record configuration.

#### Supporting Tables (Used by Stored Procedure)
- **Pay Sheet:** `CapsPay.Ps_Pay_Sheet` - Links timecards to invoice groups and contains pay period information
  - Key columns: `Pay_Sheet_Id`, `Invoice_Group_Id`, `Eor_Employee_Id`, `Pay_Year_Month`, `Pay_Year`
- **Invoice Group:** `CapsPay.Pr_Invoice_Group` - Contains EOR and Client associations
  - Key columns: `Invoice_Group_Id`, `Eor_Id`, `Client_Id`, `Is_Sent_To_Accounting`, `Pay_Date` (invoice date)
  - **Critical:** This is the ONLY table that contains `Eor_Id` - must JOIN through this table to access EOR
- **Timecard Header:** `CapsPay.Tc_Timecard_Header` - Header information for timecards
  - Key columns: `Timecard_Header_Id`, `Pay_Sheet_Id`, `Timecard_Header_Adjusted_From_Id` (for voids)
- **Tax Type:** `CapsPay.Pr_Tax_Type` - Tax type definitions and configurations
  - Key columns: `Tax_Type_Id`, `Tax_Type`, `Is_Employer`, `Country`
- **Tax States:** `CapsPay.Pr_Tax_States` - State tax code mappings
  - Key columns: `State_Code`, `State_Num` (used for geocode generation)
- **Employee:** `CapsPay.Eo_Eor_Employee` - Employee records per EOR
  - Key columns: `Eor_Employee_Id`, `Eor_Employee_Master_Id`
  - Joins with: `Ps_Pay_Sheet` on `Eor_Employee_Id`
- **Employee Master:** `CapsPay.Eo_Eor_Employee_Master` - Master employee information
  - Key columns: `Eor_Employee_Master_Id`, `SSN`, `First_Name`, `Last_Name`
  - Joins with: `Eo_Eor_Employee` on `Eor_Employee_Master_Id`
- **Employee Address:** `CapsPay.Eo_Eor_Employee_Address` - Employee address information including resident state
  - Key columns: `Eor_Employee_Address_Id`, `State` (resident state), `Country` (resident country)
  - Joins with: `Ps_Pay_Sheet` on `Eor_Employee_Address_Res_Id`
  - Purpose: Identifies employee's resident state for tax calculation rules
- **Client Billing Pool:** `CapsPay.Cl_Client_Billing_Pool` - Billing pool configuration
  - Key columns: `Client_Billing_Pool_Id`, `Pool_Name`
  - Joins with: `Cl_Client` table on `Client_Billing_Pool_Id`, then to `Pr_Invoice_Group` via `Client_Id`
  - Join path: `Cl_Client_Billing_Pool` → `Cl_Client` (on `Client_Billing_Pool_Id`) → `Pr_Invoice_Group` (on `Client_Id`)

#### Table Relationships
```
Ps_Pay_Sheet
    └─ Invoice_Group_Id → Pr_Invoice_Group (contains Eor_Id, Client_Id)
    └─ Eor_Employee_Address_Res_Id → Eo_Eor_Employee_Address (contains resident State, Country)
    └─ Pay_Sheet_Id → Tc_Timecard_Header
                          └─ Timecard_Header_Id → Tc_Timecard_Billing_Tax (billing records)
                          └─ Timecard_Header_Id → Ps_Eor_Tax (cost records)
```

#### Important Schema Notes
1. **Eor_Id Location:** `Eor_Id` is in `Pr_Invoice_Group` (joined from `Aa_Eor.Eor_Id`)
2. **JOIN Path to Eor_Id:** Must always JOIN: `Ps_Pay_Sheet` → `Pr_Invoice_Group` to access `Eor_Id`
3. **Employee Identification:** Use `Ps_Pay_Sheet.Eor_Employee_Id` for employee identification
4. **Employee Details:** Join `Eo_Eor_Employee` → `Eo_Eor_Employee_Master` for employee name, SSN
5. **Employee Resident State:** Join `Ps_Pay_Sheet.Eor_Employee_Address_Res_Id` → `Eo_Eor_Employee_Address.Eor_Employee_Address_Id` to get resident `State` and `Country`
6. **Invoice Date:** Located in `Pr_Invoice_Group.Pay_Date`, not in `Ps_Eor_Tax`
7. **State Column Names:** 
   - Billing uses: `Work_State` (in `Tc_Timecard_Billing_Tax`)
   - Cost uses: `State` (in `Ps_Eor_Tax`)
8. **Billing Pool:** Use `Cl_Client_Billing_Pool` table, NOT `Billing_Pool`
9. **No Billing_Record_Id:** `Ps_Eor_Tax` does NOT contain a `Billing_Record_Id` column
   - Cost and Billing records link via `Timecard_Header_Id` + `Tax_Type_Id`

### EOR (Employer of Record) Configuration
**Query:**
```sql
SELECT eor_id, corp_code, corp_name
FROM CapsPay.Aa_Eor
WHERE is_deleted = 0
```

**Active EORs:**
| EOR_ID | Corp_Code | Corp_Name |
|--------|-----------|-----------|
| 1 | CAPS | NEW CAPS, LLC |
| 3 | PAI | NEW PAYROLL ASSOCIATES, LLC |

**Important:** EOR_ID 3 is PAI, not 2. All processing should use EOR_ID 1 for CAPS and EOR_ID 3 for PAI.

### Tax Type Configuration
- **Tax Type ID:** 13341 (Supplemental BCR / FUTA BCR)
- **Tax Type Name:** FUTA BCR / Supplemental BCR
- **Applies To:** CA, CT, NY states
- **Calendar Years:** 2025, 2026

### Stored Procedures
- **Cost Record Generation:** `CapsPay.usp_insert_cost_records_based_on_billing`
  - This stored procedure is responsible for creating cost records based on billing records
  - Applies the capping logic per employee + EOR
  - Ensures cost records align with billing records for Supplemental BCR taxes
  - Supports preview mode (default) and execute mode via `@P_Execute_Insert` parameter
  - Processes records in chronological order: `eor_id → eor_employee_id → timecard_header_id → bill_record_created_on`

**Parameters:**
```sql
@P_Eor_Id TINYINT,              -- EOR ID (1=CAPS, 3=PAI)
@P_Tax_Type_Id INT,             -- Tax Type ID (13341 for Supplemental BCR)
@P_Pay_Year INT,                -- Calendar year (2025 or 2026)
@P_Wage_Limit DECIMAL(18, 2),  -- Wage cap ($7,000.00)
@P_Updated_By INT,              -- User ID performing the operation (10347)
@P_Execute_Insert BIT = 0       -- 0=Preview (default), 1=Execute
```

**Example Usage:**
```sql
-- Preview mode for CA 2025 (CAPS EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0;  -- Preview mode

-- Execute mode for CA 2026 (CAPS EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1;  -- Execute mode

-- Execute mode for CA 2025 (PAI EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,  -- PAI
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1;  -- Execute mode
```

#### Stored Procedure Data Flow

The `usp_insert_cost_records_based_on_billing` stored procedure follows this process:

**Step 1: Data Collection (Lines 51-101)**
- JOINs billing records through the proper table hierarchy:
  ```
  Ps_Pay_Sheet → Pr_Invoice_Group → Tc_Timecard_Header → Tc_Timecard_Billing_Tax
  ```
- Filters by:
  - `@P_Eor_Id` (from `Pr_Invoice_Group.Eor_Id`)
  - `@P_Tax_Type_Id` (Tax Type 13341)
  - `@P_Pay_Year` (from `Ps_Pay_Sheet.Pay_Year`)
  - `Is_Sent_To_Accounting = 1` (only accounting-ready records)
  - Excludes records with existing cost records

**Step 2: Chronological Ordering (Lines 69-72)**
- Orders records using `ROW_NUMBER() OVER` with exact sequence:
  1. `Eor_Id` (from `Pr_Invoice_Group`)
  2. `Eor_Employee_Id` (from `Ps_Pay_Sheet`)
  3. `Timecard_Header_Id`
  4. `Created_On` (billing record timestamp from `Tc_Timecard_Billing_Tax`)

**Step 3: Running Total Calculation (Lines 116-200 or 260-344)**
- Uses recursive CTE to calculate:
  - **Running_Total_Capped:** YTD cost subject wages (capped at $7,000)
  - **Cost_Amount_Calculated_On:** Amount to add to cost (may be $0 if capped)
  - **Cost_Amount:** Tax amount (Cost_Amount_Calculated_On × Tax_Rate)
- Applies cap logic:
  - If `Running_Total_Capped >= $7,000` → Cost = $0
  - If `Running_Total + Current Amount > $7,000` → Cost = remaining amount to cap
  - Otherwise → Cost = full billing amount

**Step 4: Output/Insert (Lines 201-239 or 345-401)**
- **Preview Mode (@P_Execute_Insert = 0):** Returns data as SELECT with debug columns
- **Execute Mode (@P_Execute_Insert = 1):** Inserts into `Ps_Eor_Tax` table

**Step 5: Transaction Control**
- Only uses transactions in Execute mode
- Automatic rollback on error (lines 418-420)
- Returns row counts and status messages

### Tax Rates
FUTA BCR (Supplemental BCR) tax rates by state and year:

#### 2025 Tax Rates
| State | Year | Rate | Effective Date | Notes |
|-------|------|------|----------------|-------|
| CA | 2025 | 0.037000 (3.7%) | 2025-05-28 | Initial rate |
| NY | 2025 | 0.011000 (1.1%) | 2025-05-28 | Initial rate |
| CT | 2025 | 0.008000 (0.8%) | 2025-05-28 | Initial rate |
| CA | 2025 | 0.000000 (0.0%) | 2025-12-16 | Rate eliminated |
| CT | 2025 | 0.000000 (0.0%) | 2025-12-16 | Rate eliminated |
| NY | 2025 | 0.000000 (0.0%) | 2025-12-16 | Rate eliminated |

#### 2026 Tax Rates
| State | Year | Rate | Effective Date |
|-------|------|------|----------------|
| CA | 2026 | 0.038000 (3.8%) | 2026-01-01 |

**Important Notes:**
- Tax rates are applied to the subject wages up to the $7,000 cap per calendar year
- For 2025, rates were initially set on May 28, 2025, then eliminated (set to 0%) on December 16, 2025
- Data fix scripts must account for rate changes within the same calendar year when calculating taxes
- The effective date determines which rate applies to transactions on or after that date

## Data Fixes Required

A Cost record for Supplemental BCR Tax for CA, CT, or NY needs to be created per related billing record if it does not exist.

Then the Cost record must be reviewed and / or updated if needed.

This must be done per calendar year since the wage / tax cap is per calendar year.

### Processing Order Requirement

**Records must be processed in strict chronological order** to ensure accurate Year-To-Date (YTD) calculations and proper cap enforcement.

**Order by (in sequence):**
1. `eor_id` - Group by EOR (Payroll Company)
2. `eor_employee_id` - Group by Employee within each EOR
3. `timecard_header_id` - Group by timecard
4. `bill_record_created_on` - Chronological order by billing record creation timestamp (from `Tc_Timecard_Billing_Tax.Created_On`)

**Important:** The `bill_record_created_on` refers to the `Created_On` field in the `Tc_Timecard_Billing_Tax` table, NOT the invoice date. This ensures processing happens in the exact order the billing records were created in the system.

This ordering ensures that:
- Cost records are calculated in the same sequence as billing records were created
- YTD calculations reflect the actual historical order of transactions
- Cap enforcement ($7,000 limit) is applied correctly based on when transactions occurred
- Multiple billing records within the same timecard are processed in creation order

Per Invoice, timecard, tax (in case there's more than 1 state supplemental tax per timecard):

### Scenario 1
If the YTD subject wages for the employee is less than $7000:
- Use the 'billed calculated on' subject wages per charge to update the cost record.
- Use the 'taxable gross' wages per charge to update the cost record.
- Use the 'tax amount' per charge to update the cost record.
- Use the 'tax rate' per charge to update the cost record.

### Scenario 2
If the YTD subject wages for the Cost for the tax for the employee is equal to $7000, then the employee is capped for that tax:
- Set the 'billed calculated on' subject wages to $0 on the cost record.
- Set the 'taxable gross' wages per charge to update the cost record.
- Set the 'tax amount' to $0 on the cost record.
- Use the 'tax rate' per charge to update the cost record.

### Scenario 3
If the YTD subject wages for the employee is less than $7000 but caps on this specific timecard:

If the YTD Subject Wages for the employee exceeds $7000 on that specific timecard, then apply capping logic to modify the Subject wages to the exact amount to equal $7000.
- Use the new subject wages and the tax rate to calculate the new tax amount.
- Set the 'billed calculated on' subject wages to the amount to cap at $7000 on the cost record.
- Set the 'taxable gross' wages to $0 per charge to update the cost record.
- Set the 'tax amount' to $0 on the cost record.
- Use the 'tax rate' per charge to update the cost record.

### Validation
- Validate that no employee has a cost record with a sum of 'calculated on wages' (subject wages) greater than 7000.
- Validate that no employee has a cost record with a sum of Taxable wages equal to sum of Taxable wages for Billing.

## Business Logic Difference for Cost vs Billing

The Supplemental and the Supplemental BCR taxes should follow the same FUTA limit.

Currently this is a cap of $7000 for the calendar year.

Supplemental and the Supplemental BCR taxes should be calculated when the system calculates SUTA for either CA, CT, or NY.

The Supplemental and the Supplemental BCR taxes should use the same SUTA subject wages, up to $7000, for either CA, CT, or NY.

The Supplemental and the Supplemental BCR taxes should use the applicable rates for the specific state and calendar year.

### EOR (Payroll Company) Rules
- For EOR (Payroll Company) = CAPS it should calculate on work state.
  - Except for CA resident it should calculate on all wages (from all states).
- For PAI it should calculate on resident state.

### Billing Rules
For Billing - the tax is calculated per EOR (payroll company), Client, and employee up to the subject wage cap of $7000.

If clients share a tax 'Billing Pool' then the system only taxes per employee for one time up to the cap instead of billing per client.

The 'tax pool' means that multiple separate clients act like a single client for specific taxes (like FUTA, SUTA, etc) and will be billed only 1 time per employee.

### Cost Rules
For Cost - the tax is calculated per EOR (payroll company) and employee up to the subject wage cap of $7000.

### Common Rules for Both Billing and Cost
Once an employee has gross taxable wages > 7000 for that specific tax, then the subject wages should be $0 since the wages are capped but the taxable gross wages will continue to increase to match the total taxable wages applicable for that tax.

## Tax Logic Examples

### Example 1: Jane Doe - CA Resident, CAPS EOR
Employee Jane Doe is paid in EOR (payroll company) of CAPS for 3 clients (Client 1, Client 2 and Client 3). Jane Doe is a CA Resident.

**Timecard 1:**
Jane Doe works $7000 in NY for Client 1 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.

**Timecard 2:**
Jane Doe then works $7000 in NY for Client 2 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.

**Timecard 3:**
Jane Doe works $7000 in Colorado for Client 3 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) while working for the first client. Now the total gross taxable wages would be $21,000 at the EOR (payroll company) level.

**NOTE:** Because the employee is a CA Resident, the system is billing CA SUTA and the related supplemental taxes.

### Example 2: Bill Bailey - Colorado Resident, CAPS EOR
Employee Bill Bailey lives in Colorado and is paid in EOR (payroll company) of CAPS and works in NY for Client 1 and Client 2.

**Timecard 1:**
Bill Bailey works $7000 in NY for Client 1 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR.
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.

**Timecard 2:**
Bill Bailey then works $7000 in NY for Client 2 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.

### Example 3: John Smith - NY Resident, PAI EOR
Employee John Smith lives in New York and is paid in EOR (payroll company) of PAI and is a resident in NY and works in different states for Client 1 and Client 2.

**Timecard 1:**
John Smith works $7000 in Georgia for Client 1 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR (because PAI bills on Resident State = NY).
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.

**Timecard 2:**
John Smith then works $7000 in Washington for Client 2 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR (because PAI bills on Resident State = NY).
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.

### Notes on Examples
In these examples, the clients were not part of a billing pool and taxed per Client for the billing and calculated a cost amount up to $7000 per EOR (payroll company).

## Detailed Calculation Logic

### Key Rules Summary

#### Billing Limit
- **Scope:** Per Client + Per Employee
- **Limit:** $7,000
- **Meaning:**
  - Client 1 → Employee can be billed up to $7,000
  - Client 2 → Employee can be billed up to $7,000
  - Client 3 → Employee can be billed up to $7,000
  - These limits are independent of each other

#### Cost Limit
- **Scope:** Per Employee + Per EOR
- **Limit:** $7,000
- **Meaning:**
  - Across all clients together, employee's costable taxable amount cannot exceed $7,000
  - Once this cap is hit, future cost = $0, even if billing continues

### Example 4: Chenna - Multi-Client Batch Processing

**Setup:**
- **Employee:** Chenna
- **EOR:** CAPS (eor_id = 1)
- **Taxable Amount per batch:** $2,500
- **Tax Rate:** 3.7%
- **Tax Formula:** `Tax Amount = Taxable Amount × 3.7%`

#### Batches 1, 2, 3 (Clients 1, 2, 3 - First Round)

| Metric | Batch 1 (Client 1) | Batch 2 (Client 2) | Batch 3 (Client 3) |
|--------|-------------------|-------------------|-------------------|
| Taxable Amount | $2,500 | $2,500 | $2,500 |
| Billing Calculated On | $2,500 | $2,500 | $2,500 |
| Billing Tax | $92.50 | $92.50 | $92.50 |
| Cost Calculated On | $2,500 | $2,500 | $2,000 |
| Cost Tax | $92.50 | $92.50 | $74.00 |
| Cumulative Cost | $2,500 | $5,000 | $7,000 ✅ |

**Notes:**
- After Batch 2: Cumulative cost = $5,000 (under $7,000 cap)
- Batch 3: Only $2,000 costable ($7,000 - $5,000 = $2,000)
- Cost Tax for Batch 3 = $2,000 × 3.7% = $74
- **Cost Cap Reached at Batch 3**

#### Batches 4, 5, 6 (Clients 1, 2, 3 - Second Round)

| Metric | Batch 4 (Client 1) | Batch 5 (Client 2) | Batch 6 (Client 3) |
|--------|-------------------|-------------------|-------------------|
| Taxable Amount | $2,500 | $2,500 | $2,500 |
| Billing Calculated On | $2,500 | $2,500 | $2,500 |
| Billing Tax | $92.50 | $92.50 | $92.50 |
| Cost Calculated On | $0 | $0 | $0 |
| Cost Tax | $0 | $0 | $0 |

**Notes:**
- Billing continues (each client has separate $7,000 cap)
- Cost = $0 (employee-level cap already exhausted at $7,000)

#### Batches 7, 8, 9 (Clients 1, 2, 3 - Third Round - Billing Cap Enforcement)

Each client billing cap = $7,000

Billing progression per client:
- Batches 1/4: $2,500 + $2,500 = $5,000
- Batches 7: Only $2,000 allowed per client ($7,000 - $5,000 = $2,000)

| Metric | Batch 7 (Client 1) | Batch 8 (Client 2) | Batch 9 (Client 3) |
|--------|-------------------|-------------------|-------------------|
| Taxable Amount | $2,500 | $2,500 | $2,500 |
| Billing Calculated On | $2,000 | $2,000 | $2,000 |
| Billing Tax | $74.00 | $74.00 | $74.00 |
| Cost Calculated On | $0 | $0 | $0 |
| Cost Tax | $0 | $0 | $0 |

**Notes:**
- Billing truncated to $2,000 per client (reaches $7,000 cap)
- Cost remains $0 (already capped)

### Final Totals Summary

#### Billing Totals (Per Client)
| Client | Total Billed Calculated On | Total Billing Tax |
|--------|---------------------------|-------------------|
| Client 1 | $7,000 | $259.00 |
| Client 2 | $7,000 | $259.00 |
| Client 3 | $7,000 | $259.00 |
| **Grand Total** | **$21,000** | **$777.00** |

✅ All client-level billing caps respected

#### Cost Totals (Employee + EOR Level)
| Metric | Value |
|--------|-------|
| Total Cost Calculated On | $7,000 |
| Total Cost Tax | $259.00 |

✅ Cost cap strictly enforced at employee + EOR level

### Implementation Pseudocode

#### Billing Calculation
```sql
-- Calculate remaining billing cap per client + employee
RemainingBillingCap = 
  7000 - SUM(Billing_Calculated_On 
         WHERE client_id = @ClientId 
         AND employee_id = @EmployeeId 
         AND calendar_year = @Year
         AND Is_Deleted = 0)

-- Apply cap to current taxable amount
Amount_Billed_On = 
  CASE 
    WHEN RemainingBillingCap <= 0 THEN 0
    WHEN Taxable_Amount <= RemainingBillingCap THEN Taxable_Amount
    ELSE RemainingBillingCap
  END

-- Calculate billing tax
Billing_Tax = Amount_Billed_On * Tax_Rate
```

#### Cost Calculation
```sql
-- Calculate remaining cost cap per employee + EOR
RemainingCostCap = 
  7000 - SUM(Cost_Calculated_On 
         WHERE eor_id = @EorId 
         AND employee_id = @EmployeeId 
         AND calendar_year = @Year
         AND Is_Deleted = 0)

-- Apply cap to current taxable amount
Cost_Amount_Calculated_On = 
  CASE 
    WHEN RemainingCostCap <= 0 THEN 0
    WHEN Taxable_Amount <= RemainingCostCap THEN Taxable_Amount
    ELSE RemainingCostCap
  END

-- Calculate cost tax
Cost_Tax = Cost_Amount_Calculated_On * Tax_Rate
```

**Key Rule:** If `RemainingCap <= 0` then value = `0`

## Tax Pool Setup Configuration

### Billing Pool Setup Image
![Tax Pool Setup - Client Configuration](./tax-pool-setup-screenshot.png)

The screenshot above shows the client configuration screen where the **Billing Pool** is configured:

**Key Configuration Fields:**
- **Client Name:** BRAND USHER, INC.
- **Client Number:** USHE01 (FEIN: 05-0588580)
- **Client Type:** MUSIC TOURS
- **Tracking Key Set:** MUSIC TOUR
- **Default Department:** MU
- **Billing Pool:** NAV FIVE LIVE INC (highlighted in red box)
- **Product Line:** MT - MUSIC TOUR
- **WC Group:** MUSIC2 - NEW MUSIC TOUR RATES

**Billing Pool Explanation:**
The Billing Pool field (shown in the red box) indicates that this client "BRAND USHER, INC." is part of the "NAV FIVE LIVE INC" billing pool. This means that for certain taxes like FUTA, SUTA, and Supplemental taxes, multiple clients within the same billing pool will be treated as a single entity for tax calculation purposes. The system will only bill up to the $7,000 cap once per employee across all clients in the billing pool, rather than billing each client separately up to the cap.

