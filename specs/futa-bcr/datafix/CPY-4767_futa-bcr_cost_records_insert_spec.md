# FUTA BCR Cost Records - CPY-4767

**Version:** 2.5  
**Last Updated:** April 16, 2026  
**Status:** ✅ Complete Test Case Catalog (TC001-TC058) | ✅ Current Rate Data Updated

## Version History
- **v2.5 (April 16, 2026):** Updated with current FUTA BCR rates from database (as of April 16, 2026), added complete rate change history for CA 2026 Record #120 with temporal tracking details
- **v2.4 (April 13, 2026):** Test case renumbering (TC001-TC058 sequential), complete test case catalog added, all documentation updated
- **v2.3 (April 13, 2026):** State-specific cap implementation guidance, Example 5 (multi-state), TC037-TC048, SQL samples, indexes
- **v2.2 (April 13, 2026):** Stored procedure performance & accuracy improvements, manual verification query added
- **v2.1 (April 7, 2026):** Business feedback updates (tax rates, wage cap clarity, Bill Bailey correction)
- **v2.0 (April 6, 2026):** Extended specifications
- **v1.0 (April 4, 2026):** Initial specification

## Manual Verification Tool 🆕
**File:** `CPY-4767-Manual Query Results Analysis.sql`  
**Location:** `D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\`  
**Purpose:** Comprehensive 9-category billing vs cost analysis with wage cap validation  
**Documentation:** See QUERY_QUICK_REFERENCE.md for usage guide

---

## Business Goal
The payroll system should have a corresponding cost (liability) record for every billing record per tax.

## Issue
For 2025 and 2026, the CAPS payroll system had 2 issues related to the Supplemental Tax for these 3 states: CA, CT and NY.

1. A Billing record for Supplemental tax was created without a related Cost record.
2. A Cost record was created for the related billing record but the Cost record was created with a $0 cost rate which then calculated and save a Cost amount of $0.

## Data Quality Issue - State Column Inconsistencies

**⚠️ CRITICAL: Billing Tax Table State Data Inconsistency**

The `Tc_Timecard_Billing_Tax` table contains state-related columns (`State`, `Work_State`) that have **INCONSISTENT DATA**:
- These columns were intended to store **resident state**, NOT tax state
- Data quality issues exist in these columns (inconsistent values)
- **These columns CANNOT be relied upon** for accurate tax state determination

**Impact:**
- Cannot use `Tc_Timecard_Billing_Tax.State` for tax processing
- Cannot use `Tc_Timecard_Billing_Tax.Work_State` for tax processing
- Must extract tax state from a reliable source

**Solution Implemented:**
- ✅ **Extract tax state from `Description` column** (last 2 characters contain state_num)
- ✅ **Join with `Pr_Tax_States`** to get valid State_Code
- ✅ **Use `tax_state` as single source** throughout cost record generation
- ✅ **Ignore all other state columns** in Tc_Timecard_Billing_Tax

**Why Description is Authoritative:**
- Description is system-generated and follows consistent format
- Format: `"SUPPLEMENTAL FUTA BCR - [STATE_NUM]"`
- State_num in description accurately reflects the tax jurisdiction
- No manual data entry errors or inconsistencies

**Example:**
```sql
-- ❌ WRONG (unreliable data)
SELECT Work_State FROM Tc_Timecard_Billing_Tax

