# Sick Time Stored Procedures - Tables and Relationships Analysis

**Generated:** April 5, 2026  
**Project:** CPY-2727 - Sick Time Live Balances  
**Purpose:** Complete mapping of all tables used in sick time stored procedures and their relationships

---

## Table of Contents

1. [Core Tables Overview](#core-tables-overview)
2. [Table Relationships by Stored Procedure](#table-relationships-by-stored-procedure)
3. [Master Table Relationship Diagram](#master-table-relationship-diagram)
4. [Table Details](#table-details)

---

## Core Tables Overview

### Primary Entity Tables

| Table Name | Category | Purpose | Key Columns |
|------------|----------|---------|-------------|
| **Sick_Time_Accrual_Rule** | Configuration | Defines sick time accrual rules by jurisdiction | Rule_Id, State, City, Accrual_Rate |
| **Client_Sick_Time_Accrual_Rule** | Configuration | Client-specific sick time rule overrides | Client_Sick_Time_Accrual_Rule_Id, Client_Id, Sick_Time_Rule_Id |
| **Client_Employee_Sick_Time_Accrual** | Configuration | Employee-specific sick time configurations | Client_Employee_Sick_Time_Accrual_Id, Client_Id, Eor_Employee_Id |
| **Pool_Sick_Time_Accrual_Rule** | Configuration | Pool-based sick time rules | Pool_Sick_Time_Accrual_Rule_Id, Client_Sick_Time_Pool_Id |
| **Pool_Employee_Sick_Time_Accrual** | Configuration | Pool employee-specific configurations | Pool_Employee_Sick_Time_Accrual_Id, Eor_Employee_Id |
| **Sick_Time_Accrual_Processed_Data** | Processing | Main sick time balance tracking (client-based) | Employee_Accrual_Id, Client_Id, Eor_Employee_Id, Rule_Id |
| **Pool_Sick_Time_Accrual_Processed_Data** | Processing | Sick time balance tracking (pool-based) | Pool_Accrual_Id, Client_Sick_Time_Pool_Id, Eor_Employee_Id |
| **Sick_Time_Accrual_Processed_History_Data** | History | Historical snapshots of sick time balances | Processeed_History_Id, Client_Id, Eor_Employee_Id |
| **Pool_Sick_Time_Accrual_Processed_History_Data** | History | Historical snapshots (pool-based) | Pool_Processeed_History_Id, Client_Sick_Time_Pool_Id |
| **Sick_Time_Accrual_Caps_Weekly_Data** | Weekly Processing | Weekly work data for accrual calculations | Accrual_Data_Id, Client_Id, Eor_Employee_Id |
| **Sick_Time_Pay_Sheet** | **New - CPY-2727** | Links pay sheets to history records | Pay_Sheet_Id, Sick_Time_Processed_History_Id |
| **Sick_Time_Data** | Transactional | Raw sick time work/usage data | Client_Id, Eor_Employee_Id, Timecard_Gross_Id |
| **Sick_Time_Audit** | Audit | Audit trail for sick time processing | Invoice_Groups, Run_On, Run_By |
| **Sick_Time_City_Zip_Code_Mapping** | Configuration | Maps zip codes to cities for jurisdiction rules | State, City, Zip_From, Zip_To |

### Supporting Entity Tables

| Table Name | Category | Purpose | Relationship |
|------------|----------|---------|--------------|
| **Ps_Pay_Sheet** | Payroll | Employee pay sheet records | Links to Invoice_Group, Employee |
| **Pr_Invoice_Group** | Invoicing | Invoice group header | Parent of invoices |
| **Pr_Invoice** | Invoicing | Invoice records | Child of Invoice_Group |
| **Tc_Timecard_Header** | Timecards | Timecard header | Links to Pay_Sheet, Batch |
| **Tc_Timecard_Gross** | Timecards | Gross pay line items | Child of Timecard_Header |
| **Tc_Timecard_Day** | Timecards | Daily timecard entries | Child of Timecard_Header |
| **Tc_Timecard_Header_Adjustment** | Timecards | Adjustment/void flags | Links to Timecard_Header |
| **Pa_Batch** | Batch Processing | Batch records | Links to Invoice, Project |
| **Cl_Client** | Clients | Client master data | Has sick time configuration flags |
| **Cl_Client_Sick_Time_Pool** | Clients | Client sick time pool configuration | Pools multiple clients |
| **Cl_Project** | Clients | Project records | Links Client to Batches |
| **Cl_Project_Location** | Clients | Project location details | Defines work state/city |
| **Em_Project_Employee** | Employees | Project-employee assignments | Links employees to projects |
| **Eor_Employee** | Employees | Employee master data | Employee identifier |
| **Em_Occupation** | Employees | Occupation assignments | Links to Schedule_Occupation |
| **Hg_Schedule_Occupation** | Hierarchy | Occupation schedules | Determines exempt status |
| **Hg_Contract** | Hierarchy | Contract records | Contains Is_Do_Not_Show_Sick_Time flag |
| **Su_Location** | System | Location master data | Location details and codes |
| **Pr_Pay_Type** | Payroll | Pay type definitions | Flags: Is_Sicktime_Accrual, Is_Sick_Pay |
| **Tc_Expense** | Timecards | Expense entries | Alternative work location source |
| **Tc_Other_Pay** | Timecards | Other pay entries | Alternative work location source |
| **Tc_Timecard_Billing_Fee** | Billing | Billing fees | Deleted during GTN delete |
| **Tc_Timecard_Billing_Tax** | Billing | Billing taxes | Deleted during GTN delete |
| **Ps_Eor_Tax** | Payroll | EOR taxes | Deleted during GTN delete |
| **Tc_Timecard_Billing_Workers_Comp** | Billing | Workers compensation | Deleted during GTN delete |
| **Tc_Timecard_Billing_Deduction** | Billing | Deductions | Deleted during GTN delete |
| **Ps_Deduction** | Payroll | Pay sheet deductions | Deleted during GTN delete |
| **Eo_Eor_Employee_Garnishment_Credit** | Payroll | Garnishment credits | Deleted during GTN delete |
| **Vacation_Accrual_Process_Data** | Accruals | Vacation accrual data | Deleted during GTN delete |
| **Migrated_Employees_Sick_Time_Eligibility_Data** | Configuration | Migrated employee eligibility | Tracks rehire status |
| **vw_Tc_Timecard_Gross** | View | Timecard gross view | View over Tc_Timecard_Gross |
| **Vw_Timecard_Billing** | View | Timecard billing view | View over billing tables |

---

## Table Relationships by Stored Procedure

### 1. usp_update_sick_time_hours

**Purpose:** Updates sick time hours on timecard gross lines based on exempt/non-exempt logic

**Tables Used:**
- **Tc_Timecard_Header** (READ/UPDATE) - Main timecard header
  - Updates: `Is_Sick_Time_Accrual`
- **Tc_Timecard_Gross** / **vw_Tc_Timecard_Gross** (READ/UPDATE) - Timecard gross lines
  - Updates: `Sick_Time_Hours`, `Is_Pay_Type_Sick_Time_Accrual`, `Is_Sick_Pay`
- **Pa_Batch** (READ) - Batch information
- **Cl_Project** (READ) - Project details
- **Cl_Client** (READ) - Client configuration
  - Checks: `Is_Sick_Time_Accrual`, `Is_Active`
- **Pr_Pay_Type** (READ) - Pay type flags
  - Checks: `Is_Sicktime_Accrual`, `Is_Sick_Pay`
- **Tc_Timecard_Day** (READ) - Day-level timecard data
- **Hg_Schedule_Occupation** (READ) - Occupation details for exempt determination
- **Hg_Contract** (READ) - Contract details

**Key Relationships:**
```
Batch → Timecard_Header → Timecard_Gross
Batch → Project → Client
Timecard_Header → Timecard_Day
Timecard_Gross → Pay_Type
Timecard_Gross → Schedule_Occupation
```

---

### 2. usp_sick_time_process_Chicago

**Purpose:** Processes Chicago sick leave (IL CHICAGO PAID LEAVE, IL CHICAGO PAID SICK LEAVE)

**Tables Used:**

**Configuration:**
- **Sick_Time_Accrual_Rule** (READ) - Base rules
  - Filter: `Rule_Name IN ('IL CHICAGO PAID LEAVE','IL CHICAGO PAID SICK LEAVE')`
- **Client_Sick_Time_Accrual_Rule** (READ) - Client overrides
- **Client_Employee_Sick_Time_Accrual** (READ) - Employee-specific rules
- **Pool_Sick_Time_Accrual_Rule** (READ) - Pool rules
- **Sick_Time_City_Zip_Code_Mapping** (READ/TEMP) - Zip code mapping

**Processing:**
- **Sick_Time_Accrual_Processed_Data** (READ/UPDATE) - Main processing table
  - Updates: Balances, eligibility, worked hours, dates
- **Pool_Sick_Time_Accrual_Processed_Data** (READ/UPDATE) - Pool processing
- **Sick_Time_Accrual_Caps_Weekly_Data** (READ/UPDATE/INSERT) - Weekly tracking
- **Sick_Time_Accrual_Processed_History_Data** (INSERT) - Historical snapshots
- **Pool_Sick_Time_Accrual_Processed_History_Data** (INSERT) - Pool historical snapshots
- **Sick_Time_Pay_Sheet** (INSERT) - **NEW TABLE** - Pay sheet linkage
- **Sick_Time_Audit** (INSERT) - Audit logging

**Payroll/Timecard:**
- **Ps_Pay_Sheet** (READ) - Pay sheets
- **Pr_Invoice_Group** (READ) - Invoice groups
- **Tc_Timecard_Header** (READ/UPDATE) - Timecards
  - Updates: `Is_Sick_Time_Processed`
- **Tc_Timecard_Gross** (READ/UPDATE) - Gross lines
  - Updates: `Sick_Time_Hours`
- **Tc_Timecard_Header_Adjustment** (READ) - Adjustments
- **Pa_Batch** (READ) - Batches
- **Cl_Project** (READ) - Projects
- **Cl_Client** (READ) - Clients
- **Cl_Client_Sick_Time_Pool** (READ) - Client pools
- **Cl_Project_Location** (READ) - Work locations
- **Su_Location** (READ) - Location master
- **Em_Project_Employee** (READ) - Employee assignments
- **Em_Occupation** (READ) - Occupations
- **Hg_Schedule_Occupation** (READ) - Schedule occupations
- **Pr_Pay_Type** (READ) - Pay types
- **Migrated_Employees_Sick_Time_Eligibility_Data** (READ) - Migration data
- **API_Log** (INSERT) - Error logging

**Calls Sub-Procedures:**
- `usp_get_sick_time_data_for_weekly_processing_chicago`
- `usp_sick_time_calculations_Chicago` (implied but not in list - may be part of main calculations)

**Key Relationships:**
```
Invoice_Group → Pay_Sheet → Timecard_Header → Timecard_Gross
Project → Client → Client_Sick_Time_Pool
Client → Client_Sick_Time_Accrual_Rule → Sick_Time_Accrual_Rule
Employee → Client_Employee_Sick_Time_Accrual → Sick_Time_Accrual_Rule
Sick_Time_Accrual_Processed_Data ← Sick_Time_Accrual_Processed_History_Data
Pay_Sheet ← Sick_Time_Pay_Sheet → Sick_Time_Accrual_Processed_History_Data
```

---

### 3. usp_sick_time_process_west_hollywood

**Purpose:** Processes West Hollywood sick leave rules

**Tables Used:**
Same structure as `usp_sick_time_process_Chicago` but with different rule filters:
- **Sick_Time_Accrual_Rule** filter: `Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave','CA SICK TIME')`
- Uses hardcoded zip codes: 90046, 90048, 90069
- Filters by location code: `Loc_Code = 'CA-WEHO'`

**Calls Sub-Procedures:**
- `usp_get_sick_time_data_for_weekly_processing_west_hollywood`
- `usp_sick_time_calculations_west_hollywood`

**Key Differences:**
- Specific to CA state
- Uses Su_Location.Loc_Code for filtering
- Different rule names for West Hollywood jurisdiction

---

### 4. usp_sick_time_process

**Purpose:** Processes regular/standard sick time rules (non-Chicago, non-West Hollywood)

**Tables Used:**
All tables from Chicago/West Hollywood procedures, with different filters:
- **Sick_Time_Accrual_Rule** filter: Excludes specific rules
  - `NOT IN ('CA SB 95','CA SB 95 VARIABLE','CA SB 114','CA SB 114 VARIABLE','CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave','SF PUBLIC HEALTH EMERGENCY LEAVE','IL CHICAGO PAID LEAVE','IL CHICAGO PAID SICK LEAVE')`

**Calls Sub-Procedures:**
- `usp_get_sick_time_data_for_weekly_processing`
- `usp_sick_time_calculations`

**Additional Tables:**
- **Migrated_Employees_Sick_Time_Eligibility_Data** (READ) - Tracks migrated employees

---

### 5. usp_general_sick_time

**Purpose:** Processes general sick time rule (non-jurisdictional)

**Tables Used:**

**Configuration:**
- **Sick_Time_Accrual_Rule** (READ)
  - Filter: `Rule_Name = 'GENERAL SICK TIME'`
- **Client_Sick_Time_Accrual_Rule** (READ)
- **Client_Employee_Sick_Time_Accrual** (READ)

**Processing:**
- **Sick_Time_Data** (READ/INSERT/UPDATE) - Raw sick time data
  - Inserts: New timecard gross sick time entries
  - Updates: `Is_Expired`, `Is_Processed`, `Days_Gap`
- **Sick_Time_Accrual_Processed_Data** (READ/UPDATE/INSERT)
  - Updates: Existing balances
  - Inserts: New employee records
- **Sick_Time_Accrual_Processed_History_Data** (INSERT)
- **Sick_Time_Audit** (INSERT)

**Payroll/Timecard:**
- **Ps_Pay_Sheet** (READ)
- **Pr_Invoice_Group** (READ)
- **Tc_Timecard_Header** (READ)
- **Pa_Batch** (READ)
- **Cl_Project** (READ)
- **Cl_Client** (READ)
  - Filter: `Client_Sick_Time_Pool_Id IS NULL`
- **vw_Tc_Timecard_Gross** (READ)
- **Tc_Timecard_Header_Adjustment** (READ)
- **Pr_Pay_Type** (READ)

**Key Logic:**
- Uses `Sick_Time_Data` table for granular tracking
- Calculates `Days_Gap` between work periods
- Handles rehire scenarios
- Marks expired data based on rehire gaps

---

### 6. usp_general_pool_sick_time

**Purpose:** Processes general sick time for pooled clients

**Tables Used:**

**Configuration:**
- **Sick_Time_Accrual_Rule** (READ)
  - Filter: `Rule_Name = 'GENERAL SICK TIME'`
- **Pool_Sick_Time_Accrual_Rule** (READ)
  - Excludes: `'CA SB 95', 'CA SB 95 VARIABLE'`
- **Pool_Employee_Sick_Time_Accrual** (READ)

**Processing:**
- **Sick_Time_Data** (READ/INSERT/UPDATE) - Raw data
- **Pool_Sick_Time_Accrual_Processed_Data** (READ/UPDATE/INSERT) - Main processing
- **Pool_Sick_Time_Accrual_Processed_History_Data** (INSERT) - History
- **Sick_Time_Audit** (INSERT)

**Payroll/Timecard:**
- Same as `usp_general_sick_time` but filters by:
  - `Client_Sick_Time_Pool_Id IS NOT NULL`

**Key Differences:**
- Works with pool-based clients
- Uses `Pool_Sick_Time_Accrual_Processed_Data` instead of `Sick_Time_Accrual_Processed_Data`
- Uses `Client_Sick_Time_Pool_Id` as primary client identifier

---

### 7. usp_get_sick_time_data_for_weekly_processing_chicago

**Purpose:** Retrieves and prepares weekly work data for Chicago sick time calculations

**Tables Used:**

**Primary Data Source:**
- **Tc_Timecard_Gross** (READ) - Work hours data
- **Tc_Timecard_Header** (READ)
  - Filter: `Is_Sick_Time_Processed = 0`
- **Ps_Pay_Sheet** (READ)
- **Tc_Timecard_Header_Adjustment** (READ)

**Configuration:**
- **Sick_Time_Accrual_Rule** (READ)
  - Filter: `Rule_Name = 'IL CHICAGO PAID LEAVE'`
- **Sick_Time_City_Zip_Code_Mapping** (READ)

**Supporting:**
- **Pa_Batch** (READ)
- **Cl_Project** (READ)
- **Cl_Client** (READ)
- **Cl_Project_Location** (READ) - For state/zip determination
- **Su_Location** (READ) - Location code
- **Pr_Pay_Type** (READ)
- **Em_Occupation** (READ)
- **Hg_Schedule_Occupation** (READ) - Exempt determination

**Creates Temp Table:**
- `#zz_hourly_cards_list` - Aggregated work data

**Filters:**
- Specific zip codes via city mapping
- State matching via Sick_Time_City_Zip_Code_Mapping
- Timecard types (5 vs non-5)
- Pay types: sicktime_accrual and sick_pay

---

### 8. usp_get_sick_time_data_for_weekly_processing_west_hollywood

**Purpose:** Retrieves weekly work data for West Hollywood sick time

**Tables Used:**
Same as Chicago version with filters:
- Location filter: `Loc_Code = 'CA-WEHO'`
- Zip codes: 90046, 90048, 90069
- State: `Work_State = 'CA'`
- Rule names: West Hollywood specific rules

**Additional:**
- **Sick_Time_Accrual_Caps_Weekly_Data** (READ/UPDATE) - Updates for rehire gaps
- **Sick_Time_Accrual_Processed_Data** (READ) - Previous processed data
- **Pool_Sick_Time_Accrual_Processed_Data** (READ) - Pool processed data

---

### 9. usp_sick_time_calculations_west_hollywood

**Purpose:** Performs accrual calculations for West Hollywood

**Tables Used:**

**Processing:**
- **Sick_Time_Accrual_Caps_Weekly_Data** (READ/UPDATE) - Weekly data source
  - Updates: `Total_Worked_Days`, `first_worked_date`, `Rehire_Date`
- **Sick_Time_Accrual_Processed_Data** (READ/UPDATE/INSERT)
  - Updates: All balance fields
  - Inserts: New employee records
- **Pool_Sick_Time_Accrual_Processed_Data** (READ/UPDATE/INSERT)
- **Sick_Time_Accrual_Processed_History_Data** (INSERT)
- **Pool_Sick_Time_Accrual_Processed_History_Data** (INSERT)
- **Sick_Time_Pay_Sheet** (INSERT) - **NEW TABLE**

**Supporting:**
- **Cl_Client** (READ)
- **Cl_Client_Sick_Time_Pool** (READ)
- **Ps_Pay_Sheet** (READ) - From temp table #tmp_paysheet
- **Eor_Employee** (READ) - From temp table

**Temp Tables Created:**
- `#tmp_int_data` - Intermediate calculation data
- `#tmp_sick_data` - Aggregated sick time data
- `#tmp_aagrt` - Aggregated rule data
- `#tmp_final_data` - Final calculated values
- `#tmp_final_raw_data` - Raw final data

---

### 10. usp_get_sick_time_data_for_weekly_processing

**Purpose:** Retrieves weekly work data for regular sick time processing

**Tables Used:**
Similar to West Hollywood but excludes:
- Location filter: `Loc_Code != 'CA-WEHO'`
- Rule exclusions: Chicago rules excluded via `#tmp_exculde_zip`
- Uses `Sick_Time_City_Zip_Code_Mapping` for city determination

**Additional:**
- **Sick_Time_City_Zip_Code_Mapping** (READ) - Zip to city mapping
- Hardcoded employee exclusions for specific Eor_Employee_Ids (BMP Corp)

---

### 11. usp_sick_time_calculations

**Purpose:** Performs accrual calculations for regular sick time

**Tables Used:**
Identical structure to `usp_sick_time_calculations_west_hollywood`

**Key Operations:**
- Updates existing `Sick_Time_Accrual_Processed_Data` records
- Inserts new employee records
- Creates history snapshots in `Sick_Time_Accrual_Processed_History_Data`
- **Inserts into Sick_Time_Pay_Sheet** linking pay sheets to history

**Complex Calculations:**
- Accrual calculations with caps
- Carry-over logic
- Rehire resets
- Front-load handling
- Pool vs client-based logic

---

### 12. usp_gtn_delete_taxes_fees_by_invg

**Purpose:** Deletes taxes, fees, and related data when invoice group GTN is deleted

**Tables Used:**

**Pay Sheet:**
- **Ps_Pay_Sheet** (READ) - Pay sheets for invoice group

**Billing/Taxes:**
- **Vw_Timecard_Billing** (READ) - Billing view
- **Tc_Timecard_Billing_Fee** (UPDATE) - Soft delete
- **Tc_Timecard_Billing_Tax** (UPDATE) - Soft delete
- **Ps_Eor_Tax** (UPDATE) - Soft delete
- **Tc_Timecard_Billing_Workers_Comp** (UPDATE) - Soft delete
- **Tc_Timecard_Billing_Deduction** (UPDATE) - Soft delete

**Deductions:**
- **Ps_Deduction** (UPDATE) - Soft delete
- **Eo_Eor_Employee_Garnishment_Credit** (UPDATE) - Soft delete

**Accruals:**
- **Vacation_Accrual_Process_Data** (UPDATE) - Soft delete
- **Sick_Time_Pay_Sheet** (UPDATE) - **Soft delete** - Sets `Is_Deleted = 1`

**Supporting:**
- **Tc_Timecard_Header** (READ)
- **Tc_Timecard_Header_Adjustment** (READ)
- **Pa_Batch** (READ) - For batch fees
- **Pr_Invoice** (READ)

**Key Operation:**
- Marks all related sick time pay sheet records as deleted when GTN is deleted
- Ensures data integrity during void/adjustment operations

---

### 13. usp_checkstub_sick_time

**Purpose:** Retrieves sick time balance data for check stub display

**Tables Used:**

**History Data:**
- **Sick_Time_Accrual_Processed_History_Data** (READ) - Historical balances
  - Reads most recent history before pay date
- **Pool_Sick_Time_Accrual_Processed_History_Data** (READ) - Pool historical balances
- **Sick_Time_Pay_Sheet** (READ) - **NEW TABLE** - Links pay sheet to history

**Configuration:**
- **Sick_Time_Accrual_Rule** (READ) - Rule definitions
- **Client_Sick_Time_Accrual_Rule** (READ) - Client overrides
- **Client_Employee_Sick_Time_Accrual** (READ) - Employee overrides
- **Cl_Client_Sick_Time_Pool** (READ) - Pool configuration
- **Pool_Sick_Time_Accrual_Rule** (READ) - Pool rules
- **Pool_Employee_Sick_Time_Accrual** (READ) - Pool employee rules
- **Sick_Time_City_Zip_Code_Mapping** (READ) - City/zip mapping

**Payroll:**
- **Ps_Pay_Sheet** (READ)
- **Pr_Invoice_Group** (READ)
- **Pr_Invoice** (READ)
- **Pa_Batch** (READ)
- **Cl_Project** (READ)
- **Cl_Client** (READ)
- **Tc_Timecard_Header** (READ)
- **Tc_Timecard_Gross** (READ)
- **Hg_Contract** (READ) - Check `Is_Do_Not_Show_Sick_Time`
- **Tc_Expense** (READ) - For work states
- **Tc_Other_Pay** (READ) - For work states
- **Cl_Project_Location** (READ)
- **Su_Location** (READ)
- **Pr_Pay_Type** (READ) - Filter for pay type '675' (SF Public Health)

**Key Logic:**
1. Checks if sick time should be suppressed via contract flag
2. Determines work states from gross, expense, and other pay
3. Maps zip codes to cities
4. Retrieves current balance from `Sick_Time_Pay_Sheet` linkage
5. Falls back to most recent history if no pay sheet link exists
6. Handles multiple jurisdiction balances (up to 3)
7. Handles COVID sick time separately
8. Handles SF Public Health Emergency Leave (pay type 675)

**Returns:**
- Up to 3 jurisdictions per check stub
- Accrued hours, taken hours, available balance
- COVID sick time balances
- SF Public Health balances

---

### 14. usp_checkstub_sick_balance

**Purpose:** Simplified version of usp_checkstub_sick_time for balance retrieval

**Tables Used:**
Subset of `usp_checkstub_sick_time`:
- **Sick_Time_Accrual_Processed_History_Data** (READ)
- **Pool_Sick_Time_Accrual_Processed_History_Data** (READ)
- **Sick_Time_Pay_Sheet** (READ) - **NEW TABLE**
- **Sick_Time_Accrual_Rule** (READ)
- **Client_Sick_Time_Accrual_Rule** (READ)
- **Client_Employee_Sick_Time_Accrual** (READ)
- **Pool_Sick_Time_Accrual_Rule** (READ)
- **Pool_Employee_Sick_Time_Accrual** (READ)
- **Cl_Client_Sick_Time_Pool** (READ)
- **Ps_Pay_Sheet** (READ)
- **Pr_Invoice_Group** (READ)
- **Pr_Invoice** (READ)
- **Pa_Batch** (READ)
- **Cl_Project** (READ)
- **Cl_Client** (READ)

**Key Differences:**
- Accepts both `@P_Pay_Sheet_Id` and `@P_Invoice_Group_ID`
- Focuses on balance calculation only
- Does not process work state mapping from gross/expense
- Uses temp table `#tworking1` (assumed from caller)

---

## Master Table Relationship Diagram

### Entity Relationship Model

```
┌─────────────────────────────────────────────────────────────────────┐
│                      CONFIGURATION LAYER                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Sick_Time_Accrual_Rule (Base Rules)                              │
│         ↑                                                           │
│         │ (Rule_Id)                                                │
│         ├───→ Client_Sick_Time_Accrual_Rule (Client Overrides)    │
│         │         ↑ (Client_Id)                                    │
│         │         │                                                 │
│         ├───→ Client_Employee_Sick_Time_Accrual (Emp Overrides)   │
│         │         ↑ (Client_Id, Eor_Employee_Id)                  │
│         │         │                                                 │
│         └───→ Pool_Sick_Time_Accrual_Rule (Pool Rules)            │
│                   ↑ (Client_Sick_Time_Pool_Id)                     │
│                   │                                                 │
│                   └───→ Pool_Employee_Sick_Time_Accrual           │
│                           (Pool Employee Overrides)                │
│                                                                     │
│  Sick_Time_City_Zip_Code_Mapping (Geography)                      │
│         │ (Sick_Rule_Id → Rule_Id)                                │
└─────────┼───────────────────────────────────────────────────────────┘
          │
          ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      PROCESSING LAYER                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Sick_Time_Data (Transactional)                                    │
│         │ (Timecard_Gross_Id, Client_Id, Eor_Employee_Id)         │
│         ↓                                                           │
│  Sick_Time_Accrual_Caps_Weekly_Data (Weekly Aggregation)          │
│         │ (Client_Id, Eor_Employee_Id, Work_State, City)          │
│         ↓                                                           │
│  ┌──────────────────────────┬──────────────────────────┐          │
│  ↓                          ↓                          │          │
│  Sick_Time_Accrual_        Pool_Sick_Time_Accrual_    │          │
│  Processed_Data            Processed_Data              │          │
│  (Client-based balances)   (Pool-based balances)      │          │
│  (Employee_Accrual_Id)     (Pool_Accrual_Id)          │          │
│         │                          │                   │          │
│         ↓                          ↓                   │          │
│  Sick_Time_Accrual_        Pool_Sick_Time_Accrual_    │          │
│  Processed_History_Data    Processed_History_Data     │          │
│  (Processeed_History_Id)   (Pool_Processeed_History_Id)          │
│         │                          │                              │
│         └──────────┬───────────────┘                              │
│                    ↓                                               │
│          ╔═══════════════════════════╗                            │
│          ║ Sick_Time_Pay_Sheet       ║ ← NEW (CPY-2727)          │
│          ║ (Pay Sheet Linkage)       ║                            │
│          ╚═══════════════════════════╝                            │
│                    │ (Pay_Sheet_Id, Sick_Time_Processed_History_Id) │
└────────────────────┼───────────────────────────────────────────────┘
                     │
                     ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      PAYROLL LAYER                                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Pr_Invoice_Group                                                  │
│         │ (Invoice_Group_Id)                                       │
│         ├───→ Pr_Invoice (Invoice_Id)                             │
│         │         │                                                 │
│         │         └───→ Pa_Batch (Batch_Id)                        │
│         │                   │                                       │
│         │                   ├───→ Tc_Timecard_Header               │
│         │                   │         │ (Timecard_Header_Id)       │
│         │                   │         ├───→ Tc_Timecard_Gross     │
│         │                   │         ├───→ Tc_Timecard_Day       │
│         │                   │         ├───→ Tc_Timecard_Header_Adjustment │
│         │                   │         └───→ Tc_Expense, Tc_Other_Pay │
│         │                   │                                       │
│         │                   └───→ Project → Client                 │
│         │                                                           │
│         └───→ Ps_Pay_Sheet (Pay_Sheet_Id)                         │
│                   │ (Links to Eor_Employee, Invoice_Group)         │
│                   ├───→ Ps_Deduction                               │
│                   ├───→ Ps_Eor_Tax                                 │
│                   └───→ **Sick_Time_Pay_Sheet** ← Links to history│
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Table Details

### Configuration Tables

#### Sick_Time_Accrual_Rule
**Purpose:** Master sick time rule definitions by jurisdiction  
**Key Columns:**
- `Rule_Id` (PK)
- `Rule_Name` - E.g., 'CA SICK TIME', 'IL CHICAGO PAID LEAVE'
- `State` - 2-letter state code
- `City` - City name for city-specific rules
- `Accrual_Rate` - Hours accrued per hours worked
- `Accrual_Min_Hours` - Minimum hours to accrue
- `Max_Accrual_Per_Year` - Annual accrual cap
- `Balance_Carry_Over_Cap` - Maximum carry-over to next year
- `Available_Balance_Cap` - Maximum available balance
- `Is_Balance_Carry_Over` - Allow carry-over flag
- `Rehired_Days` - Days threshold for rehire reset
- `Wait_Period_Days` - Waiting period before eligibility
- `Is_Show_On_Check_Stub` - Display on check stub flag
- `Effective_Date` - Rule effective date
- `Is_Active`, `Is_Deleted` - Status flags

**Referenced By:**
- Client_Sick_Time_Accrual_Rule.Sick_Time_Rule_Id
- Client_Employee_Sick_Time_Accrual.Sick_Time_Rule_Id
- Pool_Sick_Time_Accrual_Rule.Sick_Time_Rule_Id
- Sick_Time_Accrual_Processed_Data.Rule_Id

---

#### Client_Sick_Time_Accrual_Rule
**Purpose:** Client-specific overrides to base sick time rules  
**Key Columns:**
- `Client_Sick_Time_Accrual_Rule_Id` (PK)
- `Client_Id` (FK → Cl_Client)
- `Sick_Time_Rule_Id` (FK → Sick_Time_Accrual_Rule)
- Overridable fields: All accrual parameters
- `Front_Load_All_Employees` - Front-load hours to all employees
- `Is_Force_Eligibility` - Force eligibility regardless of work hours

**Relationship:**
- Many-to-One with Cl_Client
- Many-to-One with Sick_Time_Accrual_Rule
- Overrides standard rule parameters for specific client

---

#### Client_Employee_Sick_Time_Accrual
**Purpose:** Employee-specific sick time configurations  
**Key Columns:**
- `Client_Employee_Sick_Time_Accrual_Id` (PK)
- `Client_Id` (FK → Cl_Client)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Sick_Time_Rule_Id` (FK → Sick_Time_Accrual_Rule)
- `Max_Accrual_Per_Year` - Employee-specific cap
- `Available_Balance_Cap` - Employee-specific balance cap
- `Front_Load_Hours` - Front-loaded hours for employee
- `Is_Apply_Sick_Time` - Apply sick time flag
- `Is_Force_Eligibility` - Force eligibility flag

**Relationship:**
- Many-to-One with Cl_Client
- Many-to-One with Eor_Employee
- Highest priority override (Employee > Client > Standard)

---

#### Pool_Sick_Time_Accrual_Rule
**Purpose:** Sick time rules for client pools  
**Key Columns:**
- `Pool_Sick_Time_Accrual_Rule_Id` (PK)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Sick_Time_Rule_Id` (FK → Sick_Time_Accrual_Rule)
- Same overridable parameters as client rules

**Relationship:**
- Many-to-One with Cl_Client_Sick_Time_Pool
- Multiple clients can share a pool
- Pool rules apply to all clients in the pool

---

#### Pool_Employee_Sick_Time_Accrual
**Purpose:** Employee-specific overrides within a sick time pool  
**Key Columns:**
- `Pool_Employee_Sick_Time_Accrual_Id` (PK)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Sick_Time_Rule_Id` (FK → Sick_Time_Accrual_Rule)
- Same employee-specific overrides

---

#### Sick_Time_City_Zip_Code_Mapping
**Purpose:** Maps zip code ranges to cities for jurisdiction determination  
**Key Columns:**
- `Sick_Time_City_Zip_Code_Mapping_Id` (PK)
- `Sick_Rule_Id` (FK → Sick_Time_Accrual_Rule.Rule_Id)
- `State` - 2-letter state code
- `City` - City name
- `Zip_From`, `Zip_To` - Zip code range
- `Effective_Date` - Mapping effective date
- `Is_Deleted` - Soft delete flag

**Usage:**
- Determines city for sick time rule application
- Used in joins: `WHERE Zip BETWEEN Zip_From AND Zip_To`

---

### Processing Tables

#### Sick_Time_Accrual_Processed_Data
**Purpose:** Current sick time balances for employees (client-based)  
**Key Columns:**
- `Employee_Accrual_Id` (PK)
- `Client_Id` (FK → Cl_Client)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Rule_Id` (FK → Sick_Time_Accrual_Rule)
- `Work_State`, `City` - Jurisdiction
- `Total_Worked_Hours` - Cumulative worked hours
- `Total_Sick_Time_Availble` - Current year accrual
- `Total_Sick_Time_Taken` - Hours taken
- `prev_year_sick_time_available` - Carried over from previous year
- `Last_Worked_Date`, `Last_Paid_Date` - Tracking dates
- `Last_Run_Date` - Last calculation date
- `Num_Worked_Days` - Days worked count
- `Is_Eligible` - Eligibility flag
- `Partial_Hours` - Partial accrual hours
- `First_Worked_Date`, `Rehire_Date` - Employment dates
- `All_Years_Worked_Hours` - Historical total
- `Is_Deleted` - Soft delete
- `Processed_Week_Number` - Week tracking
- `Am_Customer_Num` - Customer number for certain rules
- `Is_Covid_Sick_Time` - COVID sick time flag
- `Pay_Type_Id` - Specific pay type (e.g., SF Public Health)
- `Employee_Work_Type`, `Verbiage` - Display information

**Unique Key:**
- (Client_Id, Eor_Employee_Id, Rule_Id, Work_State, City, Is_Deleted=0)

**Operations:**
- UPDATE: During weekly processing and invoice group processing
- INSERT: When employee first qualifies for sick time
- Never physically deleted (soft delete only)

---

#### Pool_Sick_Time_Accrual_Processed_Data
**Purpose:** Current sick time balances (pool-based)  
**Key Columns:**
- `Pool_Accrual_Id` (PK)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Rule_Id` (FK → Sick_Time_Accrual_Rule)
- All other columns same as Sick_Time_Accrual_Processed_Data

**Unique Key:**
- (Client_Sick_Time_Pool_Id, Eor_Employee_Id, Rule_Id, Work_State, City, Is_Deleted=0)

---

#### Sick_Time_Accrual_Processed_History_Data
**Purpose:** Immutable historical snapshots of sick time balances  
**Key Columns:**
- `Processeed_History_Id` (PK) - Unique identifier
- All columns from Sick_Time_Accrual_Processed_Data
- `Updated_On`, `Updated_By` - Audit fields

**Operations:**
- INSERT ONLY - Never updated or deleted
- Created every time Sick_Time_Accrual_Processed_Data is updated
- **Linked to pay sheets via Sick_Time_Pay_Sheet** (NEW)

**Purpose in CPY-2727:**
- Provides point-in-time balance for check stub reprints
- Ensures consistent balance display across reprints
- Linked to pay sheet for fast retrieval

---

#### Pool_Sick_Time_Accrual_Processed_History_Data
**Purpose:** Historical snapshots (pool-based)  
**Key Columns:**
- `Pool_Processeed_History_Id` (PK)
- All columns from Pool_Sick_Time_Accrual_Processed_Data
- Same behavior as Sick_Time_Accrual_Processed_History_Data

---

#### Sick_Time_Accrual_Caps_Weekly_Data
**Purpose:** Weekly work data aggregation for accrual calculations  
**Key Columns:**
- `Accrual_Data_Id` (PK)
- `Client_Id` (FK → Cl_Client)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Rule_Id` (FK → Sick_Time_Accrual_Rule)
- `Work_State`, `City` - Jurisdiction
- `Worked_Hours` - Hours worked in week
- `Total_Worked_Hours` - Cumulative
- `Sick_Time_Applied_Hours` - Sick time used
- `Employee_Work_Days` - Days worked
- `Total_Worked_Days` - Cumulative days
- `First_Worked_Date`, `Last_Worked_Date`, `Last_Paid_Date` - Tracking
- `Rehire_Date` - Rehire tracking
- `Hire_Date` - Original hire date
- `Client_Employee_Count` - Employee count for eligibility
- `Processed_Week_Number` - Week number
- `Is_Processed` - Processing flag
- `Is_Deleted` - Soft delete
- Additional FK columns for rule tracking:
  - `Client_Sick_Time_Rule_Id`
  - `Client_Employee_Sick_Time_Accrual_Id`
  - `Pool_Sick_Time_Accrual_Rule_Id`

**Flow:**
1. Populated from Timecard_Gross data during invoice group processing
2. Aggregates work hours by (Employee, Client, State, City, Week)
3. Fed into calculation procedures
4. Marked as `Is_Processed = 1` after processing
5. Retained for historical tracking and rehire gap calculation

---

#### Sick_Time_Data
**Purpose:** Granular tracking of sick time work and usage  
**Key Columns:**
- `Sick_Time_Data_Id` (PK, assumed)
- `Client_Id` (FK → Cl_Client)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Eor_Employee_Id` (FK → Eor_Employee)
- `Timecard_Gross_Id` (FK → Tc_Timecard_Gross)
- `Work_Start_Date`, `Work_End_Date` - Work period
- `Total_Worked_Hours` - Hours worked (accrual hours)
- `Sick_Taken_Hours` - Sick hours taken
- `Is_Negative_Adjustment` - Adjustment flag
- `Days_Gap` - Gap between work periods (for rehire detection)
- `Day_Work_Start` - First work date in sequence
- `Is_Expired` - Expired due to rehire gap
- `Pay_Date`, `Pay_Year` - Payment tracking
- `Last_Run_Date` - Processing timestamp
- `Is_Deleted`, `Is_Processed` - Status flags
- `Created_On` - Audit

**Usage:**
- **General Sick Time ONLY** (not used by regular/Chicago/West Hollywood)
- Populated from timecard gross during general sick time processing
- Tracks individual gross line work/usage
- Aggregated up to Sick_Time_Accrual_Processed_Data
- Marked expired when rehire gap detected

---

#### Sick_Time_Pay_Sheet ⭐ NEW (CPY-2727)
**Purpose:** Links pay sheets to sick time history snapshots  
**Schema:**
```sql
Sick_Time_Pay_Sheet_History_Id (PK, BIGINT, IDENTITY)
Pay_Sheet_Id (FK → Ps_Pay_Sheet.Pay_Sheet_Id)
Sick_Time_Processed_History_Id (FK → Sick_Time_Accrual_Processed_History_Data.Processeed_History_Id 
                                  OR Pool_Sick_Time_Accrual_Processed_History_Data.Pool_Processeed_History_Id)
Eor_Employee_Id (FK → Eor_Employee.Eor_Employee_Id)
Is_Deleted (BIT, DEFAULT 0)
Created_By, Created_On, Updated_On, Updated_By - Audit fields
```

**Indexes:**
- `IX_SickTimePaySheet_PaySheetId` - Fast pay sheet lookups
- `IX_SickTimePaySheet_ProcessedHistoryId` - History lookups
- `IX_SickTimePaySheet_EorEmployeeId` - Employee lookups

**Operations:**
- **INSERT:** During `usp_sick_time_calculations` / `usp_sick_time_calculations_west_hollywood`
- **UPDATE (Soft Delete):** During `usp_gtn_delete_taxes_fees_by_invg`
- **READ:** During `usp_checkstub_sick_time` / `usp_checkstub_sick_balance`

**Key Relationships:**
```
Pay_Sheet (1) ←→ (Many) Sick_Time_Pay_Sheet (Many) ←→ (1) Sick_Time_Accrual_Processed_History_Data
```

**Purpose in CPY-2727:**
- Freezes sick time balance at pay sheet generation
- Enables consistent balance display on reprints
- Fast lookup for check stub reporting
- Handles both client-based and pool-based history records

---

#### Sick_Time_Audit
**Purpose:** Audit trail for sick time processing runs  
**Key Columns:**
- `Invoice_Groups` - Comma-separated invoice group IDs
- `Run_On` - Execution timestamp
- `Run_By` - Process identifier
  - '1' = Regular
  - '2' = West Hollywood
  - '3' = General
  - '4' = Chicago

**Usage:**
- INSERT at start of every sick time procedure
- Provides audit trail for troubleshooting

---

### Payroll Tables (Key Relationships)

#### Ps_Pay_Sheet
**Links:** Employee pay sheets to invoice groups  
**Key Columns:**
- `Pay_Sheet_Id` (PK)
- `Eor_Employee_Id` (FK)
- `Invoice_Group_Id` (FK)
- `Pay_Date` - Check date
- `Pay_Year` - Pay year
- `Is_Deleted` - Soft delete

**Relationship to Sick Time:**
- Linked via **Sick_Time_Pay_Sheet.Pay_Sheet_Id** (NEW)
- Central join point for check stub queries

---

#### Tc_Timecard_Header
**Links:** Timecard to pay sheet and batch  
**Key Columns:**
- `Timecard_Header_Id` (PK)
- `Pay_Sheet_Id` (FK → Ps_Pay_Sheet)
- `Batch_Id` (FK → Pa_Batch)
- `Eor_Employee_Id` (FK)
- `Project_Employee_Id` (FK)
- `Occupation_Id` (FK)
- `Project_Location_Id` (FK)
- `Timecard_Type_Id` - Type (5 = Weekly/Exempt)
- `Is_Sick_Time_Processed` - Processing flag
  - **Updated to 1** after sick time processing
- `Timecard_Header_Adjusted_From_Id` (FK - Self) - Adjustment tracking
- `Is_Sick_Time_Accrual` - Accrual flag (set by usp_update_sick_time_hours)
- `Is_Deleted` - Soft delete

**Operations:**
- **READ:** All sick time procedures
- **UPDATE:** 
  - `Is_Sick_Time_Processed = 1` - Marks as processed
  - `Is_Sick_Time_Accrual = 1` - Marks for accrual

---

#### Tc_Timecard_Gross
**Purpose:** Gross pay line items  
**Key Columns:**
- `Timecard_Gross_Id` (PK)
- `Timecard_Header_Id` (FK)
- `Timecard_Day_Id` (FK)
- `Pay_Type_Id` (FK → Pr_Pay_Type)
- `Work_Start_Date`, `Work_End_Date` - Work period
- `Work_State` - Work state (important for jurisdiction)
- `G_Hours` - Gross hours
- `Sick_Time_Hours` - Calculated sick time hours
  - **Updated** by sick time procedures
- `Project_Location_Id` (FK) - Location
- `Location_Id` (FK) - Alternative location
- `Schedule_Occupation_Id` (FK) - Occupation
- `Contract_Id` (FK) - Contract
- `Actual_Work_Hours` - Actual hours
- `Pay_Type_Code` - Pay type code
- `Union_Local_Id` - Union local
- `Is_Pay_Type_Sick_Time_Accrual` - Accrual flag (from pay type)
- `Is_Sick_Pay` - Sick pay flag (from pay type)
- `Is_Deleted` - Soft delete

**View:** `vw_Tc_Timecard_Gross` - Used in many procedures

---

#### Cl_Client
**Purpose:** Client master data  
**Key Columns:**
- `Client_Id` (PK)
- `Am_Customer_Num` - Customer number (used in some sick time rules)
- `Client_Sick_Time_Pool_Id` (FK → Cl_Client_Sick_Time_Pool)
- `Is_Sick_Time_Accrual` - Enable sick time accrual
- `Is_Active`, `Is_Deleted` - Status

**Relationship to Sick Time:**
- Determines if sick time processing applies
- Links to pool or operates independently
- Referenced by all processing tables

---

#### Cl_Client_Sick_Time_Pool
**Purpose:** Groups multiple clients under shared sick time pool  
**Key Columns:**
- `Client_Sick_Time_Pool_Id` (PK)
- `Pool_Name` - Pool identifier
- `Is_Active`, `Is_Deleted` - Status

**Clients in Pool:**
- Multiple clients can reference same pool
- Pool rules apply to all clients in pool
- Balance tracking uses pool ID instead of client ID

---

#### Pr_Pay_Type
**Purpose:** Pay type definitions  
**Key Columns:**
- `Pay_Type_Id` (PK)
- `Pay_Type` - Pay type code (e.g., '675' = SF Public Health)
- `Is_Sicktime_Accrual` - Hours accrue sick time
- `Is_Sick_Pay` - Hours are sick time usage
- `Is_Daily_Pay` - Daily pay flag (affects exempt calculation)
- `Is_Deleted` - Soft delete

**Usage:**
- Determines which timecard gross lines accrue sick time
- Determines which lines represent sick time usage
- Pay type '675' = SF PUBLIC HEALTH EMERGENCY LEAVE
- Pay types '680','681','682' = West Hollywood specific

---

#### Cl_Project_Location
**Purpose:** Project location details  
**Key Columns:**
- `Project_Location_Id` (PK)
- `Project_Id` (FK)
- `Location_Id` (FK → Su_Location)
- `State` - Work state (CRITICAL for jurisdiction)
- `Zip` - Zip code (CRITICAL for city determination)
- `Is_Deleted` - Soft delete

**Critical Role:**
- Determines work state and zip
- Used to match sick time rules by jurisdiction
- Joined to Sick_Time_City_Zip_Code_Mapping for city determination

---

#### Su_Location
**Purpose:** Location master data  
**Key Columns:**
- `Location_Id` (PK)
- `Loc_Code` - Location code
  - `'CA-WEHO'` = West Hollywood
- `Loc_State` - State code
- `Is_Deleted` - Soft delete

**Usage:**
- Filters for West Hollywood: `Loc_Code = 'CA-WEHO'`
- Fallback for state when not in Cl_Project_Location

---

### Supporting Tables

#### Tc_Timecard_Header_Adjustment
**Purpose:** Tracks adjustments and voids  
**Key Columns:**
- `Timecard_Header_Id` (FK → Tc_Timecard_Header)
- `Is_Negative_Adjustment` - Void/negative flag
- `Is_Deleted` - Soft delete

**Usage:**
- Determines if timecard is a void (negative adjustment)
- Affects sick time accrual logic (voids may reverse accruals)

---

#### Hg_Schedule_Occupation
**Purpose:** Occupation schedule definitions  
**Key Columns:**
- `Schedule_Occupation_Id` (PK)
- `Description` - Occupation description
  - Pattern: `'%EXEMPT%'` and NOT `'%NON-EXEMPT%'` = Exempt employee
- `Is_Deleted` - Soft delete

**Usage:**
- Determines exempt vs non-exempt status
- Exempt employees: Sick time hours calculated differently (day-based vs hour-based)

---

#### Hg_Contract
**Purpose:** Contract configuration  
**Key Columns:**
- `Contract_Id` (PK)
- `Is_Do_Not_Show_Sick_Time` - Suppress sick time display
- `Is_Active`, `Is_Deleted` - Status

**Usage:**
- `usp_checkstub_sick_time` checks this flag
- If set, returns empty result set (no sick time shown)

---

#### Migrated_Employees_Sick_Time_Eligibility_Data
**Purpose:** Tracks migrated employee eligibility  
**Key Columns:**
- `Eor_Employee_Id` (FK)
- `Client_Id` (FK)
- `Rule_Id` (FK)
- `Is_Rehire` - Rehire flag

**Usage:**
- Used in `usp_sick_time_process` to track migrated employees
- Prevents recalculation for already migrated employees

---

## Table Relationships by Stored Procedure

### Complete Table Matrix

| Table Name | usp_update_sick_time_hours | usp_sick_time_process_Chicago | usp_sick_time_process_west_hollywood | usp_sick_time_process | usp_general_sick_time | usp_general_pool_sick_time | usp_get_sick_time_data_chicago | usp_get_sick_time_data_west_hollywood | usp_sick_time_calculations_west_hollywood | usp_get_sick_time_data | usp_sick_time_calculations | usp_gtn_delete_taxes_fees_by_invg | usp_checkstub_sick_time | usp_checkstub_sick_balance |
|------------|---------------------------|------------------------------|-------------------------------------|----------------------|----------------------|---------------------------|------------------------------|--------------------------------------|------------------------------------------|------------------------|---------------------------|----------------------------------|------------------------|---------------------------|
| **Sick_Time_Accrual_Rule** | - | READ | READ | READ | READ | READ | READ | READ | READ (temp) | READ | READ (temp) | - | READ | READ |
| **Client_Sick_Time_Accrual_Rule** | - | READ | READ | READ | READ | - | - | - | - | - | - | - | READ | READ |
| **Client_Employee_Sick_Time_Accrual** | - | READ | READ | READ | READ | - | - | - | - | - | - | - | READ | READ |
| **Pool_Sick_Time_Accrual_Rule** | - | READ | READ | READ | - | READ | - | - | - | - | - | - | READ | READ |
| **Pool_Employee_Sick_Time_Accrual** | - | - | - | - | - | READ | - | - | - | - | - | - | READ | READ |
| **Sick_Time_Accrual_Processed_Data** | - | R/U | R/U | R/U | R/U/I | - | - | - | R/U/I | - | R/U/I | - | - | - |
| **Pool_Sick_Time_Accrual_Processed_Data** | - | R/U | R/U | R/U | - | R/U/I | - | - | R/U/I | - | R/U/I | - | - | - |
| **Sick_Time_Accrual_Processed_History_Data** | - | INSERT | INSERT | INSERT | INSERT | - | - | - | INSERT | - | INSERT | - | READ | READ |
| **Pool_Sick_Time_Accrual_Processed_History_Data** | - | INSERT | INSERT | INSERT | - | INSERT | - | - | INSERT | - | INSERT | - | READ | READ |
| **Sick_Time_Accrual_Caps_Weekly_Data** | - | R/U/I | R/U/I | R/U/I | - | - | - | R/U | R/U | R/U | R/U | - | - | - |
| **Sick_Time_Pay_Sheet** ⭐ | - | - | - | - | - | - | - | - | **INSERT** | - | **INSERT** | **UPDATE** | **READ** | **READ** |
| **Sick_Time_Data** | - | - | - | - | R/U/I | R/U/I | - | - | - | - | - | - | - | - |
| **Sick_Time_Audit** | - | INSERT | INSERT | INSERT | INSERT | INSERT | - | - | - | - | - | - | - | - |
| **Sick_Time_City_Zip_Code_Mapping** | - | READ (temp) | READ (temp) | READ | - | - | READ (temp) | - | - | READ | - | - | READ | - |
| **Ps_Pay_Sheet** | - | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ |
| **Pr_Invoice_Group** | - | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | - | READ | READ |
| **Pr_Invoice** | - | - | - | - | - | - | - | - | - | - | - | READ | READ | READ |
| **Tc_Timecard_Header** | R/U | R/U | R/U | R/U | READ | READ | READ | READ | - | READ | - | READ | READ | - |
| **Tc_Timecard_Gross** | R/U | R/U | R/U | R/U | READ | READ | READ | READ | - | READ | - | - | READ | - |
| **vw_Tc_Timecard_Gross** | R/U | - | - | - | READ | READ | - | - | - | - | - | - | - | - |
| **Tc_Timecard_Day** | READ | READ | READ | READ | READ | READ | - | - | - | - | - | - | - | - |
| **Tc_Timecard_Header_Adjustment** | - | READ | READ | READ | READ | READ | READ | READ | - | READ | - | READ | - | - |
| **Pa_Batch** | READ | READ | READ | READ | READ | READ | READ | READ | - | READ | - | READ | READ | READ |
| **Cl_Project** | READ | READ | READ | READ | READ | READ | READ | READ | - | READ | - | READ | READ | READ |
| **Cl_Client** | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ | READ |
| **Cl_Client_Sick_Time_Pool** | - | READ | READ | READ | - | READ | - | - | READ | - | READ | - | READ | READ |
| **Cl_Project_Location** | - | READ | READ | READ | - | - | READ | READ | - | READ | - | - | READ | - |
| **Em_Project_Employee** | - | READ | READ | READ | - | - | - | - | - | - | - | - | - | - |
| **Em_Occupation** | - | READ | READ | READ | - | - | READ | READ | - | READ | - | - | - | - |
| **Hg_Schedule_Occupation** | READ | READ | READ | READ | - | - | READ | READ | - | READ | - | - | - | - |
| **Su_Location** | - | READ | READ | READ | - | - | READ | READ | - | READ | - | - | READ | - |
| **Pr_Pay_Type** | READ | READ | READ | READ | READ | READ | READ | READ | - | READ | - | - | READ | - |
| **Vw_Timecard_Billing** | - | - | - | - | - | - | - | - | - | - | - | READ | - | - |
| **Tc_Timecard_Billing_Fee** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Tc_Timecard_Billing_Tax** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Ps_Eor_Tax** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Tc_Timecard_Billing_Workers_Comp** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Tc_Timecard_Billing_Deduction** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Pa_Batch_Billing** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Ps_Deduction** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Eo_Eor_Employee_Garnishment_Credit** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Vacation_Accrual_Process_Data** | - | - | - | - | - | - | - | - | - | - | - | UPDATE | - | - |
| **Tc_Expense** | - | - | - | - | - | - | - | - | - | - | - | - | READ | - |
| **Tc_Other_Pay** | - | - | - | - | - | - | - | - | - | - | - | - | READ | - |
| **Migrated_Employees_Sick_Time_Eligibility_Data** | - | READ | READ | READ | - | - | - | - | - | - | - | - | - | - |
| **API_Log** | - | INSERT | - | - | - | - | - | - | - | - | - | - | - | - |

**Legend:**
- **R** = READ
- **U** = UPDATE
- **I** = INSERT
- **R/U** = READ and UPDATE
- **R/U/I** = READ, UPDATE, and INSERT
- **⭐** = New table for CPY-2727

---

## Master Table Relationship Diagram

### Complete Data Flow

```
┌────────────────────────────────────────────────────────────────────────┐
│                     CONFIGURATION LAYER                                │
│                                                                        │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │ Sick_Time_Accrual_Rule (Base Rules by Jurisdiction)          │   │
│  │   - IL CHICAGO PAID LEAVE                                     │   │
│  │   - CA West Hollywood Compensated Sick                        │   │
│  │   - CA SICK TIME (Regular)                                    │   │
│  │   - GENERAL SICK TIME                                         │   │
│  │   - SF PUBLIC HEALTH EMERGENCY LEAVE                          │   │
│  └──────────────────────────────────────────────────────────────┘   │
│         │                                                             │
│         ├─→ Client_Sick_Time_Accrual_Rule (Client Overrides)        │
│         │        └─→ Cl_Client                                       │
│         │                                                             │
│         ├─→ Client_Employee_Sick_Time_Accrual (Employee Overrides) │
│         │        └─→ Cl_Client + Eor_Employee                       │
│         │                                                             │
│         └─→ Pool_Sick_Time_Accrual_Rule (Pool Rules)               │
│                  ├─→ Cl_Client_Sick_Time_Pool                       │
│                  └─→ Pool_Employee_Sick_Time_Accrual               │
│                                                                      │
│  Sick_Time_City_Zip_Code_Mapping (Geography Mapping)               │
│         └─→ Maps (State + Zip Range) to City                       │
└──────────────────────────────────────────────────────────────────────┘
          │
          ↓
┌──────────────────────────────────────────────────────────────────────┐
│                   TRANSACTIONAL LAYER (Payroll)                      │
│                                                                      │
│  Pr_Invoice_Group                                                   │
│         │                                                            │
│         ├─→ Pr_Invoice                                              │
│         │        └─→ Pa_Batch                                       │
│         │                 ├─→ Tc_Timecard_Header                   │
│         │                 │        ├─→ Tc_Timecard_Gross          │
│         │                 │        │        └→ Pr_Pay_Type         │
│         │                 │        ├─→ Tc_Timecard_Day            │
│         │                 │        ├─→ Tc_Timecard_Header_Adjustment │
│         │                 │        ├─→ Tc_Expense                  │
│         │                 │        └─→ Tc_Other_Pay                │
│         │                 │                                         │
│         │                 └─→ Cl_Project                           │
│         │                          ├─→ Cl_Client                   │
│         │                          └─→ Cl_Project_Location         │
│         │                                   └→ Su_Location          │
│         │                                                            │
│         └─→ Ps_Pay_Sheet                                           │
│                  ├─→ Ps_Eor_Tax                                    │
│                  ├─→ Ps_Deduction                                  │
│                  ├─→ Eo_Eor_Employee_Garnishment_Credit           │
│                  ├─→ Vacation_Accrual_Process_Data                │
│                  └─→ **Sick_Time_Pay_Sheet** ⭐ NEW               │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘
          │
          ↓
┌──────────────────────────────────────────────────────────────────────┐
│                   SICK TIME PROCESSING LAYER                         │
│                                                                      │
│  ┌────────────────────────────────────────────┐                    │
│  │ Sick_Time_Data (General Sick Time Only)    │                    │
│  │   - Timecard_Gross_Id (FK)                 │                    │
│  │   - Tracks work/usage per gross line       │                    │
│  │   - Days_Gap calculation for rehire        │                    │
│  │   - Is_Expired flag                        │                    │
│  └────────────────────────────────────────────┘                    │
│                    │                                                 │
│                    ↓                                                 │
│  ┌──────────────────────────────────────────────────────┐          │
│  │ Sick_Time_Accrual_Caps_Weekly_Data                   │          │
│  │   - Aggregates by (Employee, Client, State, City)    │          │
│  │   - Weekly work hours                                 │          │
│  │   - Feeds into calculation procedures                 │          │
│  │   - Is_Processed flag                                 │          │
│  └──────────────────────────────────────────────────────┘          │
│                    │                                                 │
│                    ↓                                                 │
│  ┌─────────────────────┬──────────────────────────┐               │
│  │                     │                          │               │
│  ↓                     ↓                          │               │
│  Sick_Time_Accrual_   Pool_Sick_Time_Accrual_    │               │
│  Processed_Data       Processed_Data              │               │
│  (Current Balances)   (Pool Balances)             │               │
│         │                     │                   │               │
│         └──────────┬──────────┘                   │               │
│                    ↓                               │               │
│         Snapshot Every Update                     │               │
│                    ↓                               │               │
│  ┌─────────────────────┬──────────────────────────┐               │
│  │                     │                          │               │
│  ↓                     ↓                          │               │
│  Sick_Time_Accrual_   Pool_Sick_Time_Accrual_    │               │
│  Processed_History_   Processed_History_Data     │               │
│  Data (Immutable)     (Immutable)                 │               │
│  (Processeed_         (Pool_Processeed_           │               │
│   History_Id)          History_Id)                │               │
│         │                     │                   │               │
│         └──────────┬──────────┘                   │               │
│                    ↓                               │               │
│         ╔══════════════════════════════╗          │               │
│         ║  Sick_Time_Pay_Sheet ⭐      ║          │               │
│         ║  (Pay Sheet → History Link)  ║          │               │
│         ╚══════════════════════════════╝          │               │
│                    │                               │               │
│                    ├─→ Pay_Sheet_Id (FK)          │               │
│                    └─→ Sick_Time_Processed_History_Id (FK)        │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘
          │
          ↓
┌──────────────────────────────────────────────────────────────────────┐
│                      REPORTING LAYER                                 │
│                                                                      │
│  usp_checkstub_sick_time                                            │
│  usp_checkstub_sick_balance                                         │
│         │                                                            │
│         └─→ Reads Sick_Time_Pay_Sheet to get exact history record  │
│                  for the pay sheet                                   │
│         └─→ Falls back to latest history before pay date if no link│
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘
```

---

## Critical Relationships

### Primary Keys and Foreign Keys

#### Sick_Time_Accrual_Processed_Data
```sql
PK: Employee_Accrual_Id (IDENTITY)
FK: Client_Id → Cl_Client.Client_Id
FK: Eor_Employee_Id → Eor_Employee.Eor_Employee_Id  
FK: Rule_Id → Sick_Time_Accrual_Rule.Rule_Id
UNIQUE: (Client_Id, Eor_Employee_Id, Rule_Id, Work_State, City) WHERE Is_Deleted = 0
```

#### Sick_Time_Accrual_Processed_History_Data
```sql
PK: Processeed_History_Id (IDENTITY)
FK: Client_Id → Cl_Client.Client_Id
FK: Eor_Employee_Id → Eor_Employee.Eor_Employee_Id
FK: Rule_Id → Sick_Time_Accrual_Rule.Rule_Id
NO UNIQUE: Multiple snapshots per employee allowed
```

#### Sick_Time_Pay_Sheet ⭐ NEW
```sql
PK: Sick_Time_Pay_Sheet_History_Id (IDENTITY)
FK: Pay_Sheet_Id → Ps_Pay_Sheet.Pay_Sheet_Id
FK: Sick_Time_Processed_History_Id → Sick_Time_Accrual_Processed_History_Data.Processeed_History_Id
                                   OR Pool_Sick_Time_Accrual_Processed_History_Data.Pool_Processeed_History_Id
FK: Eor_Employee_Id → Eor_Employee.Eor_Employee_Id
UNIQUE: Implied (Pay_Sheet_Id, Sick_Time_Processed_History_Id) WHERE Is_Deleted = 0
```

#### Sick_Time_Accrual_Caps_Weekly_Data
```sql
PK: Accrual_Data_Id (IDENTITY)
FK: Client_Id → Cl_Client.Client_Id (nullable)
FK: Client_Sick_Time_Pool_Id → Cl_Client_Sick_Time_Pool.Client_Sick_Time_Pool_Id (nullable)
FK: Eor_Employee_Id → Eor_Employee.Eor_Employee_Id
FK: Rule_Id → Sick_Time_Accrual_Rule.Rule_Id
One of Client_Id or Client_Sick_Time_Pool_Id must be populated
```

#### Sick_Time_Data
```sql
PK: Sick_Time_Data_Id (IDENTITY, assumed)
FK: Client_Id → Cl_Client.Client_Id (nullable)
FK: Client_Sick_Time_Pool_Id → Cl_Client_Sick_Time_Pool.Client_Sick_Time_Pool_Id (nullable)
FK: Eor_Employee_Id → Eor_Employee.Eor_Employee_Id
FK: Timecard_Gross_Id → Tc_Timecard_Gross.Timecard_Gross_Id
```

---

## Data Flow Summary

### Processing Flow

```
1. Invoice Group Created
        ↓
2. usp_update_sick_time_hours
   - Updates Sick_Time_Hours on Tc_Timecard_Gross
   - Sets Is_Sick_Time_Accrual on Tc_Timecard_Header
        ↓
3. Jurisdiction-Specific Procedures (called from Java PreInvoiceAuditServiceImpl)
   ├─→ usp_sick_time_process_Chicago
   ├─→ usp_sick_time_process_west_hollywood  
   ├─→ usp_sick_time_process (Regular)
   ├─→ usp_general_sick_time
   └─→ usp_general_pool_sick_time
        ↓
4. Each Process Procedure Calls:
   ├─→ usp_get_sick_time_data_for_weekly_processing_[jurisdiction]
   │    - Populates Sick_Time_Accrual_Caps_Weekly_Data
   │    - Creates temp table #zz_hourly_cards_list
   │    - Maps rules to timecards
   └─→ usp_sick_time_calculations_[jurisdiction]
        - Calculates accruals
        - Updates Sick_Time_Accrual_Processed_Data
        - Inserts Sick_Time_Accrual_Processed_History_Data
        - ⭐ Inserts Sick_Time_Pay_Sheet (NEW - links Pay_Sheet to History)
        - Marks Tc_Timecard_Header.Is_Sick_Time_Processed = 1
        ↓
5. GTN Posted
   - Pay sheets finalized
   - Balances frozen via Sick_Time_Pay_Sheet link
        ↓
6. Check Stub Generation
   - usp_checkstub_sick_time / usp_checkstub_sick_balance
   - Reads from Sick_Time_Pay_Sheet to get exact history record
   - Displays balance on check stub
        ↓
7. Reprint Check
   - Same procedures read same Sick_Time_Pay_Sheet link
   - Returns identical balance (idempotent)
        ↓
8. Void / Delete GTN
   - usp_gtn_delete_taxes_fees_by_invg
   - Soft deletes Sick_Time_Pay_Sheet records
   - Allows recalculation on re-processing
```

---

## Table Access Patterns

### Read-Heavy Tables
- **Sick_Time_Accrual_Rule** - Read by all procedures
- **Cl_Client** - Read by all procedures
- **Ps_Pay_Sheet** - Read by all procedures
- **Tc_Timecard_Header** - Read by all procedures
- **Tc_Timecard_Gross** - Read by all procedures

### Write-Heavy Tables
- **Sick_Time_Accrual_Processed_History_Data** - Insert on every update
- **Sick_Time_Pay_Sheet** ⭐ - Insert for every pay sheet processed
- **Sick_Time_Audit** - Insert on every procedure run

### Update Tables
- **Sick_Time_Accrual_Processed_Data** - Updated during processing
- **Pool_Sick_Time_Accrual_Processed_Data** - Updated during processing
- **Sick_Time_Accrual_Caps_Weekly_Data** - Updated and marked processed
- **Tc_Timecard_Header** - Is_Sick_Time_Processed flag
- **Tc_Timecard_Gross** - Sick_Time_Hours field

---

## Key Findings

### Sick_Time_Pay_Sheet Integration Points

The new **Sick_Time_Pay_Sheet** table is referenced in:

1. **INSERT Operations:**
   - `usp_sick_time_calculations` (Line ~2487)
   - `usp_sick_time_calculations_west_hollywood` (Similar location)
   - Inserted after history data is created
   - Links Pay_Sheet_Id to Processeed_History_Id

2. **DELETE Operations:**
   - `usp_gtn_delete_taxes_fees_by_invg` (Lines 173-179)
   - Soft deletes when invoice group GTN is deleted
   - Ensures data integrity during voids

3. **READ Operations:**
   - `usp_checkstub_sick_time` (Lines 376-378, 465-469, and other locations)
   - Checks `EXISTS (SELECT 1 FROM Sick_Time_Pay_Sheet WHERE...)`
   - Uses NOT EXISTS to determine if should read from historical data
   - Primary retrieval mechanism for check stub balances

4. **UPDATE Operations:**
   - None identified - table uses INSERT and soft DELETE only

---

### Jurisdiction Determination

**Work State/City Resolution:**
```
Tc_Timecard_Gross.Project_Location_Id 
    → Cl_Project_Location.State, Zip
        → Sick_Time_City_Zip_Code_Mapping (Zip BETWEEN Zip_From AND Zip_To)
            → City
                → Sick_Time_Accrual_Rule (WHERE State = Work_State AND City = Mapped_City)
```

**Special Cases:**
- **West Hollywood:** Hardcoded zips (90046, 90048, 90069) + Loc_Code = 'CA-WEHO'
- **Chicago:** Via Sick_Time_City_Zip_Code_Mapping
- **Regular:** Uses mapping, excludes specific rules
- **General:** No geographic restriction

---

### Rule Priority/Hierarchy

**Priority Order (Highest to Lowest):**
1. **Pool_Employee_Sick_Time_Accrual** - Pool + Employee specific
2. **Client_Employee_Sick_Time_Accrual** - Client + Employee specific
3. **Pool_Sick_Time_Accrual_Rule** - Pool level
4. **Client_Sick_Time_Accrual_Rule** - Client level
5. **Sick_Time_Accrual_Rule** - Standard rule

**Implementation:**
```sql
COALESCE(
    poolemprule.Available_Balance_Cap,
    cesr.Available_Balance_Cap,
    poolclrule.Available_Balance_Cap,
    csr.Available_Balance_Cap,
    sr.Available_Balance_Cap
)
```

---

## Summary

### Total Tables Involved: 50+

**Core Sick Time Tables:** 15
- Configuration: 5
- Processing: 4
- History: 2
- Weekly Data: 1
- Transactional: 1
- Audit: 1
- **New (CPY-2727): 1** ⭐

**Payroll/Timecard Tables:** 20+
**Supporting Tables:** 15+

### Key Integration Points for CPY-2727

1. **Sick_Time_Pay_Sheet** is inserted in calculation procedures
2. **Sick_Time_Pay_Sheet** is soft-deleted in GTN delete procedure
3. **Sick_Time_Pay_Sheet** is read in check stub procedures
4. Links pay sheets to immutable history snapshots
5. Enables consistent balance display across reprints
6. Supports void/reissue scenarios via soft delete

---

**End of Analysis**

