# Sick Time Rule Calculation Training Guide

**Document:** CapsPay Sick Time Rule Calculation Training  
**Date Created:** April 5, 2026  
**Version:** 1.0  
**Audience:** Developers, QA, Support, Implementation Team  

---

## Table of Contents

1. [Overview](#overview)
2. [Sick Time Accrual Rule Configuration](#sick-time-accrual-rule-configuration)
3. [Eligibility Calculation](#eligibility-calculation)
4. [Accrual Calculation](#accrual-calculation)
5. [Maximum Accrual Caps](#maximum-accrual-caps)
6. [Rehire Logic](#rehire-logic)
7. [Balance Carry Over](#balance-carry-over)
8. [Jurisdiction-Specific Rules](#jurisdiction-specific-rules)
9. [Complete Calculation Flow](#complete-calculation-flow)
10. [Examples and Use Cases](#examples-and-use-cases)
11. [Troubleshooting Common Issues](#troubleshooting-common-issues)

---

## Quick Reference: Key Implementation Facts

### Data Source for Worked Hours
```
Table: CapsPay.Tc_Timecard_Gross
Column: G_Hours → Sick_Time_Hours (after exempt conversion)
Aggregation: SUM(Sick_Time_Hours) 
Group By: Client_Id, Eor_Employee_Id, Work_State, City, Rule_Id
```

### Wait Period Calculation
```sql
DATEDIFF(DAY, First_Worked_Date_For_Client, GETDATE()) >= Wait_Period_Days
```
Where `First_Worked_Date_For_Client` = `MIN(tcg.work_start_date)` for the specific client.

### Eligibility Check (All Must Be True)
```
1. Total Worked Hours >= Employee_Min_Work_Hours
2. Total Work Days >= Employee_Min_Work_Days  
3. Days Since First Work >= Wait_Period_Days
   OR Is_Force_Eligibility = 1 (override)
```

### Accrual Formula
```sql
Sick_Accrual_Hours = (Total_Worked_Hours / Accrual_Min_Hours) * Accrual_Rate
```

### Annual Cap Enforcement
```
IF (Total_Sick_Time_Available + Prev_Year_Available) >= Max_Accrual_Per_Year THEN
  New_Accrual = 0 (already at cap)
ELSE IF (Calculated_Accrual + Current_Total) > Max_Accrual_Per_Year THEN
  New_Accrual = Max_Accrual_Per_Year - Current_Total (partial to reach cap)
ELSE
  New_Accrual = Calculated_Accrual (under cap, full accrual)
```

### Rehire Logic
```
Gap = DATEDIFF(DAY, Last_Worked_Date, New_First_Worked_Date)

IF (Is_Carry_On_Rehire = 1 AND Gap > Rehired_Days) THEN
  Reset all balances and counters (start fresh)
ELSE
  Preserve and accumulate balances
```

### Balance Carry Over
```
IF (Is_Balance_Carry_Over = 1) THEN
  Carry_Amount = MIN(Year_End_Balance, Balance_Carry_Over_Cap)
ELSE
  Carry_Amount = 0 (no carry over)
```

### Core Stored Procedures
1. **`usp_sick_time_process`** - Main orchestrator, handles rule assignment
2. **`usp_get_sick_time_data_for_weekly_processing`** - Gathers timecard data
3. **`usp_sick_time_calculations`** - Performs calculations and updates

---

## Overview

The CapsPay sick time system calculates employee sick time accruals based on configurable rules stored in the **`CapsPay.Sick_Time_Accrual_Rule`** table. These rules determine:

- **Who** is eligible for sick time
- **When** they become eligible
- **How much** sick time they accrue
- **What happens** when they are rehired
- **How balances** carry forward year-over-year

### Key Principles

✅ **Rule-Based**: All calculations are driven by configurable rules  
✅ **Jurisdiction-Specific**: Rules vary by state and city  
✅ **Employee-Centric**: Calculations track individual employee work history  
✅ **Time-Bound**: Rules consider wait periods, accrual periods, and annual caps  
✅ **Compliant**: Designed to meet regulatory requirements  

---

## Sick Time Accrual Rule Configuration

### Core Table: `CapsPay.Sick_Time_Accrual_Rule`

This table contains all the configuration parameters that control sick time calculations.

### Key Fields Reference

| Field Name | Data Type | Purpose | Example Value |
|-----------|-----------|---------|---------------|
| `Employee_Min_Work_Hours` | DECIMAL | Minimum hours to qualify for eligibility | 40.00 |
| `Employee_Min_Work_Days` | INT | Minimum days to qualify for eligibility | 5 |
| `Wait_Period_Days` | INT | Days from first worked date before eligibility | 90 |
| `Accrual_Min_Hours` | DECIMAL | Hours worked to earn accrual | 30.00 |
| `Accrual_Rate` | DECIMAL | Hours of sick time earned per accrual period | 1.00 |
| `Max_Accrual_Per_Year` | DECIMAL | Annual cap on accruals | 48.00 |
| `Is_Carry_On_Rehire` | BIT | Whether to preserve balances on rehire | 1 (enabled) |
| `Rehired_Days` | INT | Gap in days that triggers rehire logic | 180 |
| `Is_Balance_Carry_Over` | BIT | Whether balances carry over to next year | 1 (enabled) |
| `Balance_Carry_Over_Cap` | DECIMAL | Maximum hours that can carry forward | 40.00 |

### Balance Storage Architecture

**Important:** Sick time balances are stored at the level of **Client + Employee + Rule ID** grouping.

This means:
- Each unique combination of Client, Employee, and Sick Time Rule has its own balance
- An employee can have multiple sick time balances if they work under different rules
- Balances are isolated by client to support multi-client scenarios
- Rule changes create new balance tracking records

**Data Aggregation for Worked Hours:**

Total worked hours are calculated from the database using the following aggregation:
- **Source Table:** `CapsPay.Tc_Timecard_Gross`
- **Hours Column:** `G_Hours` (Gross hours worked)
- **Aggregation Keys:**
  - `Client_Id` (from `Pr_Invoice_Group`)
  - `Eor_Employee_Id` (from `Ps_Pay_Sheet`)
  - `Rule_Id` (from `Sick_Time_Accrual_Rule` - applied based on jurisdiction)
- **Table Joins:**
  - `Tc_Timecard_Gross` → `Tc_Timecard_Header` (via `Timecard_Header_Id`)
  - `Tc_Timecard_Header` → `Ps_Pay_Sheet` (via `Pay_Sheet_Id`)
  - `Ps_Pay_Sheet` → `Pr_Invoice_Group` (via `Invoice_Group_Id`)

**Reference:** See `database-tables-relations.md` for complete table schema and relationships.

**Example Scenarios:**

```
Scenario 1: Single Rule Employee
- Client: ABC Productions
- Employee: John Doe (Employee_Id: 1001)
- Rule: California General (Rule_Id: 5)
- Balance Record: (ABC Productions, 1001, 5) → 24 hours

Scenario 2: Multi-Jurisdiction Employee
- Client: XYZ Studios
- Employee: Jane Smith (Employee_Id: 2005)
- Rule 1: California General (Rule_Id: 5) → 15 hours
- Rule 2: West Hollywood (Rule_Id: 12) → 8 hours
- Balance Records: 
  - (XYZ Studios, 2005, 5) → 15 hours
  - (XYZ Studios, 2005, 12) → 8 hours

Scenario 3: Multi-Client Employee
- Employee: Bob Jones (Employee_Id: 3010)
- Client A + California Rule (Rule_Id: 5) → 20 hours
- Client B + California Rule (Rule_Id: 5) → 10 hours
- Balance Records:
  - (Client A, 3010, 5) → 20 hours
  - (Client B, 3010, 5) → 10 hours
```

**Why This Matters:**
- Ensures correct balance tracking when employees work across jurisdictions
- Supports employees working for multiple clients
- Allows rule-specific balance management
- Enables accurate reporting and compliance tracking

---

## Eligibility Calculation

### Purpose
Determine if an employee qualifies to start accruing sick time.

### Key Data Requirements

**📊 IMPORTANT: Data Aggregation Specifications**

1. **Wait Period Calculation:**
   - Compare `Wait_Period_Days` with the count of calendar days from employee's **first worked date for the specific client** to current date
   - Formula: `DATEDIFF(DAY, First_Worked_Date_For_Client, GETDATE()) >= Wait_Period_Days`
   - **NOT** a simple date addition - must count actual elapsed days

2. **Total Worked Hours Calculation:**
   - Source: `CapsPay.Tc_Timecard_Gross` table
   - Column: `G_Hours` (Gross hours worked)
   - Aggregation: GROUP BY `Client_Id`, `Eor_Employee_Id`, `Rule_Id`
   - Joins: `Tc_Timecard_Gross` → `Tc_Timecard_Header` → `Ps_Pay_Sheet` → `Pr_Invoice_Group`
   - Reference: See `database-tables-relations.md` for complete schema

### Eligibility Criteria

An employee becomes eligible when **ALL** of the following conditions are met:

1. **Wait Period Satisfied**: Days from first worked date (for the given client) until current date ≥ `Wait_Period_Days`
   - **Important:** The wait period comparison is based on the number of calendar days elapsed from the employee's first worked date **for the specific client** to the current date
   - Formula: `DATEDIFF(DAY, First_Worked_Date_For_Client, GETDATE()) >= Wait_Period_Days`
2. **Minimum Work Hours Met**: Total worked hours ≥ `Employee_Min_Work_Hours`
3. **Minimum Work Days Met**: Total worked days ≥ `Employee_Min_Work_Days`

### Calculation Logic

```sql
-- Pseudo-code for eligibility check
DECLARE @IsEligible BIT = 0;
DECLARE @FirstWorkedDate DATE;
DECLARE @TotalWorkedHours DECIMAL(18,2);
DECLARE @TotalWorkedDays INT;
DECLARE @ClientId INT;
DECLARE @RuleId INT;

-- Retrieve employee work history FOR SPECIFIC CLIENT
-- Work hours aggregated from Tc_Timecard_Gross table
-- Reference: database-tables-relations.md for schema details
SELECT @FirstWorkedDate = MIN(tcg.Work_Start_Date),
       @TotalWorkedHours = SUM(tcg.G_Hours),  -- G_Hours column contains worked hours
       @TotalWorkedDays = COUNT(DISTINCT CAST(tcg.Work_Start_Date AS DATE))
FROM CapsPay.Tc_Timecard_Gross tcg
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
WHERE ps.Eor_Employee_Id = @EmployeeId
  AND ig.Client_Id = @ClientId  -- Aggregate by Client
  AND ps.Is_Deleted = 0
  AND tch.Is_Deleted = 0
  AND tcg.Is_Deleted = 0;

-- Check eligibility
-- Wait period is the number of calendar days from first worked date to current date
IF (DATEDIFF(DAY, @FirstWorkedDate, GETDATE()) >= @Wait_Period_Days
    AND @TotalWorkedHours >= @Employee_Min_Work_Hours
    AND @TotalWorkedDays >= @Employee_Min_Work_Days)
BEGIN
    SET @IsEligible = 1;
END
```

### Database Schema for Work Hours Calculation

**Critical Tables for Total Worked Hours:**

1. **CapsPay.Tc_Timecard_Gross** - Contains the `G_Hours` column with worked hours
   - Primary source for hours data
   - Related via: `Timecard_Header_Id → Tc_Timecard_Header → Ps_Pay_Sheet → Pr_Invoice_Group`
   
2. **CapsPay.Ps_Pay_Sheet** - Links employees to invoice groups
   - Provides: `Eor_Employee_Id`, `Invoice_Group_Id`
   
3. **CapsPay.Pr_Invoice_Group** - Contains client information
   - Provides: `Client_Id` for aggregation

**Data Aggregation Keys:**
- `Client_Id` - From Pr_Invoice_Group
- `Eor_Employee_Id` - From Ps_Pay_Sheet  
- `Rule_Id` - From Sick_Time_Accrual_Rule (applied based on jurisdiction)
- `G_Hours` - Column containing worked hours from Tc_Timecard_Gross

**Note:** See `database-tables-relations.md` for complete schema relationships.

### Example Scenarios

#### Scenario 1: Employee Becomes Eligible
```
Rule Configuration:
- Wait_Period_Days = 90
- Employee_Min_Work_Hours = 40
- Employee_Min_Work_Days = 10

Employee Work History (For Specific Client):
- First Worked Date (Client ABC Productions): January 1, 2026
- Total Hours Worked: 120 hours (aggregated from Tc_Timecard_Gross.G_Hours)
- Total Days Worked: 15 days
- Current Date: April 5, 2026

Calculation:
✅ Wait Period: DATEDIFF(DAY, Jan 1, Apr 5) = 95 days (90 required) ✓
✅ Hours Worked: 120 hours (40 required) ✓
✅ Days Worked: 15 days (10 required) ✓

Result: ELIGIBLE
```

#### Scenario 2: Employee Not Yet Eligible
```
Rule Configuration:
- Wait_Period_Days = 90
- Employee_Min_Work_Hours = 100
- Employee_Min_Work_Days = 20

Employee Work History (For Specific Client):
- First Worked Date (Client XYZ Studios): January 15, 2026
- Total Hours Worked: 60 hours (from G_Hours column)
- Total Days Worked: 8 days
- Current Date: April 5, 2026

Calculation:
✅ Wait Period: DATEDIFF(DAY, Jan 15, Apr 5) = 80 days (90 required) ✗
✅ Hours Worked: 60 hours (100 required) ✗
✅ Days Worked: 8 days (20 required) ✗

Result: NOT ELIGIBLE
```

---

## Accrual Calculation

### Purpose
Calculate how many sick time hours an employee earns based on hours worked.

### Accrual Formula

```
Sick Accrual Hours = Total Worked Hours / (Accrual_Min_Hours * Accrual_Rate)
```

**Note:** The formula should actually be:
```
Sick Accrual Hours = (Total Worked Hours / Accrual_Min_Hours) * Accrual_Rate
```

### Formula Components

| Component | Description |
|-----------|-------------|
| **Total Worked Hours** | Sum of all hours worked in the accrual period |
| **Accrual_Min_Hours** | Number of hours that must be worked to earn sick time |
| **Accrual_Rate** | Amount of sick time earned per accrual period |

### Common Accrual Rates

| Jurisdiction | Accrual_Min_Hours | Accrual_Rate | Meaning |
|--------------|-------------------|--------------|---------|
| California (General) | 30 | 1 | 1 hour per 30 hours worked |
| Chicago | 40 | 1 | 1 hour per 40 hours worked |
| West Hollywood | 30 | 1 | 1 hour per 30 hours worked |
| San Francisco | 30 | 1 | 1 hour per 30 hours worked |

### Calculation Examples

#### Example 1: Standard California Accrual
```
Rule Configuration:
- Accrual_Min_Hours = 30
- Accrual_Rate = 1

Employee worked: 120 hours in the period

Calculation:
Sick Accrual Hours = (120 / 30) * 1
                   = 4 * 1
                   = 4 hours

Result: Employee accrues 4 hours of sick time
```

#### Example 2: Chicago Accrual
```
Rule Configuration:
- Accrual_Min_Hours = 40
- Accrual_Rate = 1

Employee worked: 160 hours in the period

Calculation:
Sick Accrual Hours = (160 / 40) * 1
                   = 4 * 1
                   = 4 hours

Result: Employee accrues 4 hours of sick time
```

#### Example 3: Partial Hour Accrual
```
Rule Configuration:
- Accrual_Min_Hours = 30
- Accrual_Rate = 1

Employee worked: 45 hours in the period

Calculation:
Sick Accrual Hours = (45 / 30) * 1
                   = 1.5 * 1
                   = 1.5 hours

Result: Employee accrues 1.5 hours of sick time
```

#### Example 4: Custom Accrual Rate
```
Rule Configuration:
- Accrual_Min_Hours = 20
- Accrual_Rate = 0.5

Employee worked: 80 hours in the period

Calculation:
Sick Accrual Hours = (80 / 20) * 0.5
                   = 4 * 0.5
                   = 2 hours

Result: Employee accrues 2 hours of sick time
```

---

## Maximum Accrual Caps

### Purpose
Prevent unlimited accrual accumulation by enforcing annual caps.

### Annual Cap Logic

The `Max_Accrual_Per_Year` field defines the maximum number of sick hours an employee can accrue in a calendar year.

### Cap Enforcement

```sql
-- Pseudo-code for cap enforcement
DECLARE @CurrentYearAccrual DECIMAL(18,2);
DECLARE @NewAccrual DECIMAL(18,2);
DECLARE @MaxAccrualPerYear DECIMAL(18,2);
DECLARE @FinalAccrual DECIMAL(18,2);

-- Calculate new accrual
SET @NewAccrual = (@TotalWorkedHours / @Accrual_Min_Hours) * @Accrual_Rate;

-- Get current year accrual total
SELECT @CurrentYearAccrual = SUM(Accrued_Hours)
FROM Sick_Time_Processed_History
WHERE Eor_Employee_Id = @EmployeeId
  AND YEAR(Processing_Date) = YEAR(GETDATE());

-- Check against cap
IF (@CurrentYearAccrual + @NewAccrual > @MaxAccrualPerYear)
BEGIN
    SET @FinalAccrual = @MaxAccrualPerYear - @CurrentYearAccrual;
END
ELSE
BEGIN
    SET @FinalAccrual = @NewAccrual;
END
```

### Cap Examples

#### Example 1: Accrual Under Cap
```
Rule Configuration:
- Max_Accrual_Per_Year = 48 hours

Employee Status:
- Current year accrued: 35 hours
- New accrual amount: 4 hours

Calculation:
Total = 35 + 4 = 39 hours
Cap = 48 hours

Result: Employee receives full 4 hours (39 < 48)
```

#### Example 2: Accrual Hitting Cap
```
Rule Configuration:
- Max_Accrual_Per_Year = 48 hours

Employee Status:
- Current year accrued: 46 hours
- New accrual amount: 4 hours

Calculation:
Total = 46 + 4 = 50 hours (exceeds cap)
Available = 48 - 46 = 2 hours

Result: Employee receives only 2 hours (capped at 48)
```

#### Example 3: Already at Cap
```
Rule Configuration:
- Max_Accrual_Per_Year = 48 hours

Employee Status:
- Current year accrued: 48 hours
- New accrual amount: 4 hours

Calculation:
Total = 48 hours (already at cap)
Available = 48 - 48 = 0 hours

Result: Employee receives 0 hours (already at cap)
```

---

## Rehire Logic

### Purpose
Handle employees who leave and return to determine if their sick time balance should be preserved or reset.

### Rehire Configuration

| Field | Purpose |
|-------|---------|
| `Is_Carry_On_Rehire` | Enable/disable rehire feature (1 = enabled, 0 = disabled) |
| `Rehired_Days` | Number of days gap that triggers rehire reset |

### Rehire Decision Logic

```sql
-- Pseudo-code for rehire logic
DECLARE @DaysSinceLastWorked INT;
DECLARE @IsRehire BIT = 0;
DECLARE @ShouldResetBalance BIT = 0;

-- Calculate gap between last work date and new work date
SELECT @DaysSinceLastWorked = DATEDIFF(DAY, MAX(Last_Work_Date), @NewWorkDate)
FROM Employee_Work_History
WHERE Eor_Employee_Id = @EmployeeId;

-- Determine if rehire threshold exceeded
IF (@DaysSinceLastWorked >= @Rehired_Days)
BEGIN
    SET @IsRehire = 1;
    
    -- Check if balance should reset
    IF (@Is_Carry_On_Rehire = 0)
    BEGIN
        SET @ShouldResetBalance = 1;
        -- Reset sick time balance to 0
        -- Reset accrual history
    END
    ELSE
    BEGIN
        SET @ShouldResetBalance = 0;
        -- Preserve existing balance
    END
END
```

### Rehire Scenarios

#### Scenario 1: Short Gap - Not a Rehire
```
Rule Configuration:
- Rehired_Days = 180

Employee History:
- Last Work Date: January 15, 2026
- New Work Date: March 1, 2026
- Gap: 45 days

Result: NOT a rehire (45 < 180)
        Balance preserved
        Continue accruing as normal
```

#### Scenario 2: Long Gap - Rehire with Reset
```
Rule Configuration:
- Rehired_Days = 180
- Is_Carry_On_Rehire = 0 (disabled)

Employee History:
- Last Work Date: June 1, 2025
- New Work Date: April 1, 2026
- Gap: 304 days
- Previous Balance: 25 hours

Result: IS a rehire (304 >= 180)
        Balance RESET to 0 hours
        Start fresh accrual
```

#### Scenario 3: Long Gap - Rehire with Balance Preservation
```
Rule Configuration:
- Rehired_Days = 180
- Is_Carry_On_Rehire = 1 (enabled)

Employee History:
- Last Work Date: June 1, 2025
- New Work Date: April 1, 2026
- Gap: 304 days
- Previous Balance: 25 hours

Result: IS a rehire (304 >= 180)
        Balance PRESERVED at 25 hours
        Continue accruing from existing balance
```

---

## Balance Carry Over

### Purpose
Control how unused sick time balances transition from one calendar year to the next.

### Carry Over Configuration

| Field | Purpose |
|-------|---------|
| `Is_Balance_Carry_Over` | Enable/disable balance carry over (1 = enabled, 0 = disabled) |
| `Balance_Carry_Over_Cap` | Maximum hours that can carry forward to next year |

### Carry Over Logic

```sql
-- Pseudo-code for year-end carry over
DECLARE @CurrentBalance DECIMAL(18,2);
DECLARE @CarryOverAmount DECIMAL(18,2);
DECLARE @Balance_Carry_Over_Cap DECIMAL(18,2);

-- Get employee's current balance
SELECT @CurrentBalance = Current_Balance
FROM Sick_Time_Balance
WHERE Eor_Employee_Id = @EmployeeId;

-- Determine carry over amount
IF (@Is_Balance_Carry_Over = 1)
BEGIN
    IF (@CurrentBalance <= @Balance_Carry_Over_Cap)
    BEGIN
        SET @CarryOverAmount = @CurrentBalance;
    END
    ELSE
    BEGIN
        SET @CarryOverAmount = @Balance_Carry_Over_Cap;
    END
END
ELSE
BEGIN
    SET @CarryOverAmount = 0; -- No carry over allowed
END

-- Set next year's opening balance
UPDATE Sick_Time_Balance
SET Opening_Balance = @CarryOverAmount,
    Current_Balance = @CarryOverAmount
WHERE Eor_Employee_Id = @EmployeeId
  AND Year = YEAR(GETDATE()) + 1;
```

### Carry Over Scenarios

#### Scenario 1: Full Balance Carry Over
```
Rule Configuration:
- Is_Balance_Carry_Over = 1 (enabled)
- Balance_Carry_Over_Cap = 40 hours

Year-End Status:
- Current Balance: 25 hours
- Carry Over Cap: 40 hours

Calculation:
25 hours <= 40 hours (under cap)

Result: 25 hours carry forward to next year
        Next year opening balance = 25 hours
```

#### Scenario 2: Capped Carry Over
```
Rule Configuration:
- Is_Balance_Carry_Over = 1 (enabled)
- Balance_Carry_Over_Cap = 40 hours

Year-End Status:
- Current Balance: 55 hours
- Carry Over Cap: 40 hours

Calculation:
55 hours > 40 hours (exceeds cap)
Carry over = 40 hours (capped)
Lost hours = 55 - 40 = 15 hours

Result: 40 hours carry forward to next year
        15 hours forfeited
        Next year opening balance = 40 hours
```

#### Scenario 3: No Carry Over Allowed
```
Rule Configuration:
- Is_Balance_Carry_Over = 0 (disabled)
- Balance_Carry_Over_Cap = N/A

Year-End Status:
- Current Balance: 30 hours

Result: 0 hours carry forward to next year
        30 hours forfeited
        Next year opening balance = 0 hours
```

#### Scenario 4: Unlimited Carry Over
```
Rule Configuration:
- Is_Balance_Carry_Over = 1 (enabled)
- Balance_Carry_Over_Cap = NULL or 999999 (unlimited)

Year-End Status:
- Current Balance: 100 hours

Result: 100 hours carry forward to next year
        Next year opening balance = 100 hours
```

---

## Jurisdiction-Specific Rules

### Purpose
Sick time rules vary by state and city based on local regulations.

### Common Jurisdictions

| Jurisdiction | Key Characteristics |
|-------------|---------------------|
| **California (General)** | 1 hour per 30 hours worked, 48-hour annual cap |
| **Chicago** | 1 hour per 40 hours worked, specific usage rules |
| **West Hollywood** | 1 hour per 30 hours worked, enhanced protections |
| **San Francisco** | 1 hour per 30 hours worked, higher caps |

### Rule Determination Flow

```
1. Identify employee's work location
   ↓
2. Check for city-specific rules (e.g., Chicago, West Hollywood, SF)
   ↓
3. If no city rule, check for state-specific rules (e.g., California)
   ↓
4. If no state rule, apply general/default rules
   ↓
5. Apply the most favorable rule if multiple apply
```

### Jurisdiction Hierarchy Example

```
Employee works in West Hollywood, California

Rule Priority:
1. West Hollywood City Rule (HIGHEST)
2. California State Rule
3. General Rule (LOWEST)

Applied Rule: West Hollywood City Rule
```

---

## Implementation Details from Stored Procedures

### Purpose
Document how the sick time calculations are actually implemented in the database stored procedures.

### Three Core Stored Procedures

| Procedure | Purpose | Key Responsibility |
|-----------|---------|-------------------|
| **`usp_sick_time_process`** | Main orchestrator | Coordinates sick time processing, handles rule assignment, exempt logic, rehire detection |
| **`usp_get_sick_time_data_for_weekly_processing`** | Data gathering | Collects worked hours, aggregates weekly data, determines first worked dates |
| **`usp_sick_time_calculations`** | Calculations engine | Performs eligibility checks, accrual calculations, balance updates, cap enforcement |

### Aggregation Level (From Actual Implementation)

**Key Finding:** Sick time data is aggregated at the level of:
```sql
GROUP BY 
  Client_Id (or Client_Sick_Time_Pool_Id for pooled clients),
  Eor_Employee_Id,
  Work_State,
  City,
  Rule_Id
```

**Source Tables:**
- `Tc_Timecard_Gross.G_Hours` → aggregated as `Sick_Time_Hours`
- Joins: `Tc_Timecard_Gross` → `Tc_Timecard_Header` → `Ps_Pay_Sheet` → `Pr_Invoice_Group`

**Example from `usp_sick_time_process` (Lines 731-775):**
```sql
SELECT ig.client_id,
       cl.client_sick_time_pool_id,
       ps.eor_employee_id,
       sickRule.rule_id,
       MIN(tcg.work_start_date) AS first_start_date
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
WHERE ps.is_deleted = 0
GROUP BY ig.client_id, cl.client_sick_time_pool_id, ps.eor_employee_id, sickRule.rule_id
```

### Eligibility Parameters Implementation

#### 1. Wait Period Calculation

**Location:** `usp_sick_time_calculations` (Lines 1557, 1654, 2606)

**Actual Implementation:**
```sql
-- Eligibility check includes wait period comparison
CASE
  WHEN (aggr.employee_min_work_hours > 0
        OR aggr.employee_min_work_days > 0
        OR aggr.wait_period_days > 0)
       AND (
         -- ... other conditions ...
         OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < aggr.wait_period_days)
       )
       AND (aggr.isforceeligibility = 0)
  THEN 0
  ELSE 1
END AS isEligible
```

**Key Points:**
- Uses `DATEDIFF(DAY, firstworkeddate, GETDATE())` to calculate days elapsed
- `firstworkeddate` is the **minimum work_start_date for the client-employee-rule combination**
- Stored in `Sick_Time_Accrual_Processed_Data.First_Worked_Date`

#### 2. Minimum Work Hours

**Location:** `usp_sick_time_calculations` (Lines 1554-1555, 1652, 2597-2598)

**Actual Implementation:**
```sql
-- Eligibility check for minimum work hours
((iif(isnull(ovl.is_only_void, 0)=1, 0, isnull(aggr.totalworkedhours, 0))
  + COALESCE(aggr.prevhours, 0) < aggr.employee_min_work_hours)
```

**Key Points:**
- `totalworkedhours` = Current period worked hours (from `Tc_Timecard_Gross.Sick_Time_Hours`)
- `prevhours` = Previously accumulated worked hours (from `Sick_Time_Accrual_Processed_Data.Total_Worked_Hours`)
- **Cumulative comparison:** Total all-time worked hours vs. minimum requirement
- Void/negative adjustments excluded from calculation

#### 3. Minimum Work Days

**Location:** `usp_sick_time_calculations` (Lines 1556, 1653, 2599-2605)

**Actual Implementation:**
```sql
-- Eligibility check for minimum work days
(isnull(aggr.employeeworkdays, 0) < aggr.employee_min_work_days)
```

**Key Points:**
- `employeeworkdays` = Count of distinct work days
- Calculated from: `COUNT(DISTINCT CAST(tcg.Work_Start_Date AS DATE))`
- Stored as cumulative total in `Sick_Time_Accrual_Processed_Data.Num_Worked_Days`

#### 4. Force Eligibility Override

**Location:** Multiple locations in `usp_sick_time_calculations`

**Actual Implementation:**
```sql
-- Force eligibility overrides all checks
procData.Is_Eligible = iif(isnull(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible)
```

**Key Points:**
- `isforceeligibility` field allows manual override of eligibility rules
- When set to 1, employee is eligible regardless of wait period, hours, or days
- Used for special circumstances or grandfathered employees

### Hours Calculation Implementation

#### 1. Sick Accrual Hours Calculation

**Location:** `usp_sick_time_calculations` (Line 678)

**Actual Formula:**
```sql
-- Core accrual formula
Calculated_Sick_Time = 
  (SUM(workedhours) / IIF(MAX(accrual_min_hours) = 0, 1, MAX(accrual_min_hours))) 
  * MAX(accrual_rate)
```

**Breakdown:**
```sql
-- From line 678 in usp_sick_time_calculations
SELECT 
  (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) 
   / CONVERT(DECIMAL(18, 6), iif(MAX(t1.accrual_min_hours) = 0, 1, MAX(t1.accrual_min_hours)))) 
  * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time
```

**Key Points:**
- Uses `SUM(workedhours)` across all records for employee-client-rule
- Division by zero protection: replaces 0 with 1 for `accrual_min_hours`
- Result stored in temporary tables, then applied with caps

#### 2. Sick Time Hours Column

**Location:** `usp_sick_time_process` (Lines 382-395, 489-511)

**Purpose:** Pre-calculate worked hours considering exempt vs. non-exempt employees

**Implementation:**
```sql
-- Update Sick_Time_Hours on Tc_Timecard_Gross
UPDATE tcg
SET tcg.Sick_Time_Hours = tcg.g_hours
FROM Tc_Timecard_Gross tcg
JOIN Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
WHERE tcg.sick_time_hours = 0
  AND isnull(tcg.g_hours, 0) != 0
  AND (pt.is_sicktime_accrual = 1 
       OR tcg.is_pay_type_sick_time_accrual = 1
       OR pt.Is_Sick_Pay = 1)
```

**Exempt Employee Logic (Lines 504-511):**
```sql
-- For exempt employees with <= 1 day worked
UPDATE #tmp
SET sick_time_hours = g_hours * 8 * 
    iif(work_start_date != work_end_date, 
        DATEDIFF(DAY, work_start_date, work_end_date) + 1, 
        1)
WHERE isexempt = 1 
  AND iscalculated = 0
  AND g_hours <= 1
```

**Key Points:**
- **Non-exempt:** `Sick_Time_Hours = G_Hours` (direct copy)
- **Exempt (> 1 unit):** `Sick_Time_Hours = G_Hours` (direct copy)
- **Exempt (<= 1 unit):** `Sick_Time_Hours = G_Hours * 8 * number_of_days`
- Handles daily pay types that need conversion to hourly equivalents

#### 3. Sick Taken Hours

**Location:** `usp_get_sick_time_data_for_weekly_processing` (Lines 206-240, 328-362, 442-489)

**Implementation:**
```sql
-- Separate tracking for accrual hours vs. sick pay hours
CASE
  WHEN pt.is_sicktime_accrual = 1 THEN
    tcg.sick_time_hours  -- Accrual hours
  ELSE
    0
END AS worked_hours,

CASE  
  WHEN pt.Is_Sick_Pay = 1 THEN
    tcg.sick_time_hours  -- Sick time used
  ELSE
    0
END AS sick_time_applied_hours
```

**Key Points:**
- **Accrual hours:** Pay types where `is_sicktime_accrual = 1`
- **Usage hours:** Pay types where `Is_Sick_Pay = 1`
- Aggregated separately then summed: `sick_time_applied_hours`
- Stored in: `Sick_Time_Accrual_Caps_Weekly_Data.Sick_Time_Applied_Hours`

### Balance Carry Over Implementation

#### Previous Year Balance Calculation

**Location:** `usp_sick_time_calculations` (Lines 2173-2193, 3066-3086)

**Actual Implementation:**
```sql
-- Calculate previous year balance on year transition
procData.prev_year_sick_time_available = 
  iif(rdata.front_load_hours > 0, 0,  -- No carry over if front-loaded
    CASE
      WHEN rdata.isrehire = 1 THEN
        -- On rehire: apply carry over cap
        iif(rdata.is_balance_carry_over = 1
            AND isnull(rdata.balance_carry_over_cap, 0) > 0
            AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >= 
                isnull(rdata.balance_carry_over_cap, 0),
            isnull(rdata.balance_carry_over_cap, 0),  -- Capped amount
            (rdata.totalsicktimeavailable - rdata.totalsicktimetaken))  -- Actual balance
      ELSE
        -- Normal carry over: apply cap to accumulated balance
        iif(rdata.is_balance_carry_over = 1
            AND isnull(rdata.balance_carry_over_cap, 0) > 0
            AND ((procData.prev_year_sick_time_available + rdata.totalsicktimeavailable) 
                 - rdata.totalsicktimetaken) >= isnull(rdata.balance_carry_over_cap, 0),
            isnull(rdata.balance_carry_over_cap, 0),  -- Capped amount
            ((procData.prev_year_sick_time_available + rdata.totalsicktimeavailable) 
             - rdata.totalsicktimetaken))  -- Actual balance
    END)
```

**Key Points:**
- Calculated at year-end transition (iteration = 1, prev_data = 1)
- Formula: `(Total Available + Prev Year) - Total Taken`
- Capped at `balance_carry_over_cap`
- Reset to 0 if `is_balance_carry_over = 0`
- Reset to 0 if front-loaded
- Stored in: `Sick_Time_Accrual_Processed_Data.Prev_Year_Sick_Time_Available`

### Balance Cap Implementation

#### Maximum Accrual Per Year Cap

**Location:** `usp_sick_time_calculations` (Lines 1490-1524, 2533-2567)

**Actual Implementation:**
```sql
-- Cap enforcement during accrual calculation
totalsicktimeavailable = 
  iif(aggr.front_load_hours > 0, 
      -- Front-loaded: apply cap immediately
      CASE
        WHEN aggr.max_accrual_per_year > 0
             AND aggr.front_load_hours >= aggr.max_accrual_per_year THEN
          aggr.max_accrual_per_year
        ELSE
          aggr.front_load_hours
      END,
      -- Regular accrual: check if at cap
      CASE
        WHEN (aggr.is_carry_on_rehire = 1
              AND DATEDIFF(DAY, aggr.prevworkeddate, ...) > aggr.rehired_days) THEN
          -- Rehire scenario: start fresh with calculated amount (capped)
          iif(aggr.calculated_sick_time > aggr.max_accrual_per_year
              AND aggr.max_accrual_per_year > 0, 
              aggr.max_accrual_per_year, 
              aggr.calculated_sick_time)
        WHEN aggr.max_accrual_per_year > 0
             AND (maxreachedemp.total_sick_time_availble + ... >= aggr.max_accrual_per_year) THEN
          0  -- Already at cap, no new accrual
        ELSE
          CASE
            WHEN aggr.max_accrual_per_year > 0
                 AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
              0  -- Previous year balance already at cap
            WHEN aggr.max_accrual_per_year > 0
                 AND (aggr.calculated_sick_time + aggr.prevyearsicktimeavailable 
                      >= aggr.max_accrual_per_year) THEN
              -- Partial accrual up to cap
              iif(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable,
                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable, 
                  0)
            ELSE
              aggr.calculated_sick_time  -- Under cap, full accrual
          END
      END)
```

**Key Points:**
- Cap logic checks: `(Total_Sick_Time_Available + Prev_Year_Available) >= Max_Accrual_Per_Year`
- If at cap: New accrual = 0
- If approaching cap: New accrual = (Cap - Current Total)
- Cap = 0 means unlimited accrual
- Cap applies to sum of current year + previous year carry over

#### Available Balance Cap

**Location:** Rule configuration (lines 180, 228, 298, etc.)

**Key Points:**
- Separate from accrual cap
- Limits maximum **usable** balance at any time
- Example: California allows 80 hours accrual but only 40 hours available for use
- Not enforced in accrual calculations (enforced at usage/display time)

### Rehire Logic Implementation

#### Rehire Detection

**Location:** `usp_sick_time_process` (Lines 777-803, 1298-1368)

**Actual Implementation:**
```sql
-- Detect rehire based on gap in work dates
SELECT 
  isnull(cur.client_id, hist.client_id) AS Client_Id,
  isnull(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
  hist.last_worked_date,
  cur.rule_id,
  DATEDIFF(DAY, hist.last_worked_date, 
           isnull(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg,
  CONVERT(BIT, 0) AS is_new
INTO #tmp_for_rehiregapcheck
FROM #tmp_hist AS hist  -- Historical last worked dates
JOIN #cur cur ON cur.client_id = hist.client_id
             AND cur.eor_employee_id = hist.eor_employee_id
             AND cur.rule_id = hist.rule_id

-- Mark as rehire in employee work days
UPDATE #employee_work_days_final
SET is_rehire = 
  CASE
    WHEN is_carry_on_rehire = 1
         AND DATEDIFF(DAY, prev_work_end_date, work_start_date) > rehired_days THEN
      1
    ELSE
      0
  END
```

**Key Points:**
- Compares gap between `last_worked_date` (from history) and current `work_start_date`
- Gap > `rehired_days` triggers rehire status
- Stored in: `#employee_work_days_final.is_rehire` (temporary)
- Used to determine if balance should reset

#### Rehire Balance Reset

**Location:** `usp_sick_time_calculations` (Lines 1325-1368, 2007-2031, 2900-2927)

**Actual Implementation:**
```sql
-- Reset logic on rehire
UPDATE procData
SET 
  -- If rehire: use only current period hours, else accumulate
  procData.Total_Worked_Hours = 
    iif(rdata.isrehire = 1, 
        rdata.totalworkedhours,  -- Reset to current only
        procData.total_worked_hours + rdata.totalworkedhours),  -- Accumulate
        
  -- If rehire: use only current accrual, else accumulate with cap logic
  procData.Total_Sick_Time_Availble = 
    iif(rdata.isrehire = 1, 
        rdata.totalsicktimeavailable,  -- Reset to newly calculated
        ...cap logic...),
        
  -- If rehire: use only current period taken, else accumulate
  procData.Total_Sick_Time_Taken = 
    iif(rdata.isrehire = 0, 
        procData.total_sick_time_taken + rdata.totalsicktimetaken, 
        rdata.totalsicktimetaken),  -- Reset to current only
        
  -- If rehire: reset previous year balance to 0
  procData.prev_year_sick_time_available = 
    iif(rdata.front_load_hours > 0, 0, 
        iif(rdata.isrehire = 0, 
            procData.prev_year_sick_time_available, 
            0)),  -- Reset on rehire
            
  -- Store rehire date
  procData.Rehire_Date = isnull(rdata.rehiredate, procData.rehire_date)
```

**Key Points:**
- When `is_carry_on_rehire = 1` AND gap > `rehired_days`: Reset all balances
- When `is_carry_on_rehire = 0`: Balance preserved (no reset)
- Rehire date stored for audit trail
- Work days counter also reset

#### Rehire with Balance Preservation

**Location:** `usp_sick_time_calculations` (Line 2034, 2927, 3066-3086)

**Implementation:**
```sql
-- Preserve previous year balance if is_carry_on_rehire = 0
procData.prev_year_sick_time_available = 
  iif(rdata.isrehire = 0, 
      procData.prev_year_sick_time_available,  -- Preserve
      0)  -- Reset if rehire
```

**Key Points:**
- `is_carry_on_rehire = 0` means "do NOT reset on rehire" (preserve balance)
- `is_carry_on_rehire = 1` means "reset on rehire" (start fresh)
- Note: Field naming is inverse - 0 = carry/preserve, 1 = reset

### Data Flow Through Tables

```
1. Raw Timecard Data
   └─> Tc_Timecard_Gross.G_Hours
       └─> Tc_Timecard_Gross.Sick_Time_Hours (calculated based on exempt status)

2. Weekly Aggregation
   └─> Sick_Time_Accrual_Caps_Weekly_Data
       ├─> worked_hours (accrual eligible hours)
       ├─> sick_time_applied_hours (sick time used)
       ├─> first_worked_date (min work_start_date)
       ├─> last_worked_date (max work_end_date)
       └─> is_processed (0 = pending, 1 = processed)

3. Processed Data (Current State)
   └─> Sick_Time_Accrual_Processed_Data (Client-based)
       ├─> Total_Worked_Hours (cumulative all-time)
       ├─> Total_Sick_Time_Availble (current year accrued)
       ├─> Total_Sick_Time_Taken (current year used)
       ├─> Prev_Year_Sick_Time_Available (carried from prior year)
       ├─> First_Worked_Date (first work date for client)
       ├─> Last_Worked_Date (most recent work date)
       ├─> Num_Worked_Days (cumulative work days count)
       ├─> Is_Eligible (current eligibility status)
       ├─> Rehire_Date (date of rehire if applicable)
       └─> Partial_Hours (fractional hours for next accrual)
       
   └─> Pool_Sick_Time_Accrual_Processed_Data (Pool-based)
       └─> Same structure for pooled clients

4. Historical Snapshots
   └─> Sick_Time_Accrual_Processed_History_Data
       └─> Stores snapshot after each processing run
   └─> Pool_Sick_Time_Accrual_Processed_History_Data
       └─> Stores pool snapshots

5. Pay Sheet Linkage
   └─> Sick_Time_Pay_Sheet
       ├─> Pay_Sheet_Id (links to paycheck)
       └─> Sick_Time_Processed_History_Id (links to history snapshot)
```

### Eligible Hours Determination

**Location:** `usp_get_sick_time_data_for_weekly_processing` (Lines 100-121, 219-240, 341-362)

**Implementation:**
```sql
-- Only count hours if applicable rule exists for the employee
worked_hours = 
  CASE
    WHEN EXISTS(
      SELECT 1
      FROM #tmp_sick_accrual_rule sickRule
      WHERE sickRule.state = tcg.work_state
        AND sickRule.city = COALESCE(map.city, '')
        AND tcg.work_start_date >= sickRule.effective_date
        AND (
          -- Pool rule
          (sheet.client_id = sickrule.clientid
           AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
          -- Client-employee rule
          OR (sheet.eor_employee_id = sickRule.eoremployeeid
              AND sheet.client_id = sickRule.clientid
              AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL)
          -- Client rule
          OR (sheet.client_id = sickRule.clientid
              AND sickRule.client_sick_time_rule_id IS NOT NULL)
          -- Standard rule
          OR (sickRule.eoremployeeid IS NULL
              AND sickRule.clientid IS NULL)
        )
    ) THEN
      tcg.sick_time_hours
    ELSE
      0  -- No applicable rule, no accrual
  END
```

**Key Points:**
- Hours only count if work date >= rule effective date
- Hierarchy: Pool Rule > Client-Employee Rule > Client Rule > Standard Rule
- Rule must match work state and city
- Prevents accrual for states/cities without rules

### Special Handling

#### Exempt vs. Non-Exempt Logic

**Purpose:** Convert daily rates to hourly equivalents for sick time tracking

**Implementation in `usp_sick_time_process`:**
```sql
-- Determine if employee is exempt
IsExempt = 
  CASE
    WHEN (sched_occ.description LIKE '%exempt%'
          AND sched_occ.description NOT LIKE '%non-exempt%')
         OR ISNULL(pt.Is_Daily_Pay, 0) = 1
    THEN 1
    ELSE 0
  END
```

**Conversion Logic:**
- **G_Hours > 1:** Treat as hours (no conversion)
- **G_Hours <= 1:** Treat as days, convert: `G_Hours * 8 * number_of_days`
- Applied before sick time calculations begin

#### Negative Adjustments / Voids

**Location:** `usp_sick_time_process` (Lines 513-524, 677-688)

**Implementation:**
```sql
-- Handle negative adjustments (voids)
UPDATE Neg
SET neg.sick_time_hours = -1 * tcgo.sick_time_hours
FROM #tmp neg
JOIN CapsPay.Tc_Timecard_Header tcho 
  ON neg.timecard_header_adjusted_from_id = tcho.timecard_header_id
JOIN CapsPay.tc_timecard_gross tcgo 
  ON tcgo.timecard_header_id = tcho.timecard_header_id
     AND tcgo.work_start_date = neg.work_start_date
     AND tcgo.work_end_date = neg.work_end_date
     AND -1 * tcgo.g_hours = neg.g_hours
WHERE Neg.is_negative_adjustment = 1
```

**Key Points:**
- Negative adjustments reverse previous hours
- Matched by work dates and hours (negative amount)
- Reduces both accrued and taken hours
- Excluded from eligibility calculations

### Migrated Employee Handling

**Location:** `usp_sick_time_calculations` (Lines 1867-1995, 1935-1958)

**Purpose:** Handle employees migrated from legacy systems with pre-existing balances

**Implementation:**
```sql
-- Check eligibility for migrated employees
SELECT msg.Eor_Employee_Id, msg.Client_Id, msg.Rule_Id
INTO #eligible
FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
JOIN #tmp_sick_accrual_rule sr ON sr.Rule_Id = msg.Rule_Id
WHERE sr.Employee_Min_Work_Hours <= (msg.Migrated_Total_Worked_Hours 
                                      + msg.Total_Worked_Hours)
  AND sr.Employee_Min_Work_Days <= (msg.Migrated_Total_Number_Of_Days 
                                     + msg.Total_Number_Of_Days)
  AND sr.Wait_Period_Days <= DATEDIFF(DAY, msg.Migrated_First_Work_Start_Date, GETDATE())
  AND msg.Is_Rehire = 0
```

**Key Points:**
- Migrated hours and days added to current totals for eligibility
- `Migrated_First_Work_Start_Date` used for wait period calculation
- Migrated employees tracked in: `Migrated_Employees_Sick_Time_Eligibility_Data`
- Allows seamless transition from legacy systems

---

## Complete Calculation Flow

### End-to-End Processing

```
┌─────────────────────────────────────────┐
│  1. Invoice Group Processing Triggered  │
│     (PreInvoiceAuditServiceImpl)        │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  2. Retrieve Applicable Sick Time Rule  │
│     - Check employee work location      │
│     - Identify jurisdiction             │
│     - Load rule configuration           │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  3. Check Employee Eligibility          │
│     ✓ Wait period satisfied?            │
│     ✓ Min work hours met?               │
│     ✓ Min work days met?                │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  4. Check Rehire Status                 │
│     - Calculate days since last worked  │
│     - Determine if rehire threshold met │
│     - Reset balance if required         │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  5. Calculate New Accrual               │
│     Formula:                            │
│     Accrual = (Hours / Min_Hours) * Rate│
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  6. Apply Annual Accrual Cap            │
│     - Get current year total            │
│     - Compare against max               │
│     - Adjust if exceeds cap             │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  7. Calculate Sick Time Usage           │
│     - Check for sick time pay codes     │
│     - Sum hours used in current check   │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  8. Update Balance                      │
│     New Balance = Current + Accrued - Used│
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  9. Store to History Tables             │
│     - Sick_Time_Processed_History       │
│     - Sick_Time_Pay_Sheet_History       │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│  10. Generate Check Stub Display        │
│      - Accrued hours this check         │
│      - Used hours this check            │
│      - Final balance                    │
└─────────────────────────────────────────┘
```

---

## Examples and Use Cases

### Complete Example: New Employee Full Cycle

#### Initial Setup
```
Employee: John Doe
Location: Los Angeles, California
First Work Date: January 1, 2026
Current Date: April 5, 2026

Applicable Rule: California General Sick Time
- Wait_Period_Days: 90
- Employee_Min_Work_Hours: 0
- Employee_Min_Work_Days: 0
- Accrual_Min_Hours: 30
- Accrual_Rate: 1
- Max_Accrual_Per_Year: 48
- Is_Carry_On_Rehire: 1
- Rehired_Days: 180
- Is_Balance_Carry_Over: 1
- Balance_Carry_Over_Cap: 40
```

#### Month 1: January 2026
```
Hours Worked: 80 hours
Days Worked: 10 days

Eligibility Check:
- Days since first work: 31 days (< 90) ✗
- Result: NOT ELIGIBLE YET

Accrual: 0 hours (not eligible)
Balance: 0 hours
```

#### Month 2: February 2026
```
Hours Worked: 120 hours (cumulative: 200)
Days Worked: 15 days (cumulative: 25)

Eligibility Check:
- Days since first work: 59 days (< 90) ✗
- Result: NOT ELIGIBLE YET

Accrual: 0 hours (not eligible)
Balance: 0 hours
```

#### Month 3: March 2026
```
Hours Worked: 160 hours (cumulative: 360)
Days Worked: 20 days (cumulative: 45)

Eligibility Check:
- Days since first work: 89 days (< 90) ✗
- Result: NOT ELIGIBLE YET

Accrual: 0 hours (not eligible)
Balance: 0 hours
```

#### Month 4: April 2026 (Week 1)
```
Hours Worked: 40 hours (cumulative: 400)
Days Worked: 5 days (cumulative: 50)
Current Date: April 5, 2026

Eligibility Check:
- Days since first work: 95 days (>= 90) ✓
- Result: NOW ELIGIBLE!

Accrual Calculation:
Total hours worked = 400 hours
Accrual = (400 / 30) * 1 = 13.33 hours

Annual Cap Check:
Current year total = 0
New accrual = 13.33
Total = 13.33 (< 48) ✓

Usage: 0 hours

Final Balance: 0 + 13.33 - 0 = 13.33 hours

Check Stub Display:
┌─────────────────────────────────┐
│ Sick Time Summary               │
├─────────────────────────────────┤
│ Previous Balance:      0.00 hrs │
│ Accrued This Check:   13.33 hrs │
│ Used This Check:       0.00 hrs │
│ Current Balance:      13.33 hrs │
└─────────────────────────────────┘
```

### Complete Example: Employee Using Sick Time

```
Employee: Jane Smith
Previous Balance: 20 hours
Hours Worked This Period: 60 hours
Sick Time Used: 8 hours

Accrual Calculation:
Accrual = (60 / 30) * 1 = 2 hours

Balance Calculation:
New Balance = 20 + 2 - 8 = 14 hours

Check Stub Display:
┌─────────────────────────────────┐
│ Sick Time Summary               │
├─────────────────────────────────┤
│ Previous Balance:     20.00 hrs │
│ Accrued This Check:    2.00 hrs │
│ Used This Check:       8.00 hrs │
│ Current Balance:      14.00 hrs │
└─────────────────────────────────┘
```

---

## Troubleshooting Common Issues

### Issue 1: Employee Not Accruing Sick Time

**Symptoms:**
- Employee has worked sufficient hours
- No sick time showing on check stub

**Troubleshooting Steps:**
1. Check eligibility criteria
   - Verify wait period has passed
   - Confirm minimum work hours met
   - Confirm minimum work days met

2. Check rule configuration
   - Verify rule exists for employee's jurisdiction
   - Check rule is active
   - Verify accrual rate is not zero

3. Check annual cap
   - Verify employee hasn't hit max accrual cap
   - Check year-to-date accrual total

**SQL Query to Diagnose:**
```sql
-- Check employee eligibility
-- Uses actual database schema with Tc_Timecard_Gross.G_Hours
SELECT 
    ps.Eor_Employee_Id,
    ig.Client_Id,
    MIN(tcg.Work_Start_Date) AS First_Work_Date,
    DATEDIFF(DAY, MIN(tcg.Work_Start_Date), GETDATE()) AS Days_Since_First_Work,
    SUM(tcg.G_Hours) AS Total_Hours_Worked,
    COUNT(DISTINCT CAST(tcg.Work_Start_Date AS DATE)) AS Total_Days_Worked,
    star.Wait_Period_Days,
    star.Employee_Min_Work_Hours,
    star.Employee_Min_Work_Days,
    CASE 
        WHEN DATEDIFF(DAY, MIN(tcg.Work_Start_Date), GETDATE()) >= star.Wait_Period_Days
             AND SUM(tcg.G_Hours) >= star.Employee_Min_Work_Hours
             AND COUNT(DISTINCT CAST(tcg.Work_Start_Date AS DATE)) >= star.Employee_Min_Work_Days
        THEN 'ELIGIBLE'
        ELSE 'NOT ELIGIBLE'
    END AS Eligibility_Status
FROM CapsPay.Tc_Timecard_Gross tcg
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
LEFT JOIN CapsPay.Sick_Time_Accrual_Rule star ON star.Rule_Id = @RuleId  -- Rule determined by jurisdiction
WHERE ps.Eor_Employee_Id = @EmployeeId
  AND ig.Client_Id = @ClientId
  AND ps.Is_Deleted = 0
  AND tch.Is_Deleted = 0
  AND tcg.Is_Deleted = 0
GROUP BY ps.Eor_Employee_Id, ig.Client_Id,
         star.Wait_Period_Days, star.Employee_Min_Work_Hours, 
         star.Employee_Min_Work_Days;
```

### Issue 2: Incorrect Accrual Amount

**Symptoms:**
- Sick time is accruing but amount seems wrong

**Troubleshooting Steps:**
1. Verify correct rule is being applied
   - Check jurisdiction (city vs state vs general)
   - Confirm rule priority

2. Recalculate manually
   - Get total hours worked
   - Apply formula: (Hours / Min_Hours) * Rate
   - Compare with system calculation

3. Check for partial periods
   - Verify if employee worked full period
   - Check for mid-period changes

**SQL Query to Diagnose:**
```sql
-- Check accrual calculation
-- Uses actual database schema with Tc_Timecard_Gross.G_Hours
SELECT 
    ps.Eor_Employee_Id,
    ig.Client_Id,
    SUM(tcg.G_Hours) AS Total_Hours_Worked,
    star.Accrual_Min_Hours,
    star.Accrual_Rate,
    (SUM(tcg.G_Hours) / star.Accrual_Min_Hours) * star.Accrual_Rate AS Calculated_Accrual,
    stph.Accrued_Hours AS System_Accrual,
    CASE 
        WHEN ABS((SUM(tcg.G_Hours) / star.Accrual_Min_Hours) * star.Accrual_Rate - stph.Accrued_Hours) > 0.01
        THEN 'MISMATCH'
        ELSE 'MATCH'
    END AS Validation_Status
FROM CapsPay.Tc_Timecard_Gross tcg
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
INNER JOIN CapsPay.Sick_Time_Accrual_Rule star ON star.Rule_Id = @RuleId
LEFT JOIN CapsPay.Sick_Time_Processed_History stph 
    ON ps.Eor_Employee_Id = stph.Eor_Employee_Id 
    AND ig.Client_Id = stph.Client_Id
    AND star.Rule_Id = stph.Rule_Id
WHERE ps.Eor_Employee_Id = @EmployeeId
  AND ig.Client_Id = @ClientId
  AND tcg.Work_Start_Date BETWEEN @StartDate AND @EndDate
  AND ps.Is_Deleted = 0
  AND tch.Is_Deleted = 0
  AND tcg.Is_Deleted = 0
GROUP BY ps.Eor_Employee_Id, ig.Client_Id,
         star.Accrual_Min_Hours, star.Accrual_Rate, stph.Accrued_Hours;
```

### Issue 3: Balance Not Carrying Over

**Symptoms:**
- Employee had balance at year-end
- New year shows zero balance

**Troubleshooting Steps:**
1. Check carry over configuration
   - Verify `Is_Balance_Carry_Over = 1`
   - Check `Balance_Carry_Over_Cap`

2. Check year-end balance
   - Verify balance existed at year-end
   - Check if balance exceeded carry over cap

3. Check carry over job execution
   - Verify year-end process ran
   - Check job logs for errors

### Issue 4: Rehire Not Resetting Balance

**Symptoms:**
- Employee rehired after long gap
- Old balance still showing

**Troubleshooting Steps:**
1. Check rehire configuration
   - Verify `Rehired_Days` threshold
   - Check `Is_Carry_On_Rehire` setting

2. Calculate gap manually
   - Get last work date from previous employment
   - Get first work date of new employment
   - Compare gap against threshold

3. Check rehire job execution
   - Verify rehire detection logic ran
   - Check for manual overrides

---

## Summary Checklist

### For Developers
- [ ] Understand eligibility calculation logic
- [ ] Understand accrual formula and components
- [ ] Know how to apply annual caps
- [ ] Understand rehire threshold logic
- [ ] Know balance carry over rules
- [ ] Familiar with jurisdiction-specific variations
- [ ] Can troubleshoot common calculation issues

### For QA
- [ ] Test all eligibility scenarios
- [ ] Verify accrual calculations with different rates
- [ ] Test annual cap enforcement
- [ ] Test rehire logic with various gap periods
- [ ] Test year-end carry over scenarios
- [ ] Validate jurisdiction-specific rules
- [ ] Test edge cases (partial hours, multiple checks, etc.)

### For Support
- [ ] Can explain eligibility to clients
- [ ] Can explain accrual calculations
- [ ] Understand when to check rule configuration
- [ ] Know how to diagnose accrual issues
- [ ] Can explain jurisdiction differences
- [ ] Know where to find rule settings in database

### For Implementation
- [ ] Know how to configure rules for new jurisdictions
- [ ] Understand client requirements gathering
- [ ] Can map client policies to system rules
- [ ] Know testing requirements for go-live
- [ ] Understand migration from legacy systems

---

## Additional Resources

### Related Documentation
- [CPY-2727: Sick Time Live Balances Specification](CPY-2727/CPY-2727-sick-time-live-balances-specs.md)
- [Sick Time Tables and Relationships](./SICK_TIME_TABLES_AND_RELATIONSHIPS.md)
- CapsPay Database Schema Documentation
- Sick Time Compliance Requirements by Jurisdiction

### Stored Procedures Reference
- `usp_update_sick_time_hours` - Main update procedure
- `usp_sick_time_process` - Regular sick time processing
- `usp_sick_time_process_Chicago` - Chicago-specific logic
- `usp_sick_time_process_west_hollywood` - West Hollywood logic
- `usp_general_sick_time` - General sick time logic
- `usp_checkstub_sick_time` - Check stub data retrieval
- `usp_checkstub_sick_balance` - Balance retrieval

### Tables Reference
- `CapsPay.Sick_Time_Accrual_Rule` - Rule configuration
- `CapsPay.Sick_Time_Processed_History` - Processing history
- `CapsPay.Sick_Time_Pay_Sheet_History` - Pay sheet linkage
- `CapsPay.Eor_Employee` - Employee master data
- `CapsPay.Timecard` - Time entry data

---

## Appendix A: Production Sick Time Rules Data

### Overview

The following table contains actual sick time rules configured in the CapsPay system as of April 5, 2026. This data represents real-world configurations across multiple jurisdictions and can be used as a reference when implementing, testing, or troubleshooting sick time calculations.

### Key Observations from Production Data

#### Active Rules Summary
- **Total Active Rules:** 50+ across 20+ states and cities
- **Most Common Accrual Rate:** 1 hour per 30 hours worked
- **Typical Annual Caps:** Range from 40 to 96 hours
- **Wait Periods:** Commonly 0, 90, 120, or 180 days

#### Notable Rule Variations

**California (Multiple Jurisdictions):**
- Statewide: 1 hour per 30 hours, 80 hour cap, 90-day wait
- Los Angeles: 1 hour per 30 hours, 80 hour cap, 48 hour available balance
- San Francisco: 1 hour per 30 hours, 80 hour cap
- West Hollywood: Unique rates (0.0235 and 0.0390 based on leave type)
- Oakland, Berkeley, Emeryville, Santa Monica, San Diego: Variations on state rule

**Illinois:**
- Chicago (Legacy Rule #9): Inactive, 1 hour per 40 hours
- Chicago Paid Leave (Rule #52): Active, 1 hour per 35 hours, 90-day wait
- Cook County: Similar to Chicago with variations
- Illinois State (Rule #48): 1 hour per 40 hours, 90-day wait

**Washington:**
- State: 1 hour per 40 hours
- Seattle: 1 hour per 30 hours
- Tacoma: 1 hour per 40 hours

**New York:**
- State: 1 hour per 30 hours, 56 hour cap
- New York City: 1 hour per 30 hours, 56 hour cap, 180-day rehire threshold

### Production Rules Data Table

| Rule_Id | Rule_Name | State | City | Accrual_Min_Hours | Accrual_Rate | Max_Accrual_Per_Year | Wait_Period_Days | Balance_Carry_Over_Cap | Available_Balance_Cap | Is_Active | Notes |
|---------|-----------|-------|------|-------------------|--------------|---------------------|------------------|------------------------|---------------------|-----------|-------|
| 1 | CA SICK TIME | CA | | 30 | 1.0000 | 80 | 90 | 80 | 40 | ✓ | Standard CA statewide |
| 2 | CA OAKLAND SICK TIME | CA | OAKLAND | 30 | 1.0000 | 80 | 0 | 80 | 80 | ✓ | No wait period |
| 3 | CA SFO SICK TIME | CA | SAN FRANCISCO | 30 | 1.0000 | 80 | 0 | 80 | 80 | ✓ | No wait period |
| 5 | NY NEW YORK CITY | NY | NEW YORK CITY | 30 | 1.0000 | 56 | 0 | 56 | 56 | ✓ | Shows last period balance |
| 6 | OR SICK TIME | OR | | 30 | 1.0000 | 40 | 0 | 40 | 40 | ✓ | Oregon statewide |
| 7 | AZ SICK TIME | AZ | | 30 | 1.0000 | 40 | 0 | 40 | 40 | ✓ | 270-day rehire |
| 8 | CA LA SICK TIME | CA | LOS ANGELES | 30 | 1.0000 | 80 | 0 | 80 | 48 | ✓ | Lower available cap |
| 9 | IL CHICAGO | IL | CHICAGO | 40 | 1.0000 | 40 | 180 | 20 | 40 | ✗ | Legacy - Inactive |
| 10 | MA SICK TIME | MA | | 30 | 1.0000 | 40 | 0 | 40 | 40 | ✓ | Massachusetts statewide |
| 13 | CA SAN DIEGO SICK TIME | CA | SAN DIEGO | 30 | 1.0000 | 80 | 0 | 80 | 40 | ✓ | 180-day rehire |
| 14 | CA SM SICK TIME | CA | SANTA MONICA | 30 | 1.0000 | 80 | 90 | 80 | 80 | ✓ | 90-day wait |
| 18 | NJ SICK TIME | NJ | | 30 | 1.0000 | 40 | 120 | 40 | 40 | ✓ | 120-day wait |
| 20 | WA SICK TIME | WA | | 40 | 1.0000 | 0 | 90 | 40 | 0 | ✓ | No annual cap |
| 25 | NV STATE SICK TIME | NV | | 52 | 1.0000 | 40 | 0 | 40 | 40 | ✓ | Slower accrual |
| 31 | CO SICK TIME | CO | | 30 | 1.0000 | 48 | 0 | 48 | 48 | ✓ | Colorado statewide |
| 32 | CA West Hollywood Compensated Sick | CA | West Hollywood | 1 | 0.0235 | 96 | 90 | 96 | 48 | ✓ | Unique accrual rate |
| 41 | NM SICK TIME | NM | | 30 | 1.0000 | 64 | 0 | 64 | 64 | ✓ | Shows YTD used |
| 45 | SF PUBLIC HEALTH EMERGENCY LEAVE | CA | SAN FRANCISCO | 0 | 0.0000 | 0 | 0 | 0 | 0 | ✓ | Special leave type |
| 46 | MN BLOOMINGTON | MN | BLOOMINGTON | 30 | 1.0000 | 48 | 90 | 80 | 0 | ✓ | Shows YTD used |
| 47 | GENERAL SICK TIME | | | 0 | 0.0000 | 0 | 0 | 0 | 0 | ✓ | Pool/manual tracking |
| 48 | IL SICK TIME | IL | | 40 | 1.0000 | 40 | 90 | 40 | 40 | ✓ | Illinois statewide |
| 49 | MN SICK TIME | MN | | 30 | 1.0000 | 48 | 0 | 80 | 0 | ✓ | Minnesota statewide |
| 50 | IL CHICAGO PAID SICK LEAVE | IL | CHICAGO | 35 | 1.0000 | 40 | 30 | 80 | 0 | ✓ | Effective 2024-07-01 |
| 52 | IL CHICAGO PAID LEAVE | IL | CHICAGO | 35 | 1.0000 | 40 | 90 | 16 | 0 | ✓ | Shows YTD used |
| 53 | CT SICK TIME | CT | | 30 | 1.0000 | 40 | 120 | 40 | 40 | ✓ | Shows both balances |
| 54 | AK PAID SICK LEAVE | AK | | 30 | 1.0000 | 56 | 0 | 0 | 56 | ✓ | Alaska statewide |
| 56 | NE HEALTHY FAMILIES AND WORKPLACES ACT | NE | | 30 | 1.0000 | 56 | 0 | 0 | 56 | ✓ | Nebraska statewide |
| 57 | MI EARNED SICK TIME | MI | | 30 | 1.0000 | 0 | 0 | 72 | 72 | ✓ | Michigan statewide |
| 58 | ME SICK TIME | ME | | 40 | 1.4000 | 40 | 120 | 0 | 80 | ✓ | Higher accrual rate |

### Understanding Key Field Values

#### Accrual_Min_Hours Common Values:
- **1 hour**: Used for percentage-based accruals (e.g., West Hollywood)
- **30 hours**: Most common, means 1 hour per 30 worked
- **35 hours**: Some Chicago rules
- **40 hours**: Washington, Illinois, some others
- **52 hours**: Nevada (slower accrual)

#### Wait_Period_Days Common Values:
- **0 days**: No wait period, immediate eligibility
- **30 days**: Short wait (newer Chicago rule)
- **90 days**: Most common wait period
- **120 days**: New Jersey, Connecticut, Maine, others
- **180 days**: Legacy Chicago rule

#### Rehired_Days Common Values:
- **0 days**: No rehire reset (balance preserved always)
- **120 days**: Minnesota cities
- **180 days**: Common threshold (6 months)
- **270 days**: Arizona (9 months)
- **365 days**: Most common (1 year)

#### Balance_Carry_Over_Cap vs Available_Balance_Cap:
- **Balance_Carry_Over_Cap**: How much carries to next year
- **Available_Balance_Cap**: Maximum usable at any time
- Example: CA Sick Time has 80 carry over cap, 40 available cap

### Real-World Configuration Examples

#### Example 1: California General (Rule #1)
```sql
Rule Configuration:
- Accrual: 1 hour per 30 hours worked
- Annual Cap: 80 hours maximum accrual per year
- Wait Period: 90 days from first work date
- Carry Over: Up to 80 hours to next year
- Available Balance: Maximum 40 hours usable
- Rehire: 365-day gap triggers reset (balance preserved if Is_Carry_On_Rehire=1)
- Check Stub Display: Shows on check stub

Employee working 120 hours:
Accrual = (120 / 30) * 1.0 = 4 hours
```

#### Example 2: West Hollywood Compensated Sick (Rule #32)
```sql
Rule Configuration:
- Accrual: 0.0235 hours per 1 hour worked (2.35%)
- Annual Cap: 96 hours maximum accrual per year
- Wait Period: 90 days
- Carry Over: Up to 96 hours to next year
- Available Balance: Maximum 48 hours usable
- Unique Feature: Percentage-based accrual

Employee working 100 hours:
Accrual = (100 / 1) * 0.0235 = 2.35 hours
```

#### Example 3: Illinois Chicago Paid Leave (Rule #52)
```sql
Rule Configuration:
- Accrual: 1 hour per 35 hours worked
- Annual Cap: 40 hours maximum accrual per year
- Wait Period: 90 days
- Carry Over: Up to 16 hours to next year (low cap)
- Employee Min Work Hours: 80 hours to qualify
- Shows: Last pay period balance AND YTD used

Employee working 140 hours:
Accrual = (140 / 35) * 1.0 = 4 hours
```

#### Example 4: Maine Sick Time (Rule #58)
```sql
Rule Configuration:
- Accrual: 1.4 hours per 40 hours worked (higher rate)
- Annual Cap: 40 hours maximum accrual per year
- Wait Period: 120 days
- Employee Min Work Days: 120 days to qualify
- Available Balance: Maximum 80 hours usable
- Rehire: 365-day gap

Employee working 80 hours:
Accrual = (80 / 40) * 1.4 = 2.8 hours
```

### Special Rule Types

#### General/Pool Sick Time (Rule #47)
- No automatic accrual (0 rate)
- Used for manual entry or pool-based tracking
- Client-specific configurations
- No standard calculations apply

#### Public Health Emergency Leave (Rule #45)
- San Francisco special leave type
- No accrual calculations
- Tracked separately for compliance
- Shows on check stub for transparency

#### Inactive/Legacy Rules
- Rule #9 (IL Chicago): Replaced by newer rules #50 and #52
- Historical data still references these rules
- Important for data migration and reporting

### Data Validation Rules

When configuring new sick time rules, validate:

1. **Accrual Logic**: `Accrual_Min_Hours` and `Accrual_Rate` must be non-negative
2. **Caps Relationship**: `Available_Balance_Cap` should be ≤ `Max_Accrual_Per_Year`
3. **Carry Over**: `Balance_Carry_Over_Cap` should be ≤ `Max_Accrual_Per_Year`
4. **Wait Period**: Should align with jurisdiction requirements
5. **Effective Dates**: Must not overlap with existing rules for same jurisdiction
6. **Min Work Requirements**: Should match jurisdiction mandates

### Using This Data

**For Testing:**
- Use actual rule configurations for test cases
- Test edge cases like West Hollywood's percentage-based accrual
- Verify cap enforcement with real cap values

**For Implementation:**
- Reference similar jurisdictions when configuring new rules
- Understand variations between city and state rules
- Note which features are enabled per jurisdiction

**For Support:**
- Quickly look up rule configurations when troubleshooting
- Explain differences between jurisdictions to clients
- Verify if employee's location has special rules

**For Reporting:**
- Understand which rules show on check stubs
- Know which rules track YTD usage
- Identify rules that show previous period balance

---

**Document End**

**Version:** 1.2  
**Last Updated:** April 8, 2026  
**Maintained By:** CapsPay Development Team  
**Review Cycle:** Quarterly or upon regulatory changes  

**Change Log:**
- v1.2 (April 8, 2026): 
  - Added comprehensive "Implementation Details from Stored Procedures" section
  - Clarified wait period calculation using client-specific first worked date
  - Documented actual database schema and table joins (Tc_Timecard_Gross.G_Hours)
  - Added aggregation specifications (Client_Id, Eor_Employee_Id, Rule_Id, Work_State, City)
  - Documented exempt vs. non-exempt employee hour conversion logic
  - Added actual SQL implementation from three core stored procedures
  - Updated diagnostic SQL queries to use correct table schema
  - Added migrated employee handling documentation
  - Clarified rehire logic with actual code implementation
  - Documented balance carry over calculations with code examples
  - Added balance cap enforcement implementation details
- v1.1 (April 5, 2026): Added Appendix A with production rules data
- v1.0 (April 5, 2026): Initial release