-- ✅ CORRECT (reliable data)
SELECT ts.State_Code 
FROM Tc_Timecard_Billing_Tax btax
INNER JOIN Pr_Tax_States ts ON ts.State_Num = RIGHT(btax.Description, 2)
```

## Technical Implementation Details

### Database Tables

#### Core Tables

##### Cost Table: `CapsPay.Ps_Eor_Tax`
Stores cost (liability) tax records per timecard.

**Key Columns:**
- `Eor_Tax_Id` (PK) - Auto-increment primary key  
- `Timecard_Header_Id` - Links to Tc_Timecard_Header
- `Timecard_Header_Void_Id` - Links to the void/reversal timecard if this is a reversal record
- `Tax_Type_Id` - Links to Pr_Tax_Type (13341 for FUTA BCR)
- `State` - **TAX STATE ONLY** (CA, CT, NY) - ⚠️ NOT "State_Code", NOT resident state
  - **✅ Contains:** Tax jurisdiction state (where tax is calculated)
  - **✅ Source:** `Pr_Tax_States.State_Code` (extracted from billing tax Description)
  - **✅ Purpose:** Determines which state's tax rules apply
  - **❌ Does NOT contain:** Resident state or work state
  - **Example:** Employee lives in CO, works CA → State = 'CA' (tax state)
- `Amount` - Tax amount calculated - ⚠️ NOT "Tax_Amount"
- `Amount_Calculated_On` - Subject wages (capped at $7,000 per state) - ⚠️ NOT "Cost_Calculated_On"
- `Taxable_Amount` - Taxable gross wages - ⚠️ NOT "Taxable_Gross"
- `Tax_Rate` - Tax rate applied
- `Pay_Year_Month` - Pay period (YYYYMM format)
- `Is_Deleted` - Soft delete flag
- `Updated_By` - User ID (10347)

**Tax Reversal Records:**
- **Identification:** A record is a tax reversal if:
  - `Timecard_Header_Void_Id IS NOT NULL`
  - AND (`Amount_Calculated_On < 0` OR `Taxable_Amount < 0`)
- **Purpose:** Reversal records maintain the original timecard's tax values (including original tax rate)
- **Important:** Reversal records should NOT be used for effective date rate validation
  - They preserve the original rate from the timecard being reversed
  - Their rate does not reflect the rate effective on the reversal date
  - Example: Reversing a May 2025 record in December 2025 keeps the May rate (3.7%), not December rate (0.0%)

**Important:** 
- ❌ NO `Employee_Id` column (must join to Ps_Pay_Sheet.Eor_Employee_Id)
- ❌ NO `Eor_Id` column (must join to Pr_Invoice_Group.Eor_Id)
- ❌ NO `Billing_Record_Id` column (link via Timecard_Header_Id + Tax_Type_Id)
- ❌ NO `Invoice_Date` column (use Pay_Year_Month or join to invoice)

##### Billing Table: `CapsPay.Tc_Timecard_Billing_Tax`
Stores billing tax records per timecard.

**⚠️ CRITICAL DATA QUALITY ISSUE:**
- The `State` column in this table contains **INCONSISTENT RESIDENT STATE DATA**
- This column **CANNOT BE TRUSTED** for tax state determination
- **AUTHORITATIVE SOURCE:** Use `Description` column to extract tax state

**Key Columns:**
- `Timecard_Billing_Tax_Id` (PK) - Primary key
- `Timecard_Header_Id` - Links to Tc_Timecard_Header
- `Tax_Type_Id` - Links to Pr_Tax_Type
- `Description` - Tax description containing state info - **✅ AUTHORITATIVE SOURCE for tax state**
  - Format: `"SUPPLEMENTAL FUTA BCR - [STATE_NUM]"`
  - Examples: `"SUPPLEMENTAL FUTA BCR - 06"` (CA), `"SUPPLEMENTAL FUTA BCR - 09"` (CT), `"SUPPLEMENTAL FUTA BCR - 36"` (NY)
  - Last 2 characters contain `State_Num` used to join with `Pr_Tax_States`
  - **This is the ONLY reliable source for tax state**
- `State` - ⚠️ **DO NOT USE** - Contains resident state with data inconsistencies
- `Work_State` - Work state column (may be more reliable but Description is authoritative)
- `Amount` - Tax amount billed
- `Amount_Billed_On` - Subject wages - ⚠️ NOT "Subject_Wages"
- `Taxable_Amount` - Taxable gross wages
- `Tax_Rate` - Tax rate applied
- `Created_On` - Creation timestamp (used for chronological ordering)
- `Is_Deleted` - Soft delete flag

**Important Notes:**
- **✅ USE:** `Description` column (last 2 chars) for tax state
- **❌ DO NOT USE:** `State` column (has inconsistent resident state data)
- **Reason:** `State` column contains resident state with data quality issues
- **Solution:** Extract tax state from Description → join Pr_Tax_States → use tax_state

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
- **Tax States:** `CapsPay.Pr_Tax_States` - State tax code mappings **CRITICAL for state extraction**
  - Key columns: `State_Code` (2-char code: CA, CT, NY), `State_Num` (2-char numeric: 06, 09, 36)
  - **Purpose:** Maps state_num (from tax description) to state_code
  - **Usage:** Joined on `State_Num = RIGHT(tax.Description, 2)`
  - **Filtering:** Only states in `@P_State_Codes` parameter are processed
  - **Example Mappings:**
    - State_Num = '06' → State_Code = 'CA' (California)
    - State_Num = '09' → State_Code = 'CT' (Connecticut)
    - State_Num = '36' → State_Code = 'NY' (New York)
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
  - **Soft Delete Pre-Step:** When `@P_Execute_Insert = 1` (Execute mode), the stored procedure will first soft delete all existing cost records for the specified tax type ID before inserting new records
    - This ensures a clean insert and prevents duplicate or conflicting cost records
    - Soft delete updates: `Is_Deleted = 1`, `Updated_On = GETDATE()`, `Updated_By = @P_Updated_By`
    - Only applies to cost records matching: `Eor_Id`, `Tax_Type_Id`, and `Pay_Year` (via `Pay_Year_Month`)
    - Soft delete only occurs in Execute mode; Preview mode does not modify any existing records

**Parameters:**
```sql
@P_Eor_Id TINYINT,              -- EOR ID (1=CAPS, 3=PAI)
@P_Tax_Type_Id INT,             -- Tax Type ID (13341 for Supplemental BCR)
@P_Pay_Year INT,                -- Calendar year (2025 or 2026)
@P_Wage_Limit DECIMAL(18, 2),  -- Wage cap ($7,000.00)
@P_Updated_By INT,              -- User ID performing the operation (10347)
@P_Execute_Insert BIT = 0,      -- 0=Preview (default), 1=Execute
@P_State_Codes VARCHAR(100) = 'CA,CT,NY'  -- Comma-separated state codes to process (NEW)
```

**State Determination (UPDATED):**
- State is extracted from tax description field: `RIGHT(Description, 2)` gets state_num
- Example: `"SUPPLEMENTAL FUTA BCR - 06"` → state_num `"06"` → State_Code `"CA"`
- Joined with `Pr_Tax_States` table on `State_Num` to get `State_Code`
- Only processes states in `@P_State_Codes` parameter (defaults to CA, CT, NY)
- No EOR-specific logic - same state determination for all EORs

**Example Usage:**
```sql
-- Preview mode for CA, CT, NY states in 2025 (CAPS EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0,  -- Preview mode
    @P_State_Codes = 'CA,CT,NY';  -- Default states

-- Execute mode for CA 2026 (CAPS EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1,  -- Execute mode
    @P_State_Codes = 'CA,CT,NY';

-- Execute mode for CA only 2025 (CAPS EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1,
    @P_State_Codes = 'CA';  -- CA only

-- Execute mode for CA 2025 (PAI EOR)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,  -- PAI
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 1,
    @P_State_Codes = 'CA,CT,NY';
```

#### Stored Procedure Data Flow

The `usp_insert_cost_records_based_on_billing` stored procedure follows this process:

**Step 0: Soft Delete Existing Cost Records (Execute Mode Only)**
- **When:** Only executes when `@P_Execute_Insert = 1` (Execute mode)
- **Purpose:** Ensures clean insert by removing existing cost records for the tax type
- **Filters:**
  - `Tax_Type_Id = @P_Tax_Type_Id` (13341 for Supplemental BCR)
  - Matches `@P_Eor_Id` (via JOIN to `Pr_Invoice_Group`)
  - Matches `@P_Pay_Year` (via `YEAR(ig.Pay_Date)` from `Pr_Invoice_Group.Pay_Date`)
  - Only soft deletes records where `Is_Deleted = 0`
- **Update Actions:**
  - `Is_Deleted = 1`
  - `Updated_On = GETDATE()`
  - `Updated_By = @P_Updated_By`
  - `Update_Count = Update_Count + 1`
- **Transaction:** Occurs within the same transaction as the INSERT operation
- **Preview Mode:** Does NOT perform soft delete when `@P_Execute_Insert = 0`

**Step 1: Data Collection**
- JOINs billing records through the proper table hierarchy:
  ```
  Ps_Pay_Sheet → Pr_Invoice_Group → Tc_Timecard_Header → Tc_Timecard_Billing_Tax → Pr_Tax_States
  ```
- **State Extraction (UPDATED):**
  - Extracts state_num from last 2 characters of `Tc_Timecard_Billing_Tax.Description`
  - Example: `"SUPPLEMENTAL FUTA BCR - 06"` → state_num `"06"`
  - Joins with `Pr_Tax_States` on `State_Num = RIGHT(Description, 2)`
  - Filters by `State_Code IN (@P_State_Codes)` (e.g., 'CA', 'CT', 'NY')
  - No EOR-specific logic - consistent state determination for all EORs
- Filters by:
  - `@P_Eor_Id` (from `Pr_Invoice_Group.Eor_Id`)
  - `@P_Tax_Type_Id` (Tax Type 13341)
  - `@P_Pay_Year` (via `YEAR(ig.Pay_Date)` from `Pr_Invoice_Group.Pay_Date`)
  - `@P_State_Codes` (via `Pr_Tax_States.State_Code` - NEW)
  - Excludes records with existing cost records (after soft delete in execute mode, this filter is redundant)

**Step 2: Chronological Ordering**
- Orders records using `ROW_NUMBER() OVER` with exact sequence:
  1. `Eor_Id` (from `Pr_Invoice_Group`)
  2. `Eor_Employee_Id` (from `Ps_Pay_Sheet`)
  3. `State_Code` (from `Pr_Tax_States` - extracted from tax description)
  4. `Pay_Date` (from `Pr_Invoice_Group`)
  5. `Timecard_Billing_Tax_Id` (from `Tc_Timecard_Billing_Tax`)
  3. `Timecard_Header_Id`
  4. `Created_On` (billing record timestamp from `Tc_Timecard_Billing_Tax`)

**Step 3: Running Total Calculation**
- Uses window function to calculate running totals **PER STATE**:
  - **Running_Total_Before_Current:** YTD cost subject wages before current record
  - **Cumulative_Amount_Billed_On:** Running total including current record
  - **Cost_Amount_Calculated_On:** Amount to add to cost (may be $0 if capped)
  - **Cost_Amount:** Tax amount (Cost_Amount_Calculated_On × Tax_Rate)
- **CRITICAL:** Partitions by `Eor_Id`, `Eor_Employee_Id`, `Tax_Type_Id`, and `tax_state`
  - `tax_state` is the ONLY state column, sourced from `Pr_Tax_States.State_Code`
  - This enforces separate $7,000 caps per state
  - Example: `PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state`
- **Single State Column:** Uses only `tax_state` (no Work_State or resident_state columns)
- Applies cap logic **per state**:
  - If `Running_Total_Before_Current >= $7,000` for this state → Cost = $0
  - If `Running_Total_Before_Current + Current Amount > $7,000` for this state → Cost = remaining amount to cap
  - Otherwise → Cost = full billing amount
- **Example:** Employee works CA and NY
  - CA running total tracks separately (up to $7,000)
  - NY running total tracks separately (up to $7,000)
  - Total possible: $14,000 ($7K CA + $7K NY)

**Step 4: Output/Insert**
- **Preview Mode (@P_Execute_Insert = 0):** Returns data as SELECT with debug columns
- **Execute Mode (@P_Execute_Insert = 1):** Inserts into `Ps_Eor_Tax` table

**Step 5: Transaction Control**
- Only uses transactions in Execute mode
- Automatic rollback on error
- Returns row counts and status messages

### Tax Rates
FUTA BCR (Supplemental BCR) tax rates by state and year:

#### 2025 Tax Rates
| State | Year | Rate | Effective Date | BCR Billing ID | Created On | Created By | Notes |
|-------|------|------|----------------|----------------|------------|------------|-------|
| CA | 2025 | 0.037000 (3.7%) | 2025-05-28 | 114 | 2025-05-28T07:15:00.827 | User 31 | Initial rate |
| NY | 2025 | 0.011000 (1.1%) | 2025-05-28 | 115 | 2025-05-28T07:15:08.317 | User 31 | Initial rate |
| CT | 2025 | 0.008000 (0.8%) | 2025-05-28 | 116 | 2025-05-28T07:15:16.037 | User 31 | Initial rate |
| CA | 2025 | 0.000000 (0.0%) | 2025-12-16 | 117 | 2025-12-15T12:03:00.210 | User 31 | Rate eliminated |
| CT | 2025 | 0.000000 (0.0%) | 2025-12-16 | 118 | 2025-12-15T12:03:05.687 | User 31 | Rate eliminated |
| NY | 2025 | 0.000000 (0.0%) | 2025-12-16 | 119 | 2025-12-15T12:03:10.380 | User 31 | Rate eliminated |

#### 2026 Tax Rates
| State | Year | Rate | Effective Date | BCR Billing ID | Last Updated | Updated By | Update Count | Notes |
|-------|------|------|----------------|----------------|--------------|------------|--------------|-------|
| CA | 2026 | 0.038000 (3.8%) | 2026-01-01 | 120 | 2026-03-31T11:50:00.243 | User 58409 | 6 | Current rate (as of April 16, 2026) |

**Current Active Rates (as of April 16, 2026):**
- **California (CA):** 3.8% for 2026 (effective January 1, 2026)
- **New York (NY):** No 2026 rate configured yet
- **Connecticut (CT):** No 2026 rate configured yet

**Rate Change History - CA 2026 (Record #120):**

The California 2026 rate (Record #120) underwent multiple changes on March 31, 2026:

| Version | Valid Period | Rate | Effective Date | Change Description | Updated By |
|---------|-------------|------|----------------|-------------------|------------|
| 1 | 2026-01-18 05:33 → 2026-03-23 08:22 | 3.7% | 2026-01-18 | Original creation | User 31 |
| 2 | 2026-03-23 08:22 → 2026-03-31 18:35 | **3.8%** | **2026-01-01** | Rate increased, date backdated | User 55229 |
| 3 | 2026-03-31 18:35 → 2026-03-31 18:37 | 3.7% | 2026-01-01 | Rate rolled back | User 58409 |
| 4 | 2026-03-31 18:37 → 2026-03-31 18:41 | 3.7% | 2026-01-01 | No visible changes | User 58409 |
| 5 | 2026-03-31 18:41 → 2026-03-31 18:42 | 3.7% | 2026-03-01 | Effective date changed | User 58409 |
| 6 | 2026-03-31 18:42 → 2026-03-31 18:50 | 3.7% | 2026-01-01 | Effective date reverted | User 58409 |
| 7 | 2026-03-31 18:50 → Present | **3.8%** | **2026-01-01** | **CURRENT** - Rate increased | User 58409 |

**Key Observations:**
- Record #120 has Update_Count = 6, indicating 6 modifications since creation
- Multiple rapid corrections occurred on March 31, 2026 (5 updates in ~15 minutes)
- User 58409 made several adjustments before settling on final values
- Rate started at 3.7%, increased to 3.8%, rolled back to 3.7%, then back to 3.8%
- Effective date was backdated from 01-18 to 01-01, briefly changed to 03-01, then reverted to 01-01

**Important Notes:**
- **Each state has a different tax rate:** CA = 3.7%, NY = 1.1%, CT = 0.8% (for 2025); CA = 3.8% (for 2026)
- Tax rates are applied to the subject wages up to the **$7,000 cap per STATE per calendar year**
- For 2025, rates were initially set on May 28, 2025, then eliminated (set to 0%) on December 16, 2025
- For 2026, only California has a configured rate as of April 16, 2026
- Data fix scripts must account for rate changes within the same calendar year when calculating taxes
- The effective date determines which rate applies to transactions on or after that date
- **The $7,000 cap is per STATE** - an employee working in multiple states (CA, CT, NY) would have separate $7,000 caps for each state
- Rate history is maintained through temporal tables with Valid_From and Valid_To timestamps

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
- **For CAPS (EOR ID 1):**
  - **Non-CA Residents:** Tax calculated on work state (only for CA, CT, or NY work locations)
    - Work in CA → CA tax applies
    - Work in CT → CT tax applies  
    - Work in NY → NY tax applies
    - Work in other states (e.g., Colorado, Georgia) → NO supplemental BCR tax
  - **CA Residents:** Tax calculated on all wages from all states (as CA tax only)
    - Even if working in NY, Colorado, etc. → Still taxed in CA
    - Wages from all states aggregate to a single $7,000 CA cap
- **For PAI (EOR ID 3):**
  - Tax calculated on resident state regardless of work location
  - Only CA, CT, or NY residents are subject to this tax
  - Example: NY resident working in Georgia → NY tax applies

### Billing Rules
For Billing - the tax is calculated per EOR (payroll company), Client, and employee up to the subject wage cap of $7000.

If clients share a tax 'Billing Pool' then the system only taxes per employee for one time up to the cap instead of billing per client.

The 'tax pool' means that multiple separate clients act like a single client for specific taxes (like FUTA, SUTA, etc) and will be billed only 1 time per employee.

### Cost Rules
For Cost - the tax is calculated per EOR (payroll company), employee, and **STATE** up to the subject wage cap of **$7000 per STATE** per calendar year.

**Key Points:**
- An employee can have separate $7,000 caps for each state (CA, CT, NY)
- The cap is tracked independently per state
- Example: Employee works in both CA and NY
  - CA wages can accumulate up to $7,000 (subject to CA tax)
  - NY wages can accumulate up to $7,000 (subject to NY tax)
  - Total potential cost subject wages = $14,000 ($7K CA + $7K NY)

### Common Rules for Both Billing and Cost
Once an employee has gross taxable wages > 7000 for that specific tax, then the subject wages should be $0 since the wages are capped but the taxable gross wages will continue to increase to match the total taxable wages applicable for that tax.

## Tax Logic Examples

### Example 1: Jane Doe - CA Resident, CAPS EOR
Employee Jane Doe is paid in EOR (payroll company) of CAPS for 3 clients (Client 1, Client 2 and Client 3). Jane Doe is a CA Resident.

**Tax Rate Used:** CA = 3.7% (for 2025, effective 05/28/2025 to 12/15/2025)

**Timecard 1:**
Jane Doe works $7000 in NY for Client 1 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.
- CA Supplemental BCR Tax Amount = $7,000 × 3.7% = $259.00

**Timecard 2:**
Jane Doe then works $7000 in NY for Client 2 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) for CA state while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.
- CA Supplemental BCR Tax Amount = $0 × 3.7% = $0.00

**Timecard 3:**
Jane Doe works $7000 in Colorado for Client 3 and bills $7000 for FUTA, CA SUTA, CA SUTA Supplemental and CA SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) for CA state while working for the first client. Now the total gross taxable wages would be $21,000 at the EOR (payroll company) level.
- CA Supplemental BCR Tax Amount = $0 × 3.7% = $0.00

**NOTE:** Because the employee is a CA Resident under CAPS EOR, the system is billing CA SUTA and the related supplemental taxes regardless of work state. All wages from all states count toward the single $7,000 CA cap.

### Example 2: Bill Bailey - Colorado Resident, CAPS EOR
Employee Bill Bailey lives in Colorado and is paid in EOR (payroll company) of CAPS and works in NY for Client 1 and Client 2.

**Tax Rate Used:** NY = 1.1% (for 2025, effective 05/28/2025 to 12/15/2025)

**Timecard 1:**
Bill Bailey works $7000 in NY for Client 1 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR.
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.
- NY Supplemental BCR Tax Amount = $7,000 × 1.1% = $77.00

**Timecard 2:**
Bill Bailey then works $7000 in NY for Client 2 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR.
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) for NY state while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.
- NY Supplemental BCR Tax Amount = $0 × 1.1% = $0.00

**NOTE:** Because Bill Bailey is a Colorado resident under CAPS EOR, the system bills based on **work state**. Since he works in NY (one of the applicable states: CA, CT, NY), NY SUTA and related supplemental taxes apply. If he had worked in Colorado or any other state besides CA, CT, or NY, there would be no Supplemental BCR tax for CAPS.

### Example 3: John Smith - NY Resident, PAI EOR
Employee John Smith lives in New York and is paid in EOR (payroll company) of PAI and is a resident in NY and works in different states for Client 1 and Client 2.

**Tax Rate Used:** NY = 1.1% (for 2025, effective 05/28/2025 to 12/15/2025)

**Timecard 1:**
John Smith works $7000 in Georgia for Client 1 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR (because PAI bills on Resident State = NY).
- The related COST records for each billing record will have $7000 in 'Billed Calculated On' wages (also known as Subject Wages) and $7000 in gross taxable wages.
- NY Supplemental BCR Tax Amount = $7,000 × 1.1% = $77.00

**Timecard 2:**
John Smith then works $7000 in Washington for Client 2 and bills $7000 for FUTA, NY SUTA, NY SUTA Supplemental and NY SUTA Supplemental BCR (because PAI bills on Resident State = NY).
- The related COST records for each billing record will have $0 in 'Billed Calculated On' wages (also known as Subject Wages) since the employee has capped at the $7000 subject wages for COST (liability) for NY state while working for the first client. Now the total gross taxable wages would be $14000 at the EOR (payroll company) level.
- NY Supplemental BCR Tax Amount = $0 × 1.1% = $0.00

**NOTE:** Because John Smith is a NY resident under PAI EOR, the system bills based on **resident state** regardless of where the work is performed. PAI always uses resident state for tax calculations.

### Example 5: Sarah Chen - Multi-State Employee, CAPS EOR 🆕
Employee Sarah Chen is a Colorado resident paid in EOR (payroll company) of CAPS and works in multiple states (CA, NY, CT) for different clients during 2025.

**Tax Rates Used:** CA = 3.7%, NY = 1.1%, CT = 0.8% (for 2025, effective 05/28/2025 to 12/15/2025)

**Timecard 1 (Q1):**
Sarah works $5,000 in CA for Client A.
- Billing: $5,000 CA SUTA Supplemental BCR
- Cost: $5,000 in CA (separate CA cap)
- CA Supplemental BCR Tax Amount = $5,000 × 3.7% = $185.00
- CA Running Total: $5,000

**Timecard 2 (Q2):**
Sarah works $4,000 in NY for Client B.
- Billing: $4,000 NY SUTA Supplemental BCR
- Cost: $4,000 in NY (separate NY cap)
- NY Supplemental BCR Tax Amount = $4,000 × 1.1% = $44.00
- NY Running Total: $4,000

**Timecard 3 (Q3):**
Sarah works $3,000 in CT for Client C.
- Billing: $3,000 CT SUTA Supplemental BCR
- Cost: $3,000 in CT (separate CT cap)
- CT Supplemental BCR Tax Amount = $3,000 × 0.8% = $24.00
- CT Running Total: $3,000

**Timecard 4 (Q4):**
Sarah works $4,000 in CA for Client A again.
- Billing: $4,000 CA SUTA Supplemental BCR
- Cost: $2,000 in CA (capped - only $2K remains of $7K CA cap)
- CA Supplemental BCR Tax Amount = $2,000 × 3.7% = $74.00
- CA Running Total: $7,000 (CAPPED)

**Timecard 5 (Q4):**
Sarah works $5,000 in NY for Client D.
- Billing: $5,000 NY SUTA Supplemental BCR
- Cost: $3,000 in NY (capped - only $3K remains of $7K NY cap)
- NY Supplemental BCR Tax Amount = $3,000 × 1.1% = $33.00
- NY Running Total: $7,000 (CAPPED)

**Final Summary for Sarah Chen:**
| State | Total Billing | Total Cost Calculated On | Total Cost Tax | Status |
|-------|---------------|--------------------------|----------------|--------|
| CA | $9,000 | $7,000 | $259.00 | Capped at $7K |
| NY | $9,000 | $7,000 | $77.00 | Capped at $7K |
| CT | $3,000 | $3,000 | $24.00 | Under cap |
| **TOTAL** | **$21,000** | **$17,000** | **$360.00** | 3 separate state caps |

**KEY POINTS:**
- Sarah has **THREE separate $7,000 caps** (one per state: CA, NY, CT)
- Total cost subject wages = $17,000 (not capped at $7,000 globally)
- Each state's running total is tracked independently
- CA capped at $7K, NY capped at $7K, CT still has $4K remaining
- This demonstrates the **"$7,000 cap PER STATE"** business rule

**NOTE:** Because Sarah is a Colorado resident under CAPS EOR, the system bills based on **work state** (only for CA, CT, NY). Each state where she works maintains its own separate $7,000 wage cap for cost calculations.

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
- **Work State:** CA (California)
- **Taxable Amount per batch:** $2,500
- **Tax Rate:** 3.7% (CA rate for 2025)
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

---

## Implementation Guidance 🆕

### Critical: State-Specific Cap Enforcement

The stored procedure **MUST** partition running totals by STATE to enforce separate $7,000 caps per state.

#### Running Total Calculation - CORRECT Implementation

**Option 1: Window Function (Recommended for Performance)**
```sql
;WITH billing_with_state AS (
    SELECT 
        ps.Eor_Employee_Id,
        ig.Eor_Id,
        tch.Timecard_Header_Id,
        bt.Work_State AS State,  -- ← Map to cost State column
        bt.Amount_Billed_On,
        bt.Taxable_Amount,
        bt.Tax_Rate,
        bt.Created_On,
        ROW_NUMBER() OVER (
            ORDER BY ig.Eor_Id, ps.Eor_Employee_Id, bt.Work_State, 
                     tch.Timecard_Header_Id, bt.Created_On
        ) AS Row_Num
    FROM CapsPay.Ps_Pay_Sheet ps
    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
    INNER JOIN CapsPay.Tc_Timecard_Billing_Tax bt ON bt.Timecard_Header_Id = tch.Timecard_Header_Id
    WHERE ig.Eor_Id = @P_Eor_Id
      AND bt.Tax_Type_Id = @P_Tax_Type_Id
      AND YEAR(ig.Pay_Date) = @P_Pay_Year
      AND bt.Is_Deleted = 0
),
running_totals AS (
    SELECT 
        *,
        -- CRITICAL: Partition by Eor_Id, Eor_Employee_Id, AND State
        SUM(Amount_Billed_On) OVER (
            PARTITION BY Eor_Id, Eor_Employee_Id, State  -- ← State partition
            ORDER BY Row_Num
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS Running_Total,
        -- Previous running total (for cap calculation)
        ISNULL(
            SUM(Amount_Billed_On) OVER (
                PARTITION BY Eor_Id, Eor_Employee_Id, State
                ORDER BY Row_Num
                ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
            ), 0
        ) AS Previous_Running_Total
    FROM billing_with_state
),
cost_calculations AS (
    SELECT 
        *,
        -- Calculate cost amount to add (respecting per-state cap)
        CASE 
            WHEN Previous_Running_Total >= @P_Wage_Limit THEN 0
            WHEN Running_Total > @P_Wage_Limit THEN @P_Wage_Limit - Previous_Running_Total
            ELSE Amount_Billed_On
        END AS Cost_Amount_Calculated_On
    FROM running_totals
)
SELECT 
    Timecard_Header_Id,
    @P_Tax_Type_Id AS Tax_Type_Id,
    State,  -- ← From billing Work_State
    Cost_Amount_Calculated_On,
    Cost_Amount_Calculated_On * Tax_Rate AS Cost_Amount,
    Taxable_Amount,
    Tax_Rate,
    -- ... other columns
FROM cost_calculations
WHERE Cost_Amount_Calculated_On > 0  -- Only insert if cost > 0
```

#### INSERT Statement - State Column Population

```sql
INSERT INTO CapsPay.Ps_Eor_Tax (
    Timecard_Header_Id,
    Timecard_Header_Void_Id,
    Tax_Type_Id,
    State,  -- ← CRITICAL: Must populate from billing Work_State
    Amount,
    Amount_Calculated_On,
    Taxable_Amount,
    Tax_Rate,
    Pay_Year_Month,
    Is_Deleted,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By,
    Update_Count
)
SELECT
    cc.Timecard_Header_Id,
    NULL AS Timecard_Header_Void_Id,
    cc.Tax_Type_Id,
    cc.State,  -- ← Populated from billing Work_State
    cc.Cost_Amount,
    cc.Cost_Amount_Calculated_On,
    cc.Taxable_Amount,
    cc.Tax_Rate,
    ps.Pay_Year_Month,
    0 AS Is_Deleted,
    GETDATE() AS Created_On,
    @P_Updated_By AS Created_By,
    GETDATE() AS Updated_On,
    @P_Updated_By AS Updated_By,
    0 AS Update_Count
FROM cost_calculations cc
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cc.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
WHERE cc.Cost_Amount_Calculated_On > 0
```

#### Validation Query - Verify State-Specific Caps

```sql
-- After running stored procedure, validate per-state caps
SELECT 
    pet.State,
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    SUM(pet.Amount_Calculated_On) AS Total_Cost_By_State,
    CASE 
        WHEN SUM(pet.Amount_Calculated_On) > 7000.01 THEN 'EXCEEDED CAP'
        WHEN SUM(pet.Amount_Calculated_On) = 7000 THEN 'AT CAP'
        ELSE 'UNDER CAP'
    END AS Cap_Status
FROM CapsPay.Ps_Eor_Tax pet
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = pet.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE pet.Tax_Type_Id = 13341
  AND ig.Eor_Id = 1
  AND YEAR(ig.Pay_Date) = 2025
  AND pet.Is_Deleted = 0
GROUP BY pet.State, ps.Eor_Employee_Id, ig.Eor_Id
HAVING SUM(pet.Amount_Calculated_On) > 7000.01  -- Should be empty if working correctly
ORDER BY Total_Cost_By_State DESC
```

### Performance Indexes (Recommended)

```sql
-- For soft delete performance
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Soft_Delete
ON CapsPay.Ps_Eor_Tax (Tax_Type_Id, Is_Deleted, Updated_On)
INCLUDE (Eor_Tax_Id, Timecard_Header_Id, State, Amount_Calculated_On)
WHERE Is_Deleted = 0;

-- For billing data collection
CREATE NONCLUSTERED INDEX IX_Billing_Tax_Collection
ON CapsPay.Tc_Timecard_Billing_Tax (Tax_Type_Id, Is_Deleted, Created_On)
INCLUDE (Timecard_Header_Id, Work_State, Amount_Billed_On, Taxable_Amount, Tax_Rate);

-- For existing cost record check
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Lookup
ON CapsPay.Ps_Eor_Tax (Timecard_Header_Id, Tax_Type_Id, Is_Deleted)
INCLUDE (Eor_Tax_Id, State)
WHERE Is_Deleted = 0;

-- For state-specific cap validation
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_State_Cap
ON CapsPay.Ps_Eor_Tax (Tax_Type_Id, State, Is_Deleted)
INCLUDE (Timecard_Header_Id, Amount_Calculated_On)
WHERE Is_Deleted = 0;
```

---

## Extended Specifications - Additional Requirements

### Performance Requirements

#### Execution Time Targets
- **Small Dataset (< 100 employees):** < 5 seconds
- **Medium Dataset (100-1,000 employees):** < 30 seconds
- **Large Dataset (> 1,000 employees):** < 200 seconds
- **Preview Mode:** No performance degradation vs Execute mode

#### Scalability Targets
- Must handle up to 10,000 employees per EOR
- Must handle up to 100 payment records per employee
- Memory usage should remain stable regardless of dataset size

### Data Quality Requirements

#### Input Validation
1. **Parameter Validation:**
   - `@P_Eor_Id`: Must be valid EOR (1 for CAPS, 3 for PAI)
   - `@P_Tax_Type_Id`: Must be 13341 for SUPPLEMENTAL FUTA BCR
   - `@P_Pay_Year`: Must be valid year (2025-2026)
   - `@P_Wage_Limit`: Must be positive decimal (typically 7000.00)
   - `@P_Updated_By`: Must be valid user ID
   - `@P_Execute_Insert`: Must be 0 or 1

2. **Data Integrity Checks:**
   - Reject NULL employee IDs
   - Reject NULL or invalid tax type IDs
   - Reject future-dated transactions beyond reasonable threshold
   - Validate state codes are CA, CT, or NY
   - Ensure billing records have positive or zero amounts

#### Error Handling
1. **Graceful Degradation:**
   - If single record fails, log error and continue processing others
   - Transaction rollback on critical errors
   - Clear error messages with record identifiers

2. **Audit Trail:**
   - All soft deletes logged with user ID and timestamp
   - All inserts logged with user ID and timestamp
   - Update count incremented on modifications
   - Created_On preserved from original billing record

### Edge Case Handling

#### Boundary Conditions
1. **Zero Dollar Payments:**
   - Billing record with $0 taxable amount
   - Should NOT create cost record
   - Should log as informational (not error)

2. **Negative Wage Corrections:**
   - Payment reversal or correction with negative amount
   - Should adjust YTD calculations correctly
   - Should allow YTD to decrease if correction is valid
   - Cost amount can be negative for reversals

3. **Extremely Large Single Payment:**
   - Single payment > $7,000 (e.g., $100,000 bonus)
   - Should cap cost at $7,000
   - Billing may exceed $7,000 depending on client cap
   - Should not cause overflow or precision errors

4. **Penny Rounding Scenarios:**
   - Tax calculations resulting in fractional cents
   - Must use DECIMAL(20,2) precision throughout
   - Rounding to 2 decimal places (ROUND function)
   - No loss or creation of money due to rounding

#### Temporal Edge Cases
1. **Year Boundary Transactions:**
   - Payment on December 31, 2025
   - Payment on January 1, 2026
   - YTD should reset at year boundary
   - Each year independent for capping purposes

2. **Late-Posted Prior Year Payments:**
   - Payment for December 2025 work posted in January 2026
   - Should count against 2025 cap (based on Pay_Year)
   - Should use 2025 tax rates
   - Pay_Year_Month determines the tax year, not posting date

3. **Future-Dated Transactions:**
   - Payments dated in future (scheduled payments)
   - Should validate date is reasonable (within current + 1 year)
   - Should process but flag for review if > 90 days future

4. **Leap Year Handling:**
   - February 29 in leap years (2024, 2028)
   - Standard date handling, no special logic needed
   - Pay_Year_Month format YYYYMM handles all dates

#### Multi-Record Edge Cases
1. **Same Employee, Multiple Records Same Day:**
   - Multiple timecards processed same date
   - Process in chronological order by Created_On timestamp
   - Running total must accumulate correctly within same day
   - Order: eor_id → eor_employee_id → timecard_header_id → Created_On

2. **Employee Moving Between Billing Pools:**
   - Q1-Q2: Employee in Pool A
   - Q3-Q4: Employee in Pool B
   - YTD cost cap follows employee across pools (same EOR)
   - Billing caps are separate per pool
   - Cost calculations must track correctly across pool changes

3. **Billing Pool Dissolution Mid-Year:**
   - Employee starts year in billing pool
   - Pool dissolved, employee assigned to single client
   - YTD from pool time must carry forward
   - Cost cap continues to apply at employee+EOR level

#### Data Quality Edge Cases
1. **NULL or Missing Employee ID:**
   - Billing record with NULL Eor_Employee_Id
   - Should reject and log error
   - Should not create cost record
   - Should not stop processing of other valid records

2. **Invalid Tax Type ID:**
   - Procedure called with wrong tax type (e.g., 999)
   - Should return 0 records
   - Should log warning
   - Should not error out

3. **Orphaned Records:**
   - Billing record without valid timecard header
   - Timecard header without valid pay sheet
   - Pay sheet without valid invoice group
   - Should be excluded from processing via INNER JOINs

### Idempotency Requirements

#### Multiple Execute Runs
1. **Re-Running Same Parameters:**
   - Run 1: Soft deletes existing + inserts new
   - Run 2: Soft deletes Run 1 results + inserts fresh
   - Result: Only latest run's records are active (Is_Deleted = 0)
   - All previous runs' records are soft deleted (Is_Deleted = 1)

2. **Audit Trail Preservation:**
   - Old records remain in database with Is_Deleted = 1
   - Update_Count incremented on each modification
   - Updated_On timestamp shows when soft deleted
   - Updated_By shows who performed the operation

3. **Data Consistency:**
   - Each run produces identical results given same billing data
   - No duplicates created
   - No data loss from previous runs (soft delete preserves)
   - Clean separation between runs


### Testing Requirements

#### Test Coverage Targets
- **Code Coverage:** > 90% of stored procedure logic
- **Scenario Coverage:** All business scenarios documented
- **Edge Case Coverage:** All edge cases listed above
- **Performance Tests:** All dataset sizes

#### Test Data Requirements
1. **Baseline Test Data:**
   - Minimum 5 employees per scenario
   - Multiple states (CA, CT, NY)
   - Multiple years (2025, 2026)
   - Both EORs (CAPS and PAI)
   - Billing pool and non-pool clients

2. **Edge Case Test Data:**
   - Zero dollar payments
   - Negative corrections
   - Large single payments (> $7,000)
   - Payments exactly at cap ($7,000)
   - Year boundary transactions
   - Same-day multiple transactions

3. **Performance Test Data:**
   - Small: 50 employees, 5 records each
   - Medium: 500 employees, 10 records each
   - Large: 5,000 employees, 20 records each

#### Test Execution Requirements
- All tests must pass with 0 failures
- Tests must be repeatable (idempotent)
- Tests must clean up after themselves
- Tests must use soft delete (not hard delete)
- Tests must run in isolated environment (TEST database)

### Monitoring and Reporting

#### Execution Metrics
1. **Per Execution:**
   - Total billing records processed
   - Total cost records inserted
   - Total existing records soft deleted
   - Execution time in seconds
   - Any errors or warnings

2. **Validation Metrics:**
   - Employees at cap count
   - Total cost amount by state
   - Total billing amount by state
   - Variance between cost and billing (should follow business rules)

3. **Audit Metrics:**
   - Records created by user
   - Records modified by user
   - Historical soft delete count
   - Data quality issues found

### Rollback and Recovery

#### Rollback Scenarios
1. **Execution Failure:**
   - If INSERT fails, ROLLBACK entire transaction
   - Soft deletes are also rolled back
   - Database returns to pre-execution state
   - Error message provided with details

2. **Manual Rollback:**
   - User can "undo" by re-running with previous data
   - Soft deleted records can be manually restored (Is_Deleted = 0)
   - Update_Count provides version history

3. **Disaster Recovery:**
   - All records preserved with audit trail
   - Point-in-time recovery possible via Updated_On
   - Can reconstruct state at any prior execution

### Documentation Requirements

#### Inline Documentation
- All parameters documented with @parameter comments
- All variables documented with inline comments
- Complex logic sections have explanatory comments
- SQL comments preserved in stored procedure

#### External Documentation
- This specification document (maintained)
- Test case documentation (Robot Framework docs)
- Business user guide (how to run procedure)
- Troubleshooting guide (common issues)

### Compliance and Security

#### Data Privacy
- SSN and PII data not logged in error messages
- Audit trail includes user ID, not user credentials
- Database access requires proper authentication
- Role-based access control (RBAC) for procedure execution

#### Regulatory Compliance
- FUTA tax compliance (IRS regulations)
- State tax compliance (CA, CT, NY regulations)
- Audit trail meets SOX requirements
- Data retention per company policy

---

## Test Case Matrix

### Category 1: Basic Wage Limit Scenarios (Tests 1-5)

| Test ID | Scenario | Employee Earnings | Expected Cost Cap | Expected Result |
|---------|----------|-------------------|-------------------|-----------------|
| TC015 | Single payment below limit | $3,500 | $3,500 | Full amount taxable |
| TC011 | Single payment exceeds limit | $10,000 | $7,000 | Capped at $7,000 |
| TC012 | Multiple payments reach limit | $2K + $3K + $2K = $7K | $7,000 | All taxable |
| TC024 | Multiple payments exceed limit | $3K + $3K + $3K + $2K | $7,000 | Last 2 payments prorated/zero |
| TC012 | YTD already at limit | Previous: $7K, New: $1.5K | $0 | No additional cost |

### Category 2: Billing Pool Scenarios (Tests 6-10)

| Test ID | Scenario | Setup | Expected Behavior |
|---------|----------|-------|-------------------|
| TC026 | Two-company pool | 60% / 40% split | Costs distributed proportionally |
| TC027 | Pool with limit split | 50% / 50%, $8K earnings | Each pays 50% of $7K cap |
| TC015 | Unequal distribution | 70% / 20% / 10% | Complex multi-party split |
| TC011 | Employee moves between pools | Pool A → Pool B mid-year | YTD follows employee |
| TC030 | Pool dissolution | Pool → Single client | YTD carries forward |

### Category 3: Edge Cases and Data Validation (Tests 11-20)

| Test ID | Scenario | Input | Expected Result |
|---------|----------|-------|-----------------|
| TC024 | Zero dollar payment | $0 taxable | No cost record created |
| TC012 | Negative correction | -$500 reversal | YTD adjusted down |
| TC026 | Extremely large payment | $100,000 | Capped at $7,000 |
| TC027 | Penny rounding | $3,333.33 + $3,333.33 + $3,333.34 | No money lost/created |
| TC015 | Multiple records same day | 2 payments same date | Processed by Created_On order |
| TC036 | NULL employee ID | NULL | Rejected, error logged |
| TC037 | Invalid tax type | Tax Type 999 | 0 records, warning logged |
| TC038 | Future-dated transaction | 90+ days future | Processed with flag |
| TC030 | Past year processing | Run for 2024 in 2025 | Only 2024 records affected |

### Category 4: Preview vs Execute Mode (Tests 21-25)

| Test ID | Scenario | Mode | Expected Result |
|---------|----------|------|-----------------|
| TC012 | Preview doesn't modify | Preview | Read-only, no changes |
| TC026 | Execute creates records | Execute | Records inserted |
| TC027 | Soft delete on execute | Execute | Old records marked deleted |
| TC015 | Preview after execute | Preview then Execute | Preview shows what's new |
| TC036 | Multiple execute runs | Execute 3x | Latest run active, others deleted |

### Category 5: Year Boundary Scenarios (Tests 26-30)

| Test ID | Scenario | Date Range | Expected Result |
|---------|----------|------------|-----------------|
| TC037 | Cross-year tracking | Dec 31 → Jan 1 | Limits reset |
| TC038 | Late-posted prior year | Dec 2024 work posted Jan 2025 | Counts against 2024 |
| TC048 | Year parameter validation | Pay_Year = 2024 | Only 2024 records |
| TC030 | Leap year handling | Feb 29, 2024 | Processes normally |
| TC024 | First day of year | Jan 1 payment | Fresh $7K limit |

### Category 6: Performance and Scalability (Tests 31-33)

| Test ID | Scenario | Dataset Size | Target Time |
|---------|----------|--------------|-------------|
| TC012 | Single employee, many records | 100 payments | < 5 seconds |
| TC026 | Many employees, few records | 1,000 employees × 5 | < 30 seconds |
| TC027 | Running total performance | Complex payment history | Optimized calculation |

### Category 7: Security and Audit (Tests 34-35)

| Test ID | Scenario | Validation | Expected Result |
|---------|----------|------------|-----------------|
| TC015 | Audit trail validation | All changes logged | User ID + timestamp |
| TC036 | Soft delete integrity | Deleted records | Excluded from calcs, preserved in DB |

### Category 8: Multi-State Scenarios (Tests 56-65) 🆕

| Test ID | Scenario | Setup | Expected Result |
|---------|----------|-------|-----------------|
| TC037 | Employee works 2 states, both under cap | CA: $5K, NY: $5K | CA cap: $5K, NY cap: $5K (separate), Total: $10K |
| TC048 | Employee exceeds cap in one state only | CA: $8K, NY: $3K | CA: $7K (capped), NY: $3K (full), Total: $10K |
| TC024 | Employee works all 3 states | CA: $3K, NY: $3K, CT: $3K | All full, Total: $9K (3 separate caps) |
| TC012 | Multi-state cap validation | CA: $7K, NY: $7K, CT: $7K | Total: $21K (not capped at $7K globally) |
| TC026 | State cap enforcement order | Process CA $4K, NY $5K, CA $5K | CA: $7K total (2nd capped at $3K), NY: $5K |
| TC027 | CA resident works in NY (CAPS) | CA resident, $8K in NY | All $8K → CA tax, capped at $7K CA |
| TC015 | Non-CA resident works CA+NY (CAPS) | CO resident, CA $5K, NY $5K | CA: $5K, NY: $5K (separate) |
| TC036 | PAI employee works multiple states | NY resident, works GA+WA | All wages → NY tax, single $7K NY cap |
| TC037 | State change mid-year | Q1-Q2: CA $4K, Q3-Q4: NY $5K | CA: $4K, NY: $5K (separate caps) |
| TC048 | Multiple states same timecard | Single TC with CA+NY work | Separate records, separate caps |

---

## Implementation Checklist

### Phase 1: Core Functionality ✅
- [x] Stored procedure created
- [x] Soft delete pre-step implemented
- [x] Preview vs Execute mode support
- [x] Basic wage limit capping logic
- [x] Chronological processing order
- [x] State-specific cap logic documented (v2.3)
- [x] SQL code samples provided (v2.3)

### Phase 2: Edge Case Handling ⏳
- [ ] Zero dollar payment handling
- [ ] Negative correction support
- [ ] Large payment validation
- [ ] Penny rounding verification
- [ ] NULL/invalid data rejection

### Phase 3: Performance Optimization ⏳
- [x] Index recommendations documented (v2.3)
- [ ] Indexes implemented in database
- [ ] Query plan analysis
- [ ] Large dataset testing (with state partitioning)
- [ ] Memory usage profiling
- [ ] Concurrent execution testing

### Phase 4: Testing ⏳
- [ ] Tests 1-20 (Basic + Edge Cases)
- [ ] Tests 21-25 (Preview/Execute)
- [ ] Tests 26-30 (Year Boundaries)
- [ ] Tests 31-33 (Performance)
- [ ] Tests 34-35 (Security/Audit)
- [x] Tests 56-65 designed (Multi-State) - v2.3
- [ ] Tests 56-65 implemented

### Phase 5: Documentation ✅
- [x] Specification document (v2.3)
- [x] Implementation guidance with SQL samples
- [x] Developer quick reference created
- [x] Code review report created
- [x] Manual verification query documented
- [ ] User guide for business users
- [ ] Troubleshooting guide
- [ ] Performance tuning guide
- [ ] Runbook for production execution

### Phase 6: Production Readiness ⏳
- [ ] Security review
- [ ] Compliance review
- [ ] Change control approval
- [ ] Deployment plan
- [ ] Rollback plan
- [ ] Post-deployment validation

---

## Known Limitations

1. **State Scope:** Only supports CA, CT, and NY states
2. **Year Scope:** Designed for 2025-2026 tax years
3. **Tax Type:** Only handles Tax Type 13341 (SUPPLEMENTAL FUTA BCR)
4. **EOR Support:** Only CAPS (1) and PAI (3)
5. **Wage Cap:** Hard-coded to $7,000 (parameter-driven but not configurable per state)

## Future Enhancements

1. **Dynamic State Support:** Add configuration table for state support
2. **Dynamic Rate Management:** Tax rate configuration table
3. **Multi-Year Processing:** Batch process multiple years in one execution
4. **Real-time Monitoring:** Dashboard for execution monitoring
5. **Automated Validation:** Post-execution validation reports
6. **Email Notifications:** Success/failure notifications to stakeholders

---

## Complete Test Case Catalog

### Overview
**Total Test Cases:** 58 (TC001 - TC058)  
**Test File:** `futa_bcr_cost_records_tests_performance_by_year.robot`  
**Last Updated:** April 13, 2026

### Test Case Numbering
All test cases have been renumbered sequentially from TC001 to TC058 with no gaps or duplicates.

### Category 1: Setup & Configuration (TC001-TC007)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC001 | Verify_Database_Connection | Verify connection to configured environment database | smoke, database |
| TC002 | Verify_Required_Tables_Exist | Verify required tables exist in database | smoke, schema |
| TC003 | Verify_Cost_Generation_Stored_Procedure_Exists | Verify the cost record generation SP exists | smoke, schema |
| TC004 | Verify_Tax_Rates_2025_CA | Verify CA tax rates for 2025 (3.7% initial, 0% after Dec 15) | configuration, tax_rates, 2025, CA |
| TC005 | Verify_Tax_Rates_2025_NY | Verify NY tax rates for 2025 (1.1% initial, 0% after Dec 15) | configuration, tax_rates, 2025, NY |
| TC006 | Verify_Tax_Rates_2025_CT | Verify CT tax rates for 2025 (0.8% initial, 0% after Dec 15) | configuration, tax_rates, 2025, CT |
| TC007 | Verify_Tax_Rates_2026_CA | Verify CA tax rates for 2026 (3.8% from Jan 1) | configuration, tax_rates, 2026, CA |

### Category 2: Core Scenarios (TC008-TC010)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC008 | Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation | YTD subject wages < $7,000 - cost record uses billing values | scenario1, cost_creation, functional |
| TC009 | Scenario2_YTD_Equals_Cap_Cost_Record_Zero_Values | YTD subject wages = $7,000 - cost record has $0 values | scenario2, cost_creation, capping, functional |
| TC010 | Scenario3_YTD_Caps_On_Current_Timecard | YTD < $7,000 but caps on current timecard - subject wages adjusted | scenario3, cost_creation, capping, functional, per_state_cap |

### Category 3: EOR Rules & Examples (TC011-TC016)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC011 | EOR_CAPS_Work_State_Calculation | CAPS EOR calculates on work state (CA/CT/NY only) except CA residents | eor_rules, CAPS, functional |
| TC012 | EOR_PAI_Resident_State_Calculation | PAI EOR calculates on resident state | eor_rules, PAI, functional |
| TC013 | Multi_Client_Cost_Cap_Per_EOR | Example 4: Multiple clients, cost capped at employee+EOR+STATE level | multi_client, cost_capping, example4, functional |
| TC014 | Jane_Doe_Example_CA_Resident_CAPS_EOR | Example 1: CA resident working multiple states for CAPS | example1, CA_resident, CAPS, multi_state |
| TC015 | Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR | Example 2: Non-CA resident working in NY for CAPS | example2, non_CA_resident, CAPS, per_state_cap |
| TC016 | John_Smith_Example_PAI_EOR_Resident_State | Example 3: NY resident working multiple states for PAI | example3, PAI, NY_resident, resident_state, home_state_cap |

### Category 4: Validation Tests (TC017-TC025)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC017 | Taxable_Gross_Continues_After_Cap | Verify Taxable_Amount continues to accumulate after cap reached | capping, taxable_gross, validation |
| ~~TC018~~ | ~~Negative_Correction_Reversal_Test~~ | ~~REMOVED - Test was incorrect~~ | ~~removed~~ |
| TC019 | Multi_EOR_Employee_Separate_Caps | Verify employee with multiple EORs has separate caps per EOR+State | multi_eor, separate_caps, validation |
| TC020 | Large_Payment_Boundary_Test | Verify single payments >$7,000 are properly capped | edge_case, boundary, large_payment, capping |
| TC021 | Payment_Processing_Order | Verify payments processed in correct chronological order | chronological, processing_order, validation |
| TC022 | Payment_Processing_Order_Variation | Verify processing order with payment date variations | chronological, processing_order, validation |
| TC023 | Multiple_Records_Same_Day | Verify multiple payments on same day processed in Created_On order | edge_case, chronological_order, same_day |
| TC024 | Year_End_Crossing | Verify year-end boundary handling (Dec 31 - Jan 1) | year_boundary, temporal, validation |
| TC025 | Validate_Cross_Year_Capping | Validate caps work correctly across year boundaries | year_boundary, capping, validation |

### Category 5: Execution Modes & Concurrency (TC026-TC031)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC026 | Concurrent_Processing_Simulation | Verify different parameter combinations execute safely | concurrency, multi_user, safety |
| TC027 | Preview_Mode_Read_Only | Verify preview mode does not modify data | preview_mode, read_only, safety |
| TC028 | Execute_Mode_Creates_Records | Verify execute mode creates cost records | execute_mode, insert, modification |
| TC029 | Soft_Delete_On_Execute | Verify execute mode performs soft delete before insert | execute_mode, soft_delete, cleanup |
| TC030 | Preview_After_Execute | Verify preview mode works correctly after execute | preview_mode, post_execute, validation |
| TC031 | Multiple_Execute_Runs_Idempotency | Verify multiple execute runs are idempotent | idempotency, consistency, repeatability |

### Category 6: Temporal & Year Boundaries (TC032-TC035)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC032 | Cross_Year_Tracking | Verify wage limits reset properly at year boundaries | year_boundary, reset, temporal |
| TC033 | Late_Posted_Prior_Year_Payment | Verify late-posted payments count against correct year | late_posting, year_attribution, temporal |
| TC034 | Leap_Year_Handling | Verify leap year dates handled correctly (Feb 29) | leap_year, date_handling, temporal |
| TC035 | First_Day_Of_Year_Processing | Verify January 1 processing starts with fresh $7,000 limit | year_start, reset, temporal |

### Category 7: Performance Tests (TC036-TC043)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC036 | Single_Employee_Many_Records_Performance | Performance test: single employee with many records | performance, scalability, single_employee |
| TC037 | Many_Employees_Performance | Performance test: many employees | performance, scalability, bulk_processing |
| TC038 | Running_Total_Performance | Performance test: running total calculations | performance, calculation, optimization |
| TC039 | Audit_Trail_Validation | Verify all INSERT operations properly logged | audit, trail, validation |
| TC040 | Soft_Delete_Integrity | Verify soft deleted records excluded from calculations | security, data_integrity, soft_delete |
| TC041 | Billing_Cost_Tax_Amount_Comparison | Compare billing vs cost tax amounts for consistency | validation, billing_cost_comparison |
| TC042 | Transaction_Rollback_On_Error | Verify transaction rolls back on error | transaction, error_handling, rollback |
| TC043 | Verify_Tax_Rate_Application_By_Date | Verify correct tax rate applied based on invoice date | validation, tax_rates, date_based |

### Category 8: Data Integrity & Validation (TC044-TC048)

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC044 | Cost_Record_After_Cap_Has_Zero_Values | Verify post-cap records have $0 calculated on and tax amount | capping, post_cap, validation, per_state_cap |
| TC045 | Validate_No_Employee_Exceeds_Cap | CRITICAL: Verify no employee exceeds $7K in ANY SINGLE state | validation, critical, data_integrity, per_state_cap |
| TC046 | Validate_Cost_Billing_Alignment | Verify cost and billing records properly aligned | validation, data_integrity |
| TC047 | Validate_All_Billing_Employees_Have_Cost_Records | Validate all billing employees have matching cost records | validation, employee_validation, data_integrity, critical |
| TC048 | Validate_Billing_Vs_Cost_Totals_With_Employee_Report | Verify billing and cost totals match with employee-level report | validation, totals, employee_report |

### Category 9: Multi-State Scenarios (TC049-TC058) 🆕

| Test ID | Test Name | Description | Tags |
|---------|-----------|-------------|------|
| TC049 | Employee_Works_Two_States_Both_Under_Cap | CRITICAL: Employee in 2 states, both under $7K cap (separate caps) | multi_state, state_cap, critical, code_review_fix |
| TC050 | Employee_Exceeds_Cap_In_One_State_Only | CRITICAL: Employee exceeds cap in one state, not another (independent) | multi_state, state_cap, critical, code_review_fix |
| TC051 | Employee_Works_All_Three_States | Employee works in all 3 BCR states (CA, CT, NY) - 3 separate caps | multi_state, state_cap, three_states |
| TC052 | Validate_Separate_Caps_Per_State | CRITICAL: Validate NO employee exceeds $7K in ANY SINGLE state | multi_state, state_cap, critical, validation |
| TC053 | State_Cap_Enforcement_Order | Verify caps enforced in chronological order per state | multi_state, state_cap, chronological |
| TC054 | CA_Resident_Works_Multiple_States_CAPS | CA resident with CAPS: all wages → CA cap | multi_state, caps_eor, ca_resident |
| TC055 | Non_CA_Resident_Works_Multiple_States_CAPS | Non-CA resident with CAPS: separate cap per work state | multi_state, caps_eor, non_ca_resident |
| TC056 | PAI_Employee_Works_Multiple_States | PAI employee: all cost in resident state only | multi_state, pai_eor, resident_state |
| TC057 | State_Change_Mid_Year | Verify state change mid-year maintains separate caps | multi_state, state_cap, temporal |
| TC058 | Multiple_States_Same_Timecard | Verify multiple states in single timecard (rare edge case) | multi_state, state_cap, edge_case |

### Test Execution Summary

**By Category:**
- Setup & Configuration: 7 tests (TC001-TC007)
- Core Scenarios: 3 tests (TC008-TC010)
- EOR Rules & Examples: 6 tests (TC011-TC016)
- Validation Tests: 9 tests (TC017-TC025)
- Execution Modes: 6 tests (TC026-TC031)
- Temporal & Year Boundaries: 4 tests (TC032-TC035)
- Performance Tests: 8 tests (TC036-TC043)
- Data Integrity: 5 tests (TC044-TC048)
- Multi-State Scenarios: 10 tests (TC049-TC058)

**By Priority:**
- CRITICAL: 4 tests (TC045, TC047, TC049, TC050, TC052)
- HIGH: 10 tests
- MEDIUM: 15 tests
- LOW: 3 tests
- Smoke/Config: 10 tests
- Performance: 8 tests
- Validation: 8 tests

**Test Execution:**
```bash
# Run all tests for 2026, CAPS EOR
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 futa_bcr_cost_records_tests_performance_by_year.robot

# Run all tests for 2025, PAI EOR
robot --variable PAY_YEAR:2025 --variable EOR_ID:3 futa_bcr_cost_records_tests_performance_by_year.robot

# Run specific category (e.g., multi-state tests)
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --include multi_state futa_bcr_cost_records_tests_performance_by_year.robot

# Run critical tests only
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --include critical futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Document Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 2.5 | April 16, 2026 | Data Analysis Team | Updated with current FUTA BCR rates from database (as of April 16, 2026), added complete rate change history for CA 2026 Record #120 with temporal tracking, added BCR Billing IDs and user tracking information |
| 2.4 | April 13, 2026 | Test Suite Update | Renumbered all test cases sequentially (TC001-TC058), added complete test case catalog, updated all test case references throughout specification |
| 2.3 | April 13, 2026 | Code Review Implementation | Added state-specific cap implementation guidance, Example 5 (multi-state employee), Category 8 test cases (TC037-TC048), SQL code samples for state partitioning, performance indexes |
| 2.2 | April 11, 2026 | Technical Team | Clarified year filtering uses `YEAR(ig.Pay_Date)` from `Pr_Invoice_Group.Pay_Date` instead of `Pay_Year_Month` for both soft delete and data collection steps |
| 2.1 | April 7, 2026 | Business Team Feedback | Updated tax rate emphasis, clarified $7,000 cap is per STATE, corrected Bill Bailey example (CO resident, removed CO work), added work state scope (CA/CT/NY only for CAPS) |
| 2.0 | April 6, 2026 | Technical Team | Enhanced with Extended Specifications |
| 1.0 | Initial | Technical Team | Initial specification |

---

*Document Version: 2.5*  
*Last Updated: April 16, 2026*  
*Status: Complete Test Case Catalog - All 58 Test Cases (TC001-TC058) | Current Rate Data Updated*

