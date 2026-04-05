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

### Eligibility Criteria

An employee becomes eligible when **ALL** of the following conditions are met:

1. **Wait Period Satisfied**: Current date ≥ First Worked Date + `Wait_Period_Days`
2. **Minimum Work Hours Met**: Total worked hours ≥ `Employee_Min_Work_Hours`
3. **Minimum Work Days Met**: Total worked days ≥ `Employee_Min_Work_Days`

### Calculation Logic

```sql
-- Pseudo-code for eligibility check
DECLARE @IsEligible BIT = 0;
DECLARE @FirstWorkedDate DATE;
DECLARE @TotalWorkedHours DECIMAL(18,2);
DECLARE @TotalWorkedDays INT;

-- Retrieve employee work history
SELECT @FirstWorkedDate = MIN(Work_Date),
       @TotalWorkedHours = SUM(Hours_Worked),
       @TotalWorkedDays = COUNT(DISTINCT Work_Date)
FROM Employee_Timecard_History
WHERE Eor_Employee_Id = @EmployeeId;

-- Check eligibility
IF (DATEDIFF(DAY, @FirstWorkedDate, GETDATE()) >= @Wait_Period_Days
    AND @TotalWorkedHours >= @Employee_Min_Work_Hours
    AND @TotalWorkedDays >= @Employee_Min_Work_Days)
BEGIN
    SET @IsEligible = 1;
END
```

### Example Scenarios

#### Scenario 1: Employee Becomes Eligible
```
Rule Configuration:
- Wait_Period_Days = 90
- Employee_Min_Work_Hours = 40
- Employee_Min_Work_Days = 10

Employee Work History:
- First Worked Date: January 1, 2026
- Total Hours Worked: 120 hours
- Total Days Worked: 15 days
- Current Date: April 5, 2026

Calculation:
✅ Wait Period: 95 days elapsed (90 required) ✓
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

Employee Work History:
- First Worked Date: January 15, 2026
- Total Hours Worked: 60 hours
- Total Days Worked: 8 days
- Current Date: April 5, 2026

Calculation:
✅ Wait Period: 80 days elapsed (90 required) ✗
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
SELECT 
    ee.Eor_Employee_Id,
    ee.First_Name + ' ' + ee.Last_Name AS Employee_Name,
    MIN(tc.Work_Date) AS First_Work_Date,
    DATEDIFF(DAY, MIN(tc.Work_Date), GETDATE()) AS Days_Since_First_Work,
    SUM(tc.Hours_Worked) AS Total_Hours_Worked,
    COUNT(DISTINCT tc.Work_Date) AS Total_Days_Worked,
    stpr.Wait_Period_Days,
    stpr.Employee_Min_Work_Hours,
    stpr.Employee_Min_Work_Days,
    CASE 
        WHEN DATEDIFF(DAY, MIN(tc.Work_Date), GETDATE()) >= stpr.Wait_Period_Days
             AND SUM(tc.Hours_Worked) >= stpr.Employee_Min_Work_Hours
             AND COUNT(DISTINCT tc.Work_Date) >= stpr.Employee_Min_Work_Days
        THEN 'ELIGIBLE'
        ELSE 'NOT ELIGIBLE'
    END AS Eligibility_Status
FROM CapsPay.Eor_Employee ee
LEFT JOIN CapsPay.Timecard tc ON ee.Eor_Employee_Id = tc.Eor_Employee_Id
LEFT JOIN CapsPay.Sick_Time_Accrual_Rule stpr ON ee.State_Id = stpr.State_Id
WHERE ee.Eor_Employee_Id = @EmployeeId
GROUP BY ee.Eor_Employee_Id, ee.First_Name, ee.Last_Name,
         stpr.Wait_Period_Days, stpr.Employee_Min_Work_Hours, 
         stpr.Employee_Min_Work_Days;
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
SELECT 
    ee.Eor_Employee_Id,
    ee.First_Name + ' ' + ee.Last_Name AS Employee_Name,
    SUM(tc.Hours_Worked) AS Total_Hours_Worked,
    stpr.Accrual_Min_Hours,
    stpr.Accrual_Rate,
    (SUM(tc.Hours_Worked) / stpr.Accrual_Min_Hours) * stpr.Accrual_Rate AS Calculated_Accrual,
    stph.Accrued_Hours AS System_Accrual,
    CASE 
        WHEN ABS((SUM(tc.Hours_Worked) / stpr.Accrual_Min_Hours) * stpr.Accrual_Rate - stph.Accrued_Hours) > 0.01
        THEN 'MISMATCH'
        ELSE 'MATCH'
    END AS Validation_Status
FROM CapsPay.Eor_Employee ee
JOIN CapsPay.Timecard tc ON ee.Eor_Employee_Id = tc.Eor_Employee_Id
JOIN CapsPay.Sick_Time_Accrual_Rule stpr ON ee.State_Id = stpr.State_Id
LEFT JOIN CapsPay.Sick_Time_Processed_History stph ON ee.Eor_Employee_Id = stph.Eor_Employee_Id
WHERE ee.Eor_Employee_Id = @EmployeeId
  AND tc.Work_Date BETWEEN @StartDate AND @EndDate
GROUP BY ee.Eor_Employee_Id, ee.First_Name, ee.Last_Name,
         stpr.Accrual_Min_Hours, stpr.Accrual_Rate, stph.Accrued_Hours;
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

**Version:** 1.1  
**Last Updated:** April 5, 2026  
**Maintained By:** CapsPay Development Team  
**Review Cycle:** Quarterly or upon regulatory changes  
**Change Log:**
- v1.1 (April 5, 2026): Added Appendix A with production rules data
- v1.0 (April 5, 2026): Initial release

