# CapsPay Sick Time System - Business Guide

**Document Type:** Product Review & Business Requirements  
**Date:** April 8, 2026  
**Version:** 1.0  
**Audience:** Product Management, Business Stakeholders, Implementation Teams  

---

## Executive Summary

The CapsPay Sick Time System automatically calculates and tracks employee sick time accruals based on local, state, and federal regulations. The system ensures compliance with jurisdiction-specific laws while providing flexible configuration options for client-specific needs.

### Key Capabilities

✅ **Automated Calculations** - Sick time accrues automatically based on hours worked  
✅ **Multi-Jurisdiction Support** - Handles different rules for states, cities, and clients  
✅ **Real-Time Balances** - Employees see current balances on every paycheck  
✅ **Compliance Ready** - Pre-configured rules for 20+ states and cities  
✅ **Flexible Reporting** - Multiple report formats for different stakeholder needs  

---

## Table of Contents

1. [How Sick Time Works](#how-sick-time-works)
2. [Configuration Parameters](#configuration-parameters)
3. [Eligibility Rules](#eligibility-rules)
4. [Accrual Calculation](#accrual-calculation)
5. [Annual Caps and Limits](#annual-caps-and-limits)
6. [Rehire Management](#rehire-management)
7. [Year-End Carry Over](#year-end-carry-over)
8. [Balance Tracking](#balance-tracking)
9. [Available Reports](#available-reports)
10. [Common Jurisdictions](#common-jurisdictions)
11. [Business Scenarios](#business-scenarios)

---

## How Sick Time Works

### Basic Concept

Employees earn sick time based on the hours they work. The system automatically:

1. **Tracks** all hours worked by each employee
2. **Calculates** sick time earned based on jurisdiction rules
3. **Monitors** eligibility requirements (wait periods, minimum hours)
4. **Enforces** annual caps to prevent over-accrual
5. **Displays** current balances on employee paychecks
6. **Manages** year-end carryover according to regulations

### The Accrual Process

```
Employee Works 120 Hours
         ↓
System Checks Eligibility (Are they qualified?)
         ↓
System Calculates Accrual (How much do they earn?)
         ↓
System Applies Caps (Are they at their maximum?)
         ↓
Balance Updates on Paycheck
```

### Example

**California Employee:**
- Works 120 hours in a pay period
- California rule: Earn 1 hour of sick time for every 30 hours worked
- Calculation: 120 ÷ 30 = 4 hours of sick time earned
- Result: Employee sees "+4.00 hrs" on their paycheck stub

---

## Configuration Parameters

The system uses configurable parameters to determine how sick time accrues for different jurisdictions and clients.

### Core Parameters

| Parameter Name | What It Controls | Business Impact | Example |
|----------------|------------------|-----------------|---------|
| **Accrual Rate** | How much sick time employees earn | Higher rate = more generous benefit | 1 hour per 30 hours worked |
| **Annual Cap** | Maximum sick time earned per year | Prevents unlimited accumulation | 48 hours per year |
| **Wait Period** | Days before employee becomes eligible | Common in new hire situations | 90 days after first work date |
| **Minimum Work Hours** | Hours needed to qualify | Ensures substantial work commitment | 40 hours total |
| **Minimum Work Days** | Days worked to qualify | Ensures regular employment | 10 days total |
| **Carry Over Cap** | Maximum hours carried to next year | Balances employee benefit and cost | 40 hours maximum |
| **Available Balance Cap** | Maximum usable balance at any time | Controls usage limits | 40 hours can be used |
| **Rehire Threshold** | Days gap that resets balances | Manages returning employees | 180 days (6 months) |

### Parameter Examples by Jurisdiction

#### California (General State Rule)
- **Accrual Rate:** 1 hour per 30 hours worked
- **Annual Cap:** 80 hours per year
- **Wait Period:** 90 days
- **Carry Over Cap:** 80 hours
- **Available Balance:** 40 hours at any time

#### Chicago, Illinois
- **Accrual Rate:** 1 hour per 35 hours worked
- **Annual Cap:** 40 hours per year
- **Wait Period:** 90 days
- **Carry Over Cap:** 16 hours only
- **Minimum Work Hours:** 80 hours required

#### West Hollywood, California
- **Accrual Rate:** 2.35% of hours worked (0.0235 per hour)
- **Annual Cap:** 96 hours per year
- **Wait Period:** 90 days
- **Available Balance:** 48 hours usable

---

## Eligibility Rules

### When Employees Become Eligible

Employees must meet **ALL** of the following requirements:

#### 1. Wait Period Requirement
- Calculated from employee's **first work date** for the client
- Counts calendar days (not workdays)
- Common wait periods: 0, 30, 90, or 120 days

**Example:**
- Employee first works: January 1, 2026
- Wait period: 90 days
- Eligible date: April 1, 2026 (90 days later)

#### 2. Minimum Work Hours
- Total hours worked across all time
- Varies by jurisdiction (0 to 100 hours common)
- Ensures meaningful work commitment

**Example:**
- Jurisdiction requires: 40 hours minimum
- Employee has worked: 120 hours total
- Requirement: ✓ Met

#### 3. Minimum Work Days
- Total days worked (distinct dates)
- Less common than hour requirements
- Used in specific jurisdictions

**Example:**
- Jurisdiction requires: 10 days minimum
- Employee has worked: 15 different days
- Requirement: ✓ Met

### Eligibility Override

Some clients can **force eligibility** for specific employees, bypassing the standard requirements. This is used for:
- Executive hires with negotiated benefits
- Special employment agreements
- Legacy employee grandfathering

---

## Accrual Calculation

### How Accruals Work

The basic formula is simple:

```
Sick Time Earned = (Hours Worked ÷ Accrual Minimum) × Accrual Rate
```

### Real-World Examples

#### Example 1: California Standard
- **Hours Worked:** 120 hours
- **Accrual Minimum:** 30 hours (1 hour earned per 30 worked)
- **Accrual Rate:** 1.0
- **Calculation:** (120 ÷ 30) × 1.0 = 4.0 hours
- **Result:** Employee earns 4 hours of sick time

#### Example 2: Chicago
- **Hours Worked:** 140 hours
- **Accrual Minimum:** 35 hours (1 hour earned per 35 worked)
- **Accrual Rate:** 1.0
- **Calculation:** (140 ÷ 35) × 1.0 = 4.0 hours
- **Result:** Employee earns 4 hours of sick time

#### Example 3: West Hollywood (Percentage-Based)
- **Hours Worked:** 100 hours
- **Accrual Minimum:** 1 hour
- **Accrual Rate:** 0.0235 (2.35% of hours)
- **Calculation:** (100 ÷ 1) × 0.0235 = 2.35 hours
- **Result:** Employee earns 2.35 hours of sick time

#### Example 4: Partial Accrual
- **Hours Worked:** 45 hours
- **Accrual Minimum:** 30 hours
- **Accrual Rate:** 1.0
- **Calculation:** (45 ÷ 30) × 1.0 = 1.5 hours
- **Result:** Employee earns 1.5 hours (partial accruals allowed)

### When Accruals Occur

- Calculated **every paycheck**
- Based on hours worked in that pay period
- Automatically added to employee balance
- Displayed on paycheck stub

---

## Annual Caps and Limits

### Why Caps Exist

Annual caps prevent unlimited sick time accumulation and control employer costs while meeting regulatory requirements.

### Two Types of Caps

#### 1. Accrual Cap (Annual Maximum)
- Maximum sick time that can be **earned** in one year
- Resets every January 1st
- Common values: 40-80 hours per year

#### 2. Available Balance Cap
- Maximum sick time that can be **used** at any time
- Does not reset annually
- Often lower than accrual cap

### How Caps Work

#### Scenario 1: Under the Cap
```
Employee Status:
- Current year accrued: 35 hours
- New accrual this paycheck: 4 hours
- Annual cap: 48 hours

Result:
- 35 + 4 = 39 hours (under cap)
- Employee receives full 4 hours
- New balance: 39 hours
```

#### Scenario 2: Approaching the Cap
```
Employee Status:
- Current year accrued: 46 hours
- New accrual this paycheck: 4 hours
- Annual cap: 48 hours

Result:
- 46 + 4 = 50 hours (would exceed cap)
- Employee receives only 2 hours (to reach 48)
- New balance: 48 hours (capped)
- 2 hours "lost" due to cap
```

#### Scenario 3: Already at Cap
```
Employee Status:
- Current year accrued: 48 hours
- New accrual this paycheck: 4 hours
- Annual cap: 48 hours

Result:
- Already at maximum
- Employee receives 0 hours
- Balance remains: 48 hours
- 4 hours "lost" - at cap
```

### California Example
- **Accrual Cap:** 80 hours per year can be earned
- **Available Balance:** Only 40 hours can be used at any time
- **Result:** Employee can accumulate up to 80 hours, but can only use 40 at a time

---

## Rehire Management

### What Happens When Employees Return

When an employee leaves and later returns to work, the system determines whether to:
- **Preserve** their previous sick time balance, OR
- **Reset** their balance to zero (fresh start)

### The Rehire Threshold

A configurable number of days determines the cutoff:

```
Gap Between Last Work and Return > Rehire Threshold
    ↓
Reset Balance
```

### Rehire Scenarios

#### Scenario 1: Short Gap - Balance Preserved
```
Employee History:
- Last worked: February 15, 2026
- Returns to work: March 20, 2026
- Gap: 33 days
- Rehire threshold: 180 days
- Previous balance: 25 hours

Result:
- 33 days < 180 days
- Balance PRESERVED
- Employee starts with 25 hours
```

#### Scenario 2: Long Gap - Balance Reset
```
Employee History:
- Last worked: June 1, 2025
- Returns to work: April 1, 2026
- Gap: 304 days
- Rehire threshold: 180 days
- Previous balance: 35 hours

Result:
- 304 days > 180 days
- Balance RESET to 0
- Employee starts fresh
```

### Configuration Options

Clients can choose:
- **Reset on Rehire:** Start employees fresh after long gaps
- **Preserve on Rehire:** Keep balances for returning employees
- **Custom Thresholds:** Set different day counts (90, 180, 270, or 365 days common)

### Business Impact

- **Preserve Balance:** More employee-friendly, encourages returns
- **Reset Balance:** Lower cost, standard for seasonal workers
- **Common Practice:** 180-day (6-month) threshold is most typical

---

## Year-End Carry Over

### What Happens on December 31st

At year-end, the system determines how much unused sick time carries forward to the next year.

### Carry Over Rules

#### Option 1: Carry Over Allowed
```
Year-End Balance: 55 hours
Carry Over Cap: 40 hours

Result for Next Year:
- Carries forward: 40 hours (capped)
- Forfeited: 15 hours
- Starting balance Jan 1: 40 hours
```

#### Option 2: No Carry Over
```
Year-End Balance: 30 hours
Carry Over: Disabled

Result for Next Year:
- Carries forward: 0 hours
- Forfeited: 30 hours
- Starting balance Jan 1: 0 hours
```

#### Option 3: Full Carry Over (Unlimited)
```
Year-End Balance: 100 hours
Carry Over Cap: Unlimited

Result for Next Year:
- Carries forward: 100 hours
- Forfeited: 0 hours
- Starting balance Jan 1: 100 hours
```

### Jurisdiction Examples

| Location | Carry Over Policy |
|----------|------------------|
| California | Up to 80 hours can carry over |
| Chicago | Only 16 hours can carry over |
| West Hollywood | Up to 96 hours can carry over |
| Oregon | Up to 40 hours can carry over |

### "Use It or Lose It" Policy

Some jurisdictions require carry over, while others allow "use it or lose it" policies where unused sick time expires at year-end.

---

## Balance Tracking

### How Balances Are Stored

Each employee can have **multiple sick time balances**:

#### Single Jurisdiction Employee
```
Employee: John Doe
Client: ABC Productions
Location: Los Angeles, CA
Rule: California General

Balance:
- ABC Productions + California Rule = 24 hours
```

#### Multi-Jurisdiction Employee
```
Employee: Jane Smith
Client: XYZ Studios
Locations: Los Angeles AND West Hollywood

Balances:
- XYZ Studios + California General = 15 hours
- XYZ Studios + West Hollywood = 8 hours
Total Available: 23 hours (tracked separately)
```

#### Multi-Client Employee
```
Employee: Bob Jones
Works for Two Clients

Balances:
- Client A + California = 20 hours
- Client B + California = 10 hours
Total: 30 hours (separate balances per client)
```

### What Employees See on Paychecks

```
┌─────────────────────────────────────┐
│ SICK TIME SUMMARY                   │
├─────────────────────────────────────┤
│ Previous Balance:      20.00 hours  │
│ Accrued This Period:    4.00 hours  │
│ Used This Period:       8.00 hours  │
│ Current Balance:       16.00 hours  │
└─────────────────────────────────────┘
```

For employees working in multiple jurisdictions:
```
┌─────────────────────────────────────┐
│ SICK TIME - CALIFORNIA GENERAL      │
│ Current Balance:       15.00 hours  │
├─────────────────────────────────────┤
│ SICK TIME - WEST HOLLYWOOD          │
│ Current Balance:        8.00 hours  │
└─────────────────────────────────────┘
```

---

## Available Reports

### 1. Sick Time Balance Report

**Purpose:** View current sick time balances for all employees


**Information Provided:**
- Employee name and ID
- Client name
- Jurisdiction/rule applied
- Current available balance
- Total hours accrued this year
- Total hours taken this year
- Eligibility status
- Last work date

**Filters Available:**
- By client
- By date range
- By employee
- By jurisdiction (state/city)
- By eligibility status

**Export Options:**
- Screen view (dataset)
- Excel export (CSV format)

---

### 2. Grouped Balance Report

**Purpose:** Group balances by sick time rule type

**Report Options:**

#### Report Type 1: Regular Sick Time
- All standard state and city rules
- Excludes special programs (West Hollywood, Public Health, General)

#### Report Type 2: West Hollywood Only
- West Hollywood Compensated Sick
- West Hollywood Compensated PTO
- West Hollywood Uncompensated Leave

#### Report Type 3: General Sick Time Only
- Non-jurisdictional, client-managed sick time
- Manual entry tracking

#### Report Type 4: SF Public Health Emergency Leave
- San Francisco COVID-related sick time
- Special tracking requirements

---

### 3. West Hollywood Specific Reports

**Purpose:** Detailed reporting for West Hollywood jurisdiction requirements

**Special Features:**
- Three balance types displayed (Sick, PTO, Unpaid Leave)
- City compliance formatting
- Custom date ranges

---

### 4. Usage Reports (Client-Specific)

**Purpose:** Track sick time usage for specific client pools

**Example: BMP Corporation Reports**

#### BMP Sick Time Usage Report
- Shows all sick time **used** in date range
- SSN, employee name, pay dates
- Hours taken, gross amount
- Work dates and pay type

#### BMP Sick Balance Report
- Current balances with YTD tracking
- Calculated balance: 80 hours - total used
- Exempt vs non-exempt breakdown
- Pool-based aggregation

#### BMP YTD Report
- Year-to-date sick time summary
- Quarterly breakdowns available

---

### 5. Compliance Reports

**RIPC Quarterly Sick Time Report**
- Specific to RIPC client
- Quarterly compliance tracking
- Oregon sick time regulations

---

## Common Jurisdictions

### State-Level Rules

| State | Accrual Rate | Annual Cap | Wait Period | Notes |
|-------|--------------|------------|-------------|-------|
| **California** | 1 hr per 30 hrs | 80 hours | 90 days | Most common rule |
| **Illinois** | 1 hr per 40 hrs | 40 hours | 90 days | Statewide requirement |
| **Washington** | 1 hr per 40 hrs | No cap | 90 days | Unlimited accrual |
| **Oregon** | 1 hr per 30 hrs | 40 hours | None | Immediate eligibility |
| **New York** | 1 hr per 30 hrs | 56 hours | None | State mandate |
| **Arizona** | 1 hr per 30 hrs | 40 hours | None | Voter initiative |
| **Massachusetts** | 1 hr per 30 hrs | 40 hours | None | Earned sick time |
| **New Jersey** | 1 hr per 30 hrs | 40 hours | 120 days | 120-day wait |
| **Connecticut** | 1 hr per 30 hrs | 40 hours | 120 days | Service workers |
| **Colorado** | 1 hr per 30 hrs | 48 hours | None | HFWA Act |
| **New Mexico** | 1 hr per 30 hrs | 64 hours | None | Shows YTD used |
| **Nevada** | 1 hr per 52 hrs | 40 hours | None | Slower accrual |
| **Minnesota** | 1 hr per 30 hrs | 48 hours | None | Statewide |
| **Michigan** | 1 hr per 30 hrs | 72 hours | None | No cap option |
| **Maine** | 1.4 hrs per 40 hrs | 40 hours | 120 days | Higher rate |

### City-Level Rules (Override State)

| City | State | Accrual Rate | Special Features |
|------|-------|--------------|------------------|
| **Chicago** | IL | 1 hr per 35 hrs | Only 16-hour carryover |
| **Oakland** | CA | 1 hr per 30 hrs | No wait period |
| **San Francisco** | CA | 1 hr per 30 hrs | No wait period, 80-hour cap |
| **Los Angeles** | CA | 1 hr per 30 hrs | 48-hour available cap |
| **San Diego** | CA | 1 hr per 30 hrs | 180-day rehire |
| **Santa Monica** | CA | 1 hr per 30 hrs | 90-day wait period |
| **West Hollywood** | CA | 2.35% of hours | Multiple leave types |
| **Seattle** | WA | 1 hr per 30 hrs | More generous than state |
| **New York City** | NY | 1 hr per 30 hrs | 180-day rehire threshold |
| **Bloomington** | MN | 1 hr per 30 hrs | Shows YTD on stub |

---

## Business Scenarios

### Scenario 1: New Employee in California

**Situation:**
- Employee hired: January 1, 2026
- Works in: Los Angeles, California
- Hours per week: 40 hours

**Timeline:**

**Month 1 (January):**
- Hours worked: 160 hours
- Eligibility: Not yet (need 90 days)
- Accrual: 0 hours (not eligible)

**Month 2 (February):**
- Total hours: 320 hours
- Eligibility: Not yet (only 59 days)
- Accrual: 0 hours (not eligible)

**Month 3 (March):**
- Total hours: 480 hours
- Eligibility: Not yet (only 89 days)
- Accrual: 0 hours (not eligible)

**Early April (Day 91):**
- Total hours: 520 hours
- Eligibility: ✓ YES (90+ days, 520 hours)
- Accrual: (520 ÷ 30) × 1 = 17.33 hours
- Paycheck shows: "+17.33 hours earned"

**Going Forward:**
- Earns 1 hour per 30 worked
- Up to 80 hours per year
- Can use up to 40 hours at any time

---

### Scenario 2: Employee Using Sick Time

**Starting Balance:** 20 hours

**This Pay Period:**
- Hours worked: 60 hours
- Sick time used: 8 hours

**Calculation:**
- Accrued: (60 ÷ 30) × 1 = 2 hours
- Used: 8 hours
- New balance: 20 + 2 - 8 = 14 hours

**Paycheck Shows:**
```
Previous Balance:    20.00 hours
Accrued This Check:   2.00 hours
Used This Check:      8.00 hours
Current Balance:     14.00 hours
```

---

### Scenario 3: Employee at Annual Cap

**Current Status:**
- Year-to-date accrued: 78 hours
- Annual cap: 80 hours
- This period worked: 120 hours

**Calculation:**
- Normal accrual would be: (120 ÷ 30) × 1 = 4 hours
- Current total: 78 hours
- Room to cap: 80 - 78 = 2 hours
- Actual accrual: Only 2 hours (capped)
- Lost: 2 hours

**Employee Communication:**
"You've earned 2.00 hours of sick time this period. Note: You've reached 80 hours for the year (annual maximum). Additional earned time cannot be accrued until next year."

---

### Scenario 4: Multi-Jurisdiction Employee

**Employee Works:**
- 80 hours in Los Angeles (CA General Rule)
- 40 hours in West Hollywood (WH Rule)

**Balances:**

**California General:**
- Previous: 15 hours
- Accrued: (80 ÷ 30) × 1 = 2.67 hours
- New: 17.67 hours

**West Hollywood:**
- Previous: 8 hours
- Accrued: (40 ÷ 1) × 0.0235 = 0.94 hours
- New: 8.94 hours

**Paycheck Shows Both:**
```
CA SICK TIME
  Current Balance: 17.67 hours

WEST HOLLYWOOD SICK
  Current Balance: 8.94 hours
```

---

### Scenario 5: Year-End Carryover

**December 31st Status:**
- Current balance: 55 hours
- Carryover cap: 40 hours

**January 1st Result:**
- Previous year balance: 40 hours (capped)
- Lost: 15 hours (forfeited)
- Current year accrual: 0 hours (new year starts)
- Starting balance: 40 hours

**First paycheck of new year (worked 80 hours):**
- Previous year: 40 hours
- This year accrued: (80 ÷ 30) × 1 = 2.67 hours
- Total available: 42.67 hours

---

### Scenario 6: Returning Employee (Rehire)

**Employee A - Short Gap:**
- Last worked: August 1, 2025
- Returns: October 1, 2025
- Gap: 61 days
- Threshold: 180 days
- Previous balance: 25 hours

**Result:** Balance preserved at 25 hours

**Employee B - Long Gap:**
- Last worked: February 1, 2025
- Returns: October 1, 2025
- Gap: 242 days
- Threshold: 180 days
- Previous balance: 30 hours

**Result:** Balance reset to 0 hours (fresh start)

---

## Key Business Benefits

### For Employees
✅ **Automatic Tracking** - No manual requests needed  
✅ **Transparent Balances** - See current status on every paycheck  
✅ **Fair Accrual** - Earn sick time as you work  
✅ **Multi-Jurisdiction Support** - Correct rules applied automatically  

### For Employers/Clients
✅ **Regulatory Compliance** - Meets all state/city requirements  
✅ **Automated Administration** - Reduces manual tracking  
✅ **Accurate Reporting** - Real-time balance visibility  
✅ **Cost Control** - Caps prevent unlimited accrual  
✅ **Flexible Configuration** - Customize by client or employee  

### For Administrators
✅ **Comprehensive Reporting** - Multiple report formats  
✅ **Easy Monitoring** - Track balances across all employees  
✅ **Audit Trail** - Complete history of accruals and usage  
✅ **Exception Management** - Force eligibility when needed  

---

## Configuration Flexibility

### Three Levels of Rules

#### Level 1: Jurisdiction Rules (Base)
- State or city mandated rules
- Applies to all employees in that location
- System maintains current regulations

#### Level 2: Client-Specific Rules (Override)
- Custom rules for entire client
- Can be more generous than jurisdiction
- Used for special agreements

#### Level 3: Employee-Specific Rules (Highest Priority)
- Individual employee customization
- Executive packages
- Special circumstances

**Example:**
```
Base Rule: California (1 hr per 30 hrs)
    ↓
Client Override: Client ABC (1 hr per 25 hrs) - More generous
    ↓
Employee Override: Employee #12345 (Front-loaded 80 hrs) - Negotiated package
    ↓
Applied Rule: Employee gets 80 hours up front
```

---

## Important Business Considerations

### 1. Display on Check Stubs
- Sick time balances appear automatically
- Some contracts allow suppression of display
- Typically shows: Previous, Accrued, Used, Current

### 2. Exempt vs Non-Exempt
- System handles both employee types
- Exempt employees may have daily rate conversions
- Calculations adjust automatically

### 3. Front-Loading
- Some clients provide full annual sick time up front
- Eliminates accrual calculations
- Subject to caps and regulations

### 4. Pool-Based vs Client-Based
- Some clients share sick time pools
- Others track individually
- System supports both models

### 5. Historical Data
- All balances are preserved historically
- Allows paycheck reprints with correct balances
- Maintains audit trail

---

## Glossary of Terms

| Term | Definition |
|------|------------|
| **Accrual** | The process of earning sick time based on hours worked |
| **Accrual Rate** | The ratio of sick time earned to hours worked (e.g., 1:30) |
| **Annual Cap** | Maximum sick time that can be earned in one calendar year |
| **Available Balance** | The amount of sick time currently usable by the employee |
| **Balance Carry Over** | Unused sick time that transfers to the next year |
| **Eligibility** | Meeting requirements to begin accruing sick time |
| **Force Eligibility** | Override that grants eligibility immediately |
| **Front Load** | Providing full annual sick time at start of year |
| **Jurisdiction** | Geographic location (state/city) with specific sick time laws |
| **Rehire Threshold** | Number of days that determines if returning employee starts fresh |
| **Wait Period** | Days an employee must work before becoming eligible |

---

## Support and Questions


**Document Prepared By:** CapsPay Product Team  
**Last Updated:** April 8, 2026  
**Next Review Date:** October 8, 2026  

**For Technical Documentation, See:**
- SICK_TIME_RULE_CALCULATION_TRAINING.md (Developer Guide)
- SICK_TIME_TABLES_AND_RELATIONSHIPS.md (Database Documentation)
- SICK_TIME_STORED_PROCEDURES_INVENTORY.md (System Inventory)

---

**End of Business Guide**

