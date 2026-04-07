# FUTA BCR Cost Records - Test Cases Explained for Business
## Simple English Guide - In Test Execution Order

**Project:** CPY-4767 - Supplemental BCR Tax Cost Record Generation  
**Date:** April 6, 2026  
**Purpose:** Business-friendly explanation of each automated test  
**Test File:** futa_bcr_cost_records_tests.robot

---

## 📋 Table of Contents

**Total Test Cases:** 33  
**Test Environment:** Can run on DEV or TEST  
**Estimated Execution Time:** 5-10 minutes for all tests

### Quick Navigation
- [Smoke Tests (TC001-TC003)](#smoke-tests) - Basic system checks
- [Configuration Tests (TC004-TC007)](#configuration-tests) - Tax rate validation
- [Business Scenarios (TC008-TC010)](#business-scenario-tests) - Core business logic
- [Validation Tests (TC011-TC012)](#validation-tests) - Data integrity
- [EOR Logic Tests (TC013-TC014)](#eor-employer-logic-tests) - Employer-specific rules
- [Billing Pool Tests (TC015-TC016)](#billing-pool-tests) - Multi-client scenarios
- [Example Scenarios (TC017-TC019)](#example-scenario-tests) - Real-world examples
- [Post-Cap Tests (TC020-TC021)](#post-cap-behavior-tests) - After $7,000 limit
- [Tax Rate Tests (TC022)](#tax-rate-application-tests) - Rate changes over time
- [Performance Tests (TC023-TC026)](#performance-and-execution-tests) - System speed
- [Processing Tests (TC027-TC028)](#processing-and-integrity-tests) - Correct order
- [Comparison Tests (TC029)](#comparison-tests) - Billing vs. cost
- [Error Handling (TC030)](#error-handling-tests) - Transaction safety
- [Multi-EOR Tests (TC031)](#multi-eor-tests) - Multiple employers
- [Advanced Tests (TC032-TC033)](#advanced-tests) - Preview mode and filtering

---

## 🎯 Understanding the Context

### What is FUTA BCR Tax?
- **FUTA** = Federal Unemployment Tax Act
- **BCR** = Benefit Cost Recovery (supplemental tax)
- **Purpose:** Employers pay tax on employee wages to fund unemployment benefits
- **States:** California (CA), New York (NY), Connecticut (CT)
- **Cap:** Only first $7,000 of wages per employee per year is taxable
- **Rate:** 3.7% for CA in 2025 (eliminated Dec 16, 2025), 3.8% in 2026

### Key Business Rules
1. **$7,000 Wage Cap:** No employee pays tax on more than $7,000 per year
2. **$259 Tax Cap:** Maximum tax = $7,000 × 3.7% = $259.00
3. **Annual Reset:** Cap resets every January 1st
4. **Per EOR:** Cap is per Employer of Record (payroll company)
5. **1:1 Matching:** Every billing record must have a cost record

---

# Detailed Test Case Explanations

---

## Smoke Tests
*These verify the basic system is working before running business tests*

---

### TC001: Verify Database Connection

**Test Number:** TC001  
**Priority:** 🔴 Critical  
**Category:** Smoke Test

**What This Test Does:**
Checks if the system can connect to the database.

**Why It Matters:**
Without a working database connection, nothing else can function. This is the first and most basic check.

**How It Works:**
- Connects to the database
- Asks: "What database am I connected to?"
- Verifies the answer matches what we expect

**Pass Criteria:**
✅ System successfully connects to the correct database (DEV or TEST)

**If This Fails:**
🔴 **STOP** - Database is down or unreachable. Contact IT immediately. No other tests will work.

**Business Impact:**
- System completely unavailable
- No processing can occur
- Immediate IT escalation required

**Example:**
```
Expected: "Caps_Pay_Payroll_Test"
Actual: "Caps_Pay_Payroll_Test"
Result: ✅ PASS
```

---

### TC002: Verify Required Tables Exist

**Test Number:** TC002  
**Priority:** 🔴 Critical  
**Category:** Smoke Test

**What This Test Does:**
Verifies that the two main database tables exist:
1. **Tc_Timecard_Billing_Tax** - Where billing records are stored
2. **Ps_Eor_Tax** - Where cost records are stored

**Why It Matters:**
These tables hold all the billing and cost data. If they don't exist, the system cannot store or retrieve any information.

**How It Works:**
- Queries the database schema
- Checks if both tables are present
- Counts how many tables were found

**Pass Criteria:**
✅ Both tables exist and are accessible

**If This Fails:**
🔴 **CRITICAL** - Database structure is corrupted or tables were accidentally deleted. Requires immediate database administrator intervention.

**Business Impact:**
- Cannot process any billing or costs
- Historical data may be lost
- System rebuild may be required

**Example:**
```
Checking for tables:
1. Tc_Timecard_Billing_Tax ✓
2. Ps_Eor_Tax ✓
Result: ✅ PASS - Both tables found
```

---

### TC003: Verify Cost Generation Stored Procedure Exists

**Test Number:** TC003  
**Priority:** 🔴 Critical  
**Category:** Smoke Test

**What This Test Does:**
Confirms that the automated cost generation process exists in the database.

**Technical Name:** `usp_insert_cost_records_based_on_billing`

**Why It Matters:**
This stored procedure is the "brain" of the system - it's the automation that creates cost records from billing records. Without it, everything would need to be done manually.

**How It Works:**
- Searches database for the stored procedure
- Verifies it exists and is executable
- Checks the name matches exactly

**Pass Criteria:**
✅ Stored procedure exists with correct name

**If This Fails:**
🔴 **CRITICAL** - The automation is missing. Cost records cannot be generated automatically. May need to restore from backup.

**Business Impact:**
- Manual processing required (time-consuming, error-prone)
- Major delays in cost record generation
- Cannot process batches

**Example:**
```
Looking for: usp_insert_cost_records_based_on_billing
Found: Yes ✓
Result: ✅ PASS
```

---

## Configuration Tests
*These verify tax rates are configured correctly*

---

### TC004: Verify Tax Rates 2025 CA

**Test Number:** TC004  
**Priority:** 🟢 Medium  
**Category:** Configuration

**What This Test Does:**
Documents the California tax rates for 2025.

**Tax Rates:**
- **May 28 - Dec 15, 2025:** 3.7%
- **Dec 16 - Dec 31, 2025:** 0% (tax was eliminated)

**Why It Matters:**
Tax rates change based on legislation. We need to ensure the system knows when to apply which rate.

**How It Works:**
This is a documentation test - it logs the rates but actual validation happens when the stored procedure runs.

**Pass Criteria:**
✅ Rates are documented in specification

**If This Fails:**
🟢 This is informational - actual rate validation happens in TC022

**Business Impact:**
- Informational only
- Actual rates validated during processing

**Example:**
```
California 2025:
- May 28 to Dec 15: 3.7% ✓
- Dec 16 to Dec 31: 0% (eliminated) ✓
```

---

### TC005: Verify Tax Rates 2025 NY

**Test Number:** TC005  
**Priority:** 🟢 Medium  
**Category:** Configuration

**What This Test Does:**
Documents the New York tax rates for 2025.

**Tax Rates:**
- **May 28 - Dec 15, 2025:** 1.1%
- **Dec 16 - Dec 31, 2025:** 0% (tax was eliminated)

**Why It Matters:**
New York has different rates than California. System must apply correct rate based on state.

**Pass Criteria:**
✅ Rates are documented

**If This Fails:**
🟢 Informational - actual validation in TC022

**Example:**
```
New York 2025:
- May 28 to Dec 15: 1.1% ✓
- Dec 16 to Dec 31: 0% (eliminated) ✓
```

---

### TC006: Verify Tax Rates 2025 CT

**Test Number:** TC006  
**Priority:** 🟢 Medium  
**Category:** Configuration

**What This Test Does:**
Documents the Connecticut tax rates for 2025.

**Tax Rates:**
- **May 28 - Dec 15, 2025:** 0.8%
- **Dec 16 - Dec 31, 2025:** 0% (tax was eliminated)

**Why It Matters:**
Connecticut has the lowest rate of the three states.

**Pass Criteria:**
✅ Rates are documented

**Example:**
```
Connecticut 2025:
- May 28 to Dec 15: 0.8% ✓
- Dec 16 to Dec 31: 0% (eliminated) ✓
```

---

### TC007: Verify Tax Rates 2026 CA

**Test Number:** TC007  
**Priority:** 🟢 Medium  
**Category:** Configuration

**What This Test Does:**
Documents the California tax rate for 2026.

**Tax Rate:**
- **January 1, 2026 onward:** 3.8%

**Why It Matters:**
Rate increased from 3.7% to 3.8% in 2026. System must use correct rate for 2026 records.

**Pass Criteria:**
✅ Rate is documented

**Example:**
```
California 2026:
- January 1 onward: 3.8% ✓
```

---

## Business Scenario Tests
*These test the three main business scenarios*

---

### TC008: Scenario 1 - YTD Less Than Cap (Cost Record Creation)

**Test Number:** TC008  
**Priority:** 🔴 Critical  
**Category:** Core Business Logic

**What This Test Does:**
Tests the most common scenario: when an employee's year-to-date (YTD) wages are still below the $7,000 cap.

**Business Scenario:**
- Employee Jane has earned $4,000 so far this year
- She gets a new paycheck for $1,500
- Since $4,000 + $1,500 = $5,500 (still under $7,000)
- She should be charged tax on the full $1,500

**What We Check:**
1. Employee's current YTD is less than $7,000
2. Cost record is created
3. Cost amount equals billing amount (full charge)
4. Subject wages on cost match subject wages on billing

**Pass Criteria:**
✅ YTD wages < $7,000  
✅ Cost matches billing (no reduction)  
✅ Full tax amount applied

**If This Fails:**
🔴 Most employees are in this scenario for most of the year. If this fails, the basic charging logic is broken.

**Business Impact:**
- Employees undercharged or overcharged
- Revenue impact on every paycheck
- High volume of affected records

**Example:**
```
Employee: Jane Doe (#10001)
YTD Before: $4,000
New Wages: $1,500
Total YTD: $5,500 (under $7,000 cap)

Billing Amount: $1,500 × 3.7% = $55.50
Cost Amount:    $1,500 × 3.7% = $55.50
Match: ✅ YES

Result: ✅ PASS - Full amount charged correctly
```

---

### TC009: Scenario 2 - YTD Equals Cap (Cost Record Zero Values)

**Test Number:** TC009  
**Priority:** 🔴 Critical  
**Category:** Core Business Logic

**What This Test Does:**
Tests what happens when an employee has already reached the $7,000 cap - they should pay $0 in additional tax.

**Business Scenario:**
- Employee John has already been charged on $7,000 in wages this year
- He gets a new paycheck for $2,000
- Since he's already capped, the cost should be $0
- But billing still happens (for audit purposes)

**What We Check:**
1. Find employees who have reached exactly $7,000
2. Verify their subsequent cost records show $0
3. Confirm they're not being overcharged

**Pass Criteria:**
✅ Employees at $7,000 cap identified  
✅ Subsequent cost records = $0  
✅ No tax charged after cap reached

**If This Fails:**
🔴 Employees are being overcharged beyond the legal limit. Could result in:
- Compliance violations
- Required refunds to clients
- Legal penalties

**Business Impact:**
- Overcharging clients
- Compliance violations
- Refund requirements
- Legal exposure

**Example:**
```
Employee: John Smith (#20001)
YTD Before New Paycheck: $7,000 (CAPPED)
New Wages: $2,000

Billing Amount: $2,000 × 3.7% = $74.00 (for audit)
Cost Amount:    $0 (already capped)

Result: ✅ PASS - No additional tax charged
```

---

### TC010: Scenario 3 - YTD Caps On Current Timecard

**Test Number:** TC010  
**Priority:** 🔴 Critical  
**Category:** Core Business Logic - Complex

**What This Test Does:**
Tests the "partial capping" scenario - when an employee reaches exactly $7,000 on a specific paycheck.

**Business Scenario:**
- Employee Sarah has $6,200 in wages so far this year
- She gets a paycheck for $1,500
- Only $800 can be taxed (to reach the $7,000 cap exactly)
- Remaining $700 is not taxed

**The Math:**
- Current YTD: $6,200
- Remaining room in cap: $7,000 - $6,200 = $800
- New paycheck: $1,500
- **Only charge on $800** (not the full $1,500)

**What We Check:**
1. Find cases where employee caps on a specific timecard
2. Calculate YTD before the timecard
3. Verify subject wages are adjusted to cap at exactly $7,000
4. Confirm tax is calculated on partial amount only

**Pass Criteria:**
✅ YTD before current timecard < $7,000  
✅ YTD after current timecard = exactly $7,000  
✅ Subject wages adjusted correctly  
✅ Tax calculated on partial amount

**If This Fails:**
🔴 Complex calculation error. Could result in:
- Overcharging (if full amount is used)
- Undercharging (if calculation is wrong)
- Incorrect cap enforcement

**Business Impact:**
- Financial accuracy issues
- Cap enforcement failures
- Client billing errors

**Example:**
```
Employee: Sarah Johnson (#30001)
YTD Before: $6,200
New Wages: $1,500
Cap Remaining: $7,000 - $6,200 = $800

Billing Amount: $1,500 (full amount billed)
Subject Wages for Cost: $800 (adjusted to cap)
Cost Amount: $800 × 3.7% = $29.60

YTD After: $6,200 + $800 = $7,000 ✓ (exactly at cap)

Result: ✅ PASS - Partial capping applied correctly
```

---

## Validation Tests
*These ensure data integrity and business rule compliance*

---

### TC011: Validate No Employee Exceeds Cap

**Test Number:** TC011  
**Priority:** 🔴 Critical  
**Category:** Validation - Legal Compliance

**What This Test Does:**
Comprehensive check across ALL employees in ALL states to ensure nobody has been charged on more than $7,000 in wages.

**Why It Matters:**
The $7,000 cap is a **legal requirement**. Exceeding it is a compliance violation that could result in:
- Legal penalties
- Required refunds
- Regulatory action

**What We Check:**
- Query ALL employees for years 2025 and 2026
- Sum up their total subject wages per state
- Verify no employee exceeds $7,000
- Check separately for each state (CA, NY, CT)

**Pass Criteria:**
✅ ZERO employees exceed $7,000 cap  
✅ Checked for all states  
✅ Checked for all years  
✅ 100% compliance

**If This Fails:**
🔴 **CRITICAL COMPLIANCE VIOLATION**
- Legal requirement breached
- Mandatory client refunds
- Potential penalties
- Regulatory reporting required

**Business Impact:**
- Legal liability
- Financial refunds required
- Regulatory penalties
- Loss of client trust
- Audit findings

**Example:**
```
Checking all employees across CA, NY, CT for 2025 and 2026:

Employee #10001: $7,000.00 ✓
Employee #10002: $6,543.21 ✓
Employee #10003: $7,000.00 ✓
Employee #10004: $5,234.67 ✓
...
[Checked 5,000 employees]

Violations Found: 0
Result: ✅ PASS - No employees exceed cap
```

---

### TC012: Validate Cost-Billing Alignment

**Test Number:** TC012  
**Priority:** 🔴 Critical  
**Category:** Validation - Data Integrity

**What This Test Does:**
Verifies that every billing record has a corresponding cost record. No billing should exist without a matching cost.

**Why It Matters:**
- **Billing without cost = Revenue leakage**
- We're charging clients but not recording the expense
- Creates financial statement errors
- Audit trail incomplete

**How It Works:**
1. Find all billing records for FUTA BCR tax (CA, NY, CT) for 2025-2026
2. Check if each billing record has a matching cost record
3. Count any "orphaned" billing records (billing but no cost)

**Pass Criteria:**
✅ ZERO billing records without cost records  
✅ 100% alignment  
✅ Complete cost generation

**If This Fails:**
🔴 **Revenue and cost mismatch**
- Financial statements incorrect
- Revenue recognition issues
- Cost tracking incomplete
- Audit findings

**Business Impact:**
- Revenue reporting errors
- Cost tracking gaps
- Financial statement corrections needed
- Potential audit issues

**Example:**
```
Checking billing records:
Total Billing Records: 10,000
Cost Records Found: 10,000
Missing Cost Records: 0

Result: ✅ PASS - All billing records have costs
```

---

## EOR (Employer) Logic Tests
*These test employer-specific business rules*

---

### TC013: EOR CAPS - Work State Calculation

**Test Number:** TC013  
**Priority:** 🟡 High  
**Category:** EOR Logic

**What This Test Does:**
Verifies the tax calculation logic for **CAPS** employer (EOR ID = 1).

**CAPS Business Rules:**
1. **CA Residents:** Taxed on ALL wages regardless of work state
   - Jane lives in CA, works in NY → Taxed in CA on NY wages
2. **Non-CA Residents:** Taxed on work state only
   - John lives in NY, works in NY → Taxed in NY

**Why It Matters:**
Different employers have different tax rules based on their legal structure. CAPS has special residency rules.

**How It Works:**
- Identifies records for CAPS employer (ID = 1)
- Reviews cost records
- Validates correct state assignment

**Pass Criteria:**
✅ CA residents: All wages taxed regardless of work state  
✅ Non-CA residents: Work state tax only

**If This Fails:**
🟡 State tax assignment incorrect for CAPS employees

**Business Impact:**
- Wrong state gets the tax
- Compliance issues per state
- Client billing errors

**Example:**
```
CAPS EOR Rules:
- CA Resident working in NY: Tax goes to CA ✓
- NY Resident working in NY: Tax stays in NY ✓
Result: ✅ PASS
```

---

### TC014: EOR PAI - Resident State Calculation

**Test Number:** TC014  
**Priority:** 🟡 High  
**Category:** EOR Logic

**What This Test Does:**
Verifies the tax calculation logic for **PAI** employer (EOR ID = 3).

**PAI Business Rules:**
- **ALL employees:** Taxed on resident state ONLY (regardless of work state)
- Example: John lives in NY, works in CA → Tax goes to NY (resident state)

**Why It Matters:**
PAI has a simpler rule than CAPS - always use resident state for tax purposes.

**How It Works:**
- Identifies records for PAI employer (ID = 3)
- Verifies cost state matches resident state
- Ignores work state

**Pass Criteria:**
✅ All PAI employees taxed on resident state  
✅ Work state does not affect tax state

**If This Fails:**
🟡 Wrong state receiving tax for PAI employees

**Business Impact:**
- Incorrect state tax assignment
- Compliance violations
- Client corrections needed

**Example:**
```
PAI EOR Rules:
- Employee lives in NY, works in CA: Tax goes to NY ✓
- Employee lives in CT, works in NY: Tax goes to CT ✓
Result: ✅ PASS
```

---

## Billing Pool Tests
*These test multi-client billing scenarios*

---

### TC015: Billing Pool - Multi-Client Billing

**Test Number:** TC015  
**Priority:** 🟡 High  
**Category:** Billing Pool

**What This Test Does:**
Tests "billing pools" - when multiple clients share billing to reduce costs.

**Billing Pool Concept:**
- Instead of: Client A bills $100, Client B bills $100, Client C bills $100
- Pool does: One combined bill of $300 for all three clients
- Reduces administrative overhead

**Business Rule:**
Within a billing pool, each employee should be billed **only ONCE** per tax, not once per client.

**What We Check:**
1. Find clients that are in the same billing pool
2. Verify employees in the pool are billed once (not duplicated per client)
3. Confirm total billing doesn't exceed the $7,000 cap

**Pass Criteria:**
✅ Billing pools identified  
✅ Employees billed once per pool (not per client)  
✅ Cap respected at pool level

**If This Fails:**
🟡 Billing pools not working correctly - clients may be over-billed

**Business Impact:**
- Client overcharges
- Pool benefit lost
- Administrative inefficiency

**Example:**
```
Billing Pool #5 contains:
- Client A
- Client B  
- Client C

Employee John works for all 3 clients:
Billing records: 1 (not 3) ✓
Amount billed: $2,500 (under $7,000) ✓

Result: ✅ PASS - Pool billing working correctly
```

---

### TC016: Multi-Client Cost Cap Per EOR

**Test Number:** TC016  
**Priority:** 🔴 Critical  
**Category:** Multi-Client Cap Logic

**What This Test Does:**
Tests the complex scenario where one employee works for multiple clients under the same employer.

**The Complexity:**
- **BILLING cap:** $7,000 per client per employee
- **COST cap:** $7,000 per employer per employee (across ALL clients)

**Example - "Chenna Scenario":**
- Employee Chenna works for 3 clients under CAPS employer
- Each client can bill up to $7,000 (total billing = $21,000 possible)
- But COST is capped at $7,000 total (across all 3 clients)

**What We Check:**
1. Find employees working for multiple clients
2. Verify billing can exceed $7,000 (per client basis)
3. Verify cost NEVER exceeds $7,000 (per employee basis)

**Pass Criteria:**
✅ Cost per employee ≤ $7,000 (across all clients)  
✅ Billing can be higher (per client)  
✅ Multi-client logic working correctly

**If This Fails:**
🔴 Multi-client employees either:
- Under-costed (revenue leak)
- Over-costed (compliance violation)

**Business Impact:**
- Revenue accuracy
- Cost accuracy
- Multi-client scenarios broken

**Example:**
```
Employee: Chenna (#40001)
Employer: CAPS (ID = 1)

Works for:
- Client A: Billing $7,000, Cost $2,500
- Client B: Billing $7,000, Cost $2,500  
- Client C: Billing $7,000, Cost $2,000 (partial, to reach cap)

Total Billing: $21,000 ✓ (3 clients × $7,000 each)
Total Cost: $7,000 ✓ (capped at employee level)

Result: ✅ PASS - Multi-client cap working correctly
```

---

## Example Scenario Tests
*These test real-world examples from the specification*

---

### TC017: Jane Doe Example - CA Resident CAPS EOR

**Test Number:** TC017  
**Priority:** 🟢 Medium  
**Category:** Example Validation

**What This Test Does:**
Validates "Example 1" from the specification - Jane Doe, a California resident working in multiple states.

**Jane's Scenario:**
- Lives in: California
- Employer: CAPS
- Works in: New York and Colorado

**Expected Behavior:**
- **Timecard 1:** $7,000 work in NY → Cost $7,000 (reaches cap)
- **Timecard 2:** $7,000 work in NY → Cost $0 (already capped)
- **Timecard 3:** $7,000 work in CO → Cost $0 (already capped)

**Why It Matters:**
For CA residents under CAPS, ALL wages from ALL states are combined for CA tax purposes.

**Pass Criteria:**
✅ First timecard costs full $7,000  
✅ Subsequent timecards cost $0

**If This Fails:**
🟢 Example scenario doesn't match specification

**Example:**
```
Jane Doe - CA Resident, CAPS EOR:
TC1 (NY work): Cost $7,000 ✓ (caps)
TC2 (NY work): Cost $0 ✓ (capped)
TC3 (CO work): Cost $0 ✓ (capped)

Result: ✅ PASS
```

---

### TC018: Bill Bailey Example - Non-CA Resident CAPS EOR

**Test Number:** TC018  
**Priority:** 🟢 Medium  
**Category:** Example Validation

**What This Test Does:**
Validates "Example 2" - Bill Bailey, a non-California resident working in NY under CAPS.

**Bill's Scenario:**
- Lives in: New York
- Employer: CAPS
- Works in: New York

**Expected Behavior:**
For non-CA residents under CAPS, tax is calculated on the **work state** (not resident state).

**What We Check:**
- Find non-CA residents working under CAPS
- Verify cost state matches work state (not resident state)

**Pass Criteria:**
✅ Cost state = work state  
✅ Resident state does not affect tax

**Example:**
```
Bill Bailey - NY Resident, CAPS EOR:
Works in: NY
Cost State: NY ✓ (matches work state)

Result: ✅ PASS
```

---

### TC019: John Smith Example - PAI EOR Resident State

**Test Number:** TC019  
**Priority:** 🟢 Medium  
**Category:** Example Validation

**What This Test Does:**
Validates "Example 3" - John Smith, NY resident working in different states under PAI.

**John's Scenario:**
- Lives in: New York
- Employer: PAI
- Works in: Various states

**Expected Behavior:**
For PAI employer, tax ALWAYS goes to the **resident state** (regardless of work state).

**What We Check:**
- Find NY residents under PAI employer
- Verify cost state = resident state (NY)
- Verify work state is ignored

**Pass Criteria:**
✅ Cost state = resident state (NY)  
✅ Work state doesn't affect tax

**Example:**
```
John Smith - NY Resident, PAI EOR:
Works in: CA, CT, various states
Cost State: NY ✓ (always resident state)

Result: ✅ PASS
```

---

## Post-Cap Behavior Tests
*These verify behavior after the $7,000 cap is reached*

---

### TC020: Cost Record After Cap Has Zero Values

**Test Number:** TC020  
**Priority:** 🔴 Critical  
**Category:** Post-Cap Validation

**What This Test Does:**
Verifies that once an employee reaches the $7,000 cap, ALL subsequent cost records show $0 (no more tax).

**Business Rule:**
After capping:
- **Cost subject wages:** $0
- **Cost tax amount:** $0
- **Billing:** Continues (for audit trail)

**How It Works:**
1. Find the date when each employee reached the cap
2. Look at all timecards processed AFTER that date
3. Verify all subsequent cost records show $0

**Pass Criteria:**
✅ After cap: Cost calculated on = $0  
✅ After cap: Cost amount = $0  
✅ Billing continues (audit trail)

**If This Fails:**
🔴 Employees being overcharged after cap - legal violation

**Business Impact:**
- Overcharging clients
- Compliance violations
- Refunds required

**Example:**
```
Employee: Mary (#50001)
Cap reached: March 15, 2025

Timecards after March 15:
- March 22: Cost = $0 ✓
- March 29: Cost = $0 ✓
- April 5: Cost = $0 ✓

Result: ✅ PASS - No charging after cap
```

---

### TC021: Taxable Gross Continues After Cap

**Test Number:** TC021  
**Priority:** 🟡 High  
**Category:** Post-Cap Audit Trail

**What This Test Does:**
Verifies that **taxable gross wages** continue to accumulate even after the subject wages cap is reached.

**The Difference:**
- **Subject Wages:** Stop at $7,000 (used for tax calculation)
- **Taxable Gross:** Continue accumulating (audit trail only)

**Why It Matters:**
We need to track ALL wages processed, even after the cap, for:
- Audit purposes
- Potential future reinstatement of tax
- Regulatory reporting

**Pass Criteria:**
✅ Subject wages stop at $7,000  
✅ Taxable gross continues beyond $7,000  
✅ Audit trail is complete

**If This Fails:**
🟡 Audit trail incomplete - may affect future processing or audits

**Example:**
```
Employee after capping:
Subject Wages (for tax): $7,000 (stopped)
Taxable Gross (audit): $12,345 (continues)

Result: ✅ PASS - Audit trail maintained
```

---

## Tax Rate Application Tests
*These verify correct tax rates are applied based on dates*

---

### TC022: Verify Tax Rate Application By Date

**Test Number:** TC022  
**Priority:** 🔴 Critical  
**Category:** Tax Rate Validation

**What This Test Does:**
Verifies the system applies the correct tax rate based on the invoice date.

**Tax Rate Timeline:**

**2025:**
- **May 28 - Dec 15:** 
  - CA: 3.7%
  - NY: 1.1%
  - CT: 0.8%
- **Dec 16 - Dec 31:** All states: 0% (tax eliminated)

**2026:**
- **Jan 1 onward:** CA: 3.8% (rate increased)

**How It Works:**
1. Query cost records from different date ranges
2. Check what tax rate was applied
3. Verify it matches the rate that should have been used for that date

**Pass Criteria:**
✅ Before Dec 16, 2025: Correct state rates applied  
✅ After Dec 16, 2025: 0% rate applied  
✅ 2026: New 3.8% rate applied for CA

**If This Fails:**
🔴 **Wrong tax rates being charged**
- Overcharging (if using old higher rate)
- Undercharging (if using 0% when shouldn't)
- Compliance violations

**Business Impact:**
- Financial accuracy
- Client billing errors
- Regulatory compliance

**Example:**
```
Date Range: May 28 - Dec 15, 2025
Expected CA Rate: 3.7%
Actual CA Rate: 3.7% ✓

Date Range: Dec 16 - Dec 31, 2025
Expected Rate: 0%
Actual Rate: 0% ✓

Date: Jan 1, 2026
Expected CA Rate: 3.8%
Actual CA Rate: 3.8% ✓

Result: ✅ PASS - Correct rates applied
```

---

## Performance and Execution Tests
*These verify the system performs efficiently*

---

### TC023: Performance - Cost Generation Stored Procedure

**Test Number:** TC023  
**Priority:** 🟢 Medium  
**Category:** Performance

**What This Test Does:**
Measures how long the cost generation process takes to complete.

**Performance Target:** Complete within 60 seconds

**Why It Matters:**
- Slow processes frustrate users
- May timeout if too slow
- Indicates database performance issues

**How It Works:**
1. Record start time
2. Execute the stored procedure in preview mode
3. Record end time
4. Calculate duration

**Pass Criteria:**
✅ Execution time < 60 seconds

**If This Fails:**
🟢 Performance degradation - investigate database or query optimization

**Business Impact:**
- User experience
- Processing efficiency
- May need performance tuning

**Example:**
```
Start Time: 10:00:00
End Time: 10:00:15
Duration: 15 seconds

Performance Target: < 60 seconds
Result: ✅ PASS - Well within target
```

---

### TC024: Preview Mode Does Not Insert Records

**Test Number:** TC024  
**Priority:** 🔴 Critical  
**Category:** Safety / Preview Mode

**What This Test Does:**
Verifies that "Preview Mode" shows what WOULD happen without actually creating records.

**Preview Mode Purpose:**
- See results before committing
- Review for accuracy
- Safe to run multiple times

**How It Works:**
1. Count existing cost records
2. Run stored procedure in preview mode (@P_Execute_Insert = 0)
3. Count cost records again
4. Verify count is unchanged

**Pass Criteria:**
✅ Record count before = record count after  
✅ Preview mode creates NO records  
✅ Safe to run repeatedly

**If This Fails:**
🔴 Preview mode is accidentally creating real records - users will lose trust in preview

**Business Impact:**
- Users afraid to preview
- Cannot validate before committing
- Potential duplicate records

**Example:**
```
Before preview: 10,000 records
Run preview mode
After preview: 10,000 records

Change: 0 records (correct!)
Result: ✅ PASS - Preview is safe
```

---

### TC025: Execute Mode Inserts Records

**Test Number:** TC025  
**Priority:** 🔴 Critical  
**Category:** Execution Mode

**What This Test Does:**
Verifies that "Execute Mode" actually creates cost records (not just preview).

**Execute Mode Purpose:**
- Create actual cost records
- Commit changes to database
- Production processing

**How It Works:**
1. Count billing records without cost records
2. Run stored procedure in execute mode (@P_Execute_Insert = 1)
3. Count missing cost records again
4. Verify count decreased (records were created)

**Pass Criteria:**
✅ Missing cost records count decreases  
✅ New cost records are created  
✅ Execute mode works

**If This Fails:**
🔴 Execute mode not creating records - processing is broken

**Business Impact:**
- Cannot generate cost records
- Processing broken
- Manual intervention required

**Example:**
```
Before execute: 500 missing cost records
Run execute mode
After execute: 0 missing cost records

Created: 500 new cost records ✓
Result: ✅ PASS - Execute mode working
```

---

### TC026: Idempotent Execution - No Duplicates

**Test Number:** TC026  
**Priority:** 🔴 Critical  
**Category:** Idempotency / Reliability

**What This Test Does:**
Verifies that running the process TWICE doesn't create duplicate records.

**Idempotent Definition:**
Running the same process multiple times produces the same result (no duplicates).

**Why It Matters:**
In real-world scenarios:
- User clicks "Submit" twice
- Network issues cause retries
- Scheduled jobs overlap

System must handle this gracefully.

**How It Works:**
1. Run the process once → count records created
2. Run the SAME process again → count records
3. Verify count is the same (no duplicates)

**Pass Criteria:**
✅ First run: Creates X records  
✅ Second run: Still X records (no new ones)  
✅ No duplicates created

**If This Fails:**
🔴 **CRITICAL** - Double billing/double charging clients

**Business Impact:**
- Duplicate charges to clients
- Financial corrections required
- Client refunds needed
- Loss of trust

**Example:**
```
First run: 1,000 cost records created
Second run: 1,000 cost records (same ones)

Duplicates created: 0 ✓
Result: ✅ PASS - Idempotency working
```

---

## Processing and Integrity Tests
*These verify correct processing order and data integrity*

---

### TC027: Chronological Processing Verification

**Test Number:** TC027  
**Priority:** 🔴 Critical  
**Category:** Processing Order

**What This Test Does:**
Verifies that records are processed in the correct chronological order.

**Processing Order (CRITICAL):**
1. By Employer (EOR)
2. By Employee
3. By Timecard
4. By Created_On timestamp (NOT invoice date)

**Why It Matters:**
Year-to-date (YTD) calculations DEPEND on correct order. Processing out of order would apply caps to wrong records.

**How It Works:**
- Query all billing records
- Check the order they would be processed
- Verify they're sorted correctly by the specification

**Pass Criteria:**
✅ Records grouped by employer  
✅ Then by employee  
✅ Then by timecard  
✅ Then by timestamp

**If This Fails:**
🔴 YTD calculations will be incorrect - caps applied to wrong records

**Business Impact:**
- Wrong employees capped
- Wrong amounts charged
- Complete data integrity failure

**Example:**
```
Processing Order Check:
Employer 1 → Employee A → TC001 → TC002 → TC003
Employer 1 → Employee B → TC001 → TC002
Employer 2 → Employee A → TC001

Order: ✅ CORRECT (Employer → Employee → Timecard)
Result: ✅ PASS
```

---

### TC028: Data Integrity - Orphaned Cost Records

**Test Number:** TC028  
**Priority:** 🔴 Critical  
**Category:** Data Integrity

**What This Test Does:**
Ensures there are no "orphaned" cost records - costs that don't link to a valid billing source.

**Orphaned Record:**
A cost record that claims to be for Timecard #12345, but Timecard #12345 doesn't exist (or was deleted).

**Why It Matters:**
- Data corruption
- Cannot trace cost back to source
- Audit trail broken
- Financial accuracy questioned

**How It Works:**
1. Find all cost records
2. For each cost record, check if its referenced timecard exists
3. Count any orphans

**Pass Criteria:**
✅ ZERO orphaned cost records  
✅ All costs link to valid timecards  
✅ Data integrity maintained

**If This Fails:**
🔴 Data corruption - cost records exist without valid source

**Business Impact:**
- Data corruption
- Audit trail incomplete
- Financial statements questionable
- Database cleanup required

**Example:**
```
Checking 10,000 cost records:
Valid timecard links: 10,000
Orphaned records: 0

Result: ✅ PASS - No orphaned records
```

---

## Comparison Tests
*These compare billing vs. cost amounts*

---

### TC029: Billing-Cost Tax Amount Comparison

**Test Number:** TC029  
**Priority:** 🟡 High  
**Category:** Validation - Amount Comparison

**What This Test Does:**
Compares the total tax amounts between billing and cost sides.

**Key Concept:**
- **Billing:** What clients are charged
- **Cost:** What the company records as expense

For a single client with no multi-client scenarios:
- Billing should equal Cost

For multi-client scenarios:
- Billing can exceed Cost (multiple clients billed, but employee cost capped)

**What We Check:**
1. Sum up billing tax amounts per employee
2. Sum up cost tax amounts per employee
3. Compare the totals
4. Verify cost ≤ billing (cost can be less for multi-client)

**Pass Criteria:**
✅ Cost tax ≤ billing tax  
✅ For single-client: cost = billing  
✅ For multi-client: cost ≤ billing

**If This Fails:**
🟡 Billing/cost mismatch - financial reporting issues

**Business Impact:**
- Revenue/cost mismatch
- Financial statement accuracy
- Multi-client logic verification

**Example:**
```
Employee (single client):
Billing Tax: $259.00
Cost Tax: $259.00
Match: ✅ YES

Employee (3 clients):
Billing Tax: $777.00 (3 × $259)
Cost Tax: $259.00 (capped)
Cost ≤ Billing: ✅ YES

Result: ✅ PASS
```

---

## Error Handling Tests
*These verify the system handles errors gracefully*

---

### TC030: Transaction Rollback On Error

**Test Number:** TC030  
**Priority:** 🔴 Critical  
**Category:** Error Handling / Transactions

**What This Test Does:**
Verifies that if an error occurs during processing, all changes are "undone" (rolled back) - leaving the database clean.

**Transaction Rollback:**
If the process creates 100 records but fails at record #50:
- All 100 records are removed (undone)
- Database returns to original state
- No partial updates

**Why It Matters:**
Prevents "half-processed" data that would corrupt the database.

**How It Works:**
1. Count records before processing
2. Run process with invalid parameters (will cause error)
3. Count records after error
4. Verify count is unchanged (rollback worked)

**Pass Criteria:**
✅ Error causes rollback  
✅ Database returns to pre-processing state  
✅ No partial records remain

**If This Fails:**
🔴 Database can become corrupted with partial data

**Business Impact:**
- Database corruption
- Partial records
- Data integrity issues
- Manual cleanup required

**Example:**
```
Before: 10,000 cost records
Process with bad data (causes error)
After: 10,000 cost records (unchanged)

Rollback: ✅ SUCCESSFUL
Result: ✅ PASS - Clean error handling
```

---

## Multi-EOR Tests
*These test employees working for multiple employers*

---

### TC031: Multi-EOR Employee Separate Caps

**Test Number:** TC031  
**Priority:** 🔴 Critical  
**Category:** Multi-EOR Logic

**What This Test Does:**
Verifies that an employee working for multiple employers (EORs) has SEPARATE $7,000 caps for each employer.

**Business Rule:**
- Employee works for Employer A and Employer B
- Employer A: Employee can be charged up to $7,000
- Employer B: Employee can be charged up to $7,000
- **Total possible: $14,000** (separate caps)

**Why It Matters:**
Each employer is independent. Employee's cap with Employer A doesn't affect cap with Employer B.

**How It Works:**
1. Find employees who work for multiple employers
2. Check cap enforcement per employer
3. Verify caps are separate (not shared)

**Pass Criteria:**
✅ Separate $7,000 cap per employer  
✅ Employee can reach $7,000 with each employer  
✅ Caps don't interfere with each other

**If This Fails:**
🔴 Multi-employer employees either:
- Under-charged (caps shared incorrectly)
- Over-charged (caps not enforced)

**Business Impact:**
- Revenue accuracy for multi-EOR
- Cap enforcement failures
- Client billing errors

**Example:**
```
Employee: Alice (#60001)

Works for:
Employer CAPS (ID=1): $7,000 charged ✓
Employer PAI (ID=3): $7,000 charged ✓

Total: $14,000 (separate caps)
Result: ✅ PASS - Separate caps working
```

---

## Advanced Tests
*These test advanced features and filtering*

---

### TC032: Preview Returns Debug Columns

**Test Number:** TC032  
**Priority:** 🟢 Medium  
**Category:** Preview Mode / Debugging

**What This Test Does:**
Verifies that preview mode returns extra "debug" columns to help users understand the results.

**Debug Columns Include:**
- Employer ID
- Employee ID
- Client ID
- Row sequence number
- Running total of capped wages

**Why It Matters:**
These extra columns help users:
- Understand what the system is doing
- Verify results before committing
- Debug issues
- Review calculations

**Pass Criteria:**
✅ Preview mode returns debug columns  
✅ Columns help explain the calculations

**If This Fails:**
🟢 Preview less useful - harder to verify results

**Example:**
```
Preview Mode Output:
✓ Employer ID
✓ Employee ID
✓ Client ID
✓ Running Total
✓ Row Sequence

Result: ✅ PASS - Debug info available
```

---

### TC033: EOR Parameter Filtering

**Test Number:** TC033  
**Priority:** 🟡 High  
**Category:** Parameter Validation

**What This Test Does:**
Verifies that the @P_Eor_Id parameter correctly filters results to only the specified employer.

**Parameter Purpose:**
When you specify Employer ID = 1 (CAPS):
- Should ONLY get CAPS records
- Should NOT get PAI or other employer records

**How It Works:**
1. Run process for Employer 1 (CAPS)
2. Count records returned
3. Run process for Employer 2 (PAI)
4. Count records returned
5. Verify counts are different (filtered correctly)

**Pass Criteria:**
✅ Employer 1 returns only Employer 1 records  
✅ Employer 2 returns only Employer 2 records  
✅ Filtering is accurate

**If This Fails:**
🟡 Parameter filtering broken - getting wrong employer records

**Business Impact:**
- Processing wrong employer data
- Cannot isolate employers
- Batch processing issues

**Example:**
```
Run for Employer CAPS (ID=1): 5,000 records
Run for Employer PAI (ID=3): 3,200 records

Different counts: ✅ YES (filtering working)
Result: ✅ PASS - EOR filtering accurate
```

---

## Summary Statistics

### Test Breakdown by Priority

**🔴 Critical (Must Pass):** 17 tests
- TC001, TC002, TC003 (Smoke tests)
- TC008, TC009, TC010 (Business scenarios)
- TC011, TC012 (Validations)
- TC016 (Multi-client)
- TC020, TC022 (Post-cap, rates)
- TC024, TC025, TC026 (Execution modes)
- TC027, TC028 (Processing)
- TC030, TC031 (Error handling, multi-EOR)

**🟡 High Priority:** 10 tests
- TC013, TC014 (EOR logic)
- TC015 (Billing pools)
- TC021 (Taxable gross)
- TC029 (Comparisons)
- TC033 (Filtering)

**🟢 Medium Priority:** 6 tests
- TC004-TC007 (Configuration)
- TC017-TC019 (Examples)
- TC023 (Performance)
- TC032 (Debug columns)

---

## Glossary of Business Terms

| Term | Simple Explanation |
|------|-------------------|
| **YTD (Year-to-Date)** | Total from January 1 to today |
| **Cap/Capped** | Hit the maximum limit ($7,000) |
| **Subject Wages** | The portion of wages that can be taxed |
| **Taxable Gross** | All wages (for audit, continues after cap) |
| **Billing Record** | What we charge the client |
| **Cost Record** | What we record as our expense |
| **EOR** | Employer of Record (the payroll company) |
| **Billing Pool** | Multiple clients sharing one bill |
| **Idempotent** | Running twice gives same result (no duplicates) |
| **Orphaned Record** | Record with no valid source/link |
| **Transaction Rollback** | Undo all changes if error occurs |

---

## How to Read Test Results

### Status Symbols
- ✅ **PASS** - Test succeeded, everything working correctly
- 🔴 **FAIL** - Test failed, issue needs immediate attention
- 🟡 **WARNING** - Test passed but with concerns
- ⏭️ **SKIPPED** - Test was not run (may not apply)

### Priority Levels
- 🔴 **Critical** - MUST pass before going to production
- 🟡 **High** - Should pass before release
- 🟢 **Medium** - Nice to have, can be addressed later

---

## Questions to Ask After Running Tests

1. **Did all 17 critical tests pass?**
   - If NO → Do NOT deploy to production

2. **Are there any 🔴 FAIL results?**
   - If YES → Review failures and fix before deploying

3. **Did the performance test (TC023) complete under 60 seconds?**
   - If NO → May need database optimization

4. **Did any multi-client tests fail (TC015, TC016)?**
   - If YES → Multi-client billing may be broken

5. **Did year-end transition logic pass?**
   - Check tests TC008-TC010, TC020-TC021

---

**Document End**

*For detailed test results, see the Test Results Template.*  
*For technical implementation, see the .robot test file.*  
*For executive summary, see the Executive Summary document.*

---

**Last Updated:** April 6, 2026  
**Version:** 1.0  
**Status:** Ready for Business Review


