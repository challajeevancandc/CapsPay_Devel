# FUTA BCR Cost Records Test Suite Documentation

## Overview

**JIRA Ticket:** CPY-4767  
**Test Suite:** `futa_bcr_cost_records_tests.robot`  
**Purpose:** Comprehensive testing of FUTA BCR (Supplemental BCR Tax) cost record generation and validation  
**Date Created:** April 6, 2026  
**Version:** 1.0

---

## Table of Contents

1. [Test Suite Overview](#test-suite-overview)
2. [Test Environment Configuration](#test-environment-configuration)
3. [Key Concepts](#key-concepts)
4. [Test Case Categories](#test-case-categories)
5. [Test Cases (20 Total)](#test-cases)
6. [How to Run Tests](#how-to-run-tests)
7. [Understanding Test Results](#understanding-test-results)
8. [Troubleshooting](#troubleshooting)

---

## Test Suite Overview

### Purpose
This test suite validates the FUTA BCR (Federal Unemployment Tax Act - Base Coverage Rate) cost record generation process for supplemental billing taxes.

### Scope
- **States Covered:** California (CA), Connecticut (CT), New York (NY)
- **Years Covered:** 2025, 2026
- **EOR Systems:** CAPS (EOR ID: 1), PAI (EOR ID: 3)

### Key Business Rules Tested
1. **$7,000 Annual Wage Cap** - FUTA taxes only on first $7,000 per employee per EOR per state per year
2. **YTD Wage Tracking** - Year-to-date subject wages calculated correctly
3. **Cost vs Billing Alignment** - Every billing record has matching cost record
4. **EOR-Specific Rules:**
   - CAPS: CA residents taxed on all states, non-CA residents taxed on work state
   - PAI: All employees taxed on resident state
5. **Billing Pool Support** - Clients in same pool share billing cap
6. **Tax Rate Changes** - 2025 rates change on Dec 16, 2025; 2026 has new rates

---

## Test Environment Configuration

### Environments Supported

| Environment | Database Name | Database Host |
|-------------|---------------|---------------|
| **DEV** | Caps_Pay_Payroll_Dev_Redesign | cpas-db-dev1.dev.aws.castandcrew.com |
| **TEST** | Caps_Pay_Payroll_Test | cpas-db-qa1.dev.aws.castandcrew.com |

**Current Active Environment:** TEST (configured via `${ENVIRONMENT}` variable)

### Key Configuration Variables

| Variable | Value | Purpose |
|----------|-------|---------|
| `${FUTA_BCR_TAX_TYPE_ID}` | 13341 | Tax type ID for FUTA BCR supplemental |
| `${WAGE_CAP}` | 7000.00 | Annual wage cap per employee/EOR/state |
| `${EOR_CAPS}` | 1 | CAPS EOR ID |
| `${EOR_PAI}` | 3 | PAI EOR ID |
| `${PERFORMANCE_THRESHOLD_SECONDS}` | 60 | Max acceptable query time |

### Tax Rates

**2025 Rates (Before Dec 16, 2025):**
- CA: 3.7% (`${CA_2025_RATE_INITIAL}` = 0.037000)
- NY: 1.1% (`${NY_2025_RATE_INITIAL}` = 0.011000)
- CT: 0.8% (`${CT_2025_RATE_INITIAL}` = 0.008000)

**2025 Rates (After Dec 16, 2025):**
- All states: 0% (`${RATE_2025_ELIMINATED}` = 0.000000)

**2026 Rates:**
- CA: 3.8% (`${CA_2026_RATE}` = 0.038000)
- NY: TBD (not yet defined)
- CT: TBD (not yet defined)

---

## Key Concepts

### 1. FUTA BCR Supplemental Tax

**What is it?**
- Supplemental Federal Unemployment Tax (FUTA) based on Base Coverage Rate (BCR)
- Applied to certain states (CA, CT, NY)
- Subject to $7,000 annual wage cap per employee per EOR per state

**Database Tables:**
- **Billing:** `Tc_Timecard_Billing_Tax` - Employer billing records
- **Cost:** `Ps_Eor_Tax` - Employee cost records (generated from billing)
- **Tax Types:** `Pr_Tax_Type` - Tax type definitions

### 2. Cost Record Generation

**Process Flow:**
```
1. Billing record created in Tc_Timecard_Billing_Tax
2. Stored procedure processes billing records
3. Cost record generated in Ps_Eor_Tax
4. YTD wages calculated to enforce $7,000 cap
5. Cost record values:
   - Amount_Calculated_On: Subject wages (capped at $7,000 YTD)
   - Amount: Tax amount (Amount_Calculated_On × Tax_Rate)
   - Taxable_Amount: Gross wages (continues after cap)
```

### 3. Processing Order

**Critical:** Records processed in chronological order based on `Tc_Timecard_Billing_Tax.Created_On` field (NOT invoice date).

**Order:** EOR ID → Employee ID → Timecard Header ID → Bill Record Created_On

**Why?** Ensures proper YTD calculations and cap enforcement.

### 4. YTD (Year-to-Date) Calculation

**Formula:**
```sql
YTD Subject Wages = SUM(Amount_Calculated_On) 
                    PARTITION BY (Employee, EOR, State, Year)
                    ORDER BY Created_On
```

**Capping Logic:**
- If YTD < $7,000: Calculate on full wages (or remaining to cap)
- If YTD = $7,000: Amount_Calculated_On = $0
- If YTD > $7,000: Should never happen (validation test)

### 5. EOR-Specific Rules

**CAPS (EOR ID = 1):**
- CA residents: Cost calculated on ALL work states (multi-state tracking)
- Non-CA residents: Cost calculated on work state only

**PAI (EOR ID = 3):**
- ALL employees: Cost calculated on resident state (regardless of work state)

### 6. Billing Pool

**Concept:** Multiple clients can share a billing pool. Employees working for clients in the same pool:
- Billed only once across all pool clients
- Cost calculated per employee per EOR (not affected by billing pool)

---

## Test Case Categories

### Setup & Configuration Tests (TC001-TC007)
Verify database connectivity, required tables, stored procedures, and tax rate configurations.

### Core Functionality Tests (TC008-TC010)
Test three main scenarios for YTD wage cap enforcement.

### Validation Tests (TC011-TC012)
Validate data integrity and cost/billing alignment.

### EOR Rule Tests (TC013-TC014)
Verify EOR-specific calculation rules (CAPS vs PAI).

### Billing Pool Tests (TC015-TC016)
Test multi-client billing pool behavior.

### Example Scenario Tests (TC017-TC019)
Real-world examples from specification document.

### Edge Case Tests (TC020-TC022)
Test post-cap behavior, taxable gross continuation, and rate application.

---

## Test Cases

### Setup & Configuration Tests

---

#### TC001: Verify Database Connection
**Category:** Setup  
**Priority:** Critical  
**Tags:** `setup`, `critical`

**Purpose:**
Verifies successful database connection to configured environment.

**How It Works:**
1. Attempts simple query: `SELECT 1 AS ConnectionTest`
2. Validates result equals 1
3. Logs connection success

**Pass Criteria:**
- ✅ Query executes without error
- ✅ Returns value of 1

**Fail Scenarios:**
- ❌ Database unreachable
- ❌ Authentication failure
- ❌ Connection timeout

---

#### TC002: Verify Required Tables Exist
**Category:** Setup  
**Priority:** Critical  
**Tags:** `setup`, `critical`

**Purpose:**
Ensures all required database tables exist before running tests.

**Tables Validated:**
- `Ps_Eor_Tax` - Cost records table
- `Tc_Timecard_Billing_Tax` - Billing records table
- `Pr_Tax_Type` - Tax type definitions
- `Tc_Timecard_Header` - Timecard headers
- `Ps_Pay_Sheet` - Pay sheets
- `Pr_Invoice_Group` - Invoice groups

**How It Works:**
```sql
SELECT COUNT(*) 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_NAME IN (...)
```

**Pass Criteria:**
- ✅ All 6 tables exist
- ✅ COUNT(*) = 6

**Fail Scenarios:**
- ❌ Missing table(s)
- ❌ Table count < 6

---

#### TC003: Verify Cost Generation Stored Procedure Exists
**Category:** Setup  
**Priority:** Critical  
**Tags:** `setup`, `stored_procedure`, `critical`

**Purpose:**
Confirms the FUTA BCR cost generation stored procedure exists.

**Stored Procedure:** `CapsPay.usp_futa_bcr_cost_generate` (or similar)

**How It Works:**
```sql
SELECT COUNT(*) 
FROM INFORMATION_SCHEMA.ROUTINES 
WHERE ROUTINE_NAME = 'usp_futa_bcr_cost_generate'
```

**Pass Criteria:**
- ✅ Stored procedure exists
- ✅ COUNT(*) > 0

**Fail Scenarios:**
- ❌ Stored procedure not found
- ❌ Incorrect procedure name

---

#### TC004: Verify Tax Rates 2025 CA
**Category:** Setup  
**Priority:** High  
**Tags:** `setup`, `tax_rates`, `CA`, `2025`

**Purpose:**
Validates California tax rate configuration for 2025.

**Expected Rate:** 3.7% (0.037000)

**How It Works:**
```sql
SELECT Tax_Rate 
FROM Pr_Tax_Type 
WHERE Tax_Type_Id = 13341 
  AND State = 'CA' 
  AND Year = 2025
```

**Pass Criteria:**
- ✅ Tax_Rate = 0.037000 (before Dec 16, 2025)
- ✅ Tax_Rate = 0.000000 (after Dec 16, 2025)

**Validation:**
Checks rate matches expected constant `${CA_2025_RATE_INITIAL}`

---

#### TC005: Verify Tax Rates 2025 NY
**Category:** Setup  
**Priority:** High  
**Tags:** `setup`, `tax_rates`, `NY`, `2025`

**Purpose:**
Validates New York tax rate configuration for 2025.

**Expected Rate:** 1.1% (0.011000)

**Pass Criteria:**
- ✅ Tax_Rate = 0.011000 (before Dec 16, 2025)
- ✅ Tax_Rate = 0.000000 (after Dec 16, 2025)

---

#### TC006: Verify Tax Rates 2025 CT
**Category:** Setup  
**Priority:** High  
**Tags:** `setup`, `tax_rates`, `CT`, `2025`

**Purpose:**
Validates Connecticut tax rate configuration for 2025.

**Expected Rate:** 0.8% (0.008000)

**Pass Criteria:**
- ✅ Tax_Rate = 0.008000 (before Dec 16, 2025)
- ✅ Tax_Rate = 0.000000 (after Dec 16, 2025)

---

#### TC007: Verify Tax Rates 2026 CA
**Category:** Setup  
**Priority:** High  
**Tags:** `setup`, `tax_rates`, `CA`, `2026`

**Purpose:**
Validates California tax rate configuration for 2026.

**Expected Rate:** 3.8% (0.038000)

**Pass Criteria:**
- ✅ Tax_Rate = 0.038000 for all 2026 dates

---

### Core Functionality Tests (Scenarios 1-3)

---

#### TC008: Scenario 1 - YTD Less Than Cap, Cost Record Creation
**Category:** Core Functionality  
**Priority:** Critical  
**Tags:** `scenario1`, `cost_creation`, `functional`, `critical`

**Purpose:**
Tests normal cost record creation when employee has NOT reached the $7,000 cap.

**Scenario:**
```
Employee YTD wages: < $7,000
Current timecard wages: $X
Result: Cost record created with full wages
```

**Example:**
```
YTD: $5,000
Current timecard: $1,500
Expected Cost Amount_Calculated_On: $1,500 (full amount)
```

**How It Works:**

**Step 1:** Find employees with YTD < $7,000
```sql
WITH EmployeeYTD AS (
    SELECT employee_id, eor_id, state,
           SUM(amount_calculated_on) as YTD
    WHERE ytd < 7000
)
```

**Step 2:** Get their billing and cost records
```sql
SELECT billing.amount_billed_on, cost.amount_calculated_on
FROM billing JOIN cost
```

**Step 3:** Validate cost matches billing (Scenario 1)
```
Cost.Amount_Calculated_On = Billing.Amount_Billed_On
Cost.Amount = Cost.Amount_Calculated_On × Tax_Rate
```

**Pass Criteria:**
- ✅ Cost record exists for each billing record
- ✅ Cost Amount_Calculated_On = Billing Amount_Billed_On
- ✅ Tax amount calculated correctly
- ✅ Taxable_Amount = gross wages

**Validation Query Logic:**
1. Find active billing records for FUTA BCR
2. Join with cost records
3. Calculate YTD wages per employee/EOR/state
4. Filter to Scenario 1: YTD + Current < $7,000
5. Verify cost values match billing values

---

#### TC009: Scenario 2 - YTD Equals Cap, Cost Record Has Zero Values
**Category:** Core Functionality  
**Priority:** Critical  
**Tags:** `scenario2`, `cost_creation`, `capping`, `critical`

**Purpose:**
Tests that when employee has ALREADY reached the $7,000 cap, subsequent cost records have $0 for Amount_Calculated_On and Amount.

**Scenario:**
```
Employee YTD wages: = $7,000 (cap reached)
Current timecard wages: $X
Result: Cost record created with $0 calculated on, $0 tax
```

**Example:**
```
YTD: $7,000 (capped)
Current timecard billing: $1,500
Expected Cost Amount_Calculated_On: $0 (already at cap)
Expected Cost Amount (tax): $0
Expected Cost Taxable_Amount: $1,500 (gross continues)
```

**How It Works:**

**Step 1:** Find employees who have reached cap
```sql
WITH EmployeeYTD AS (
    SELECT employee_id, eor_id, state,
           SUM(amount_calculated_on) as YTD
    WHERE ytd = 7000  -- Exactly at cap
)
```

**Step 2:** Find their subsequent billing records
```sql
SELECT billing records created AFTER cap was reached
```

**Step 3:** Verify cost record has zero values
```
Cost.Amount_Calculated_On = $0
Cost.Amount = $0
Cost.Taxable_Amount > $0 (gross wages continue)
```

**Pass Criteria:**
- ✅ Cost record exists for billing record
- ✅ Cost Amount_Calculated_On = 0.00
- ✅ Cost Amount (tax) = 0.00
- ✅ Taxable_Amount = billing gross (continues to track)

**Key Validation:**
Ensures employees already at cap don't pay additional FUTA tax, but taxable gross wages continue to be tracked for reporting.

---

#### TC010: Scenario 3 - YTD Caps On Current Timecard
**Category:** Core Functionality  
**Priority:** Critical  
**Tags:** `scenario3`, `cost_creation`, `capping`, `functional`

**Purpose:**
Tests partial wage calculation when employee reaches cap on the CURRENT timecard.

**Scenario:**
```
Employee YTD wages: < $7,000 (before current timecard)
YTD + Current wages: >= $7,000 (caps on this timecard)
Result: Cost calculated on ONLY the remaining amount to reach $7,000
```

**Example:**
```
YTD before: $6,200
Current timecard billing: $1,500
Cap: $7,000
Expected Cost Amount_Calculated_On: $800 ($7,000 - $6,200)
Expected Cost Amount: $800 × Tax_Rate
Expected Cost Taxable_Amount: $1,500 (full gross)
```

**How It Works (Single CTE Query):**

**CTE 1: BaseTaxRecords**
```sql
SELECT all FUTA BCR cost records
WHERE tax_type_id = 13341
  AND state IN ('CA', 'CT', 'NY')
  AND year IN (2025, 2026)
  AND amount_calculated_on > 0
```

**CTE 2: EmployeeMapping**
```sql
SELECT employee_id, eor_id for each timecard
JOIN with timecard_header, pay_sheet, invoice_group
```

**CTE 3: CombinedData**
```sql
COMBINE tax records with employee mapping
```

**CTE 4: YTDCalculations**
```sql
CALCULATE YTD before current record using window function:
SUM(amount_calculated_on) OVER (
    PARTITION BY employee_id, eor_id, state, year
    ORDER BY created_on
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
) AS YTD_Before_Current
```

**Final SELECT:**
```sql
SELECT records WHERE:
    YTD_Before_Current < $7,000  (not at cap yet)
    AND (YTD_Before_Current + Amount_Calculated_On) >= $7,000  (caps on this record)
```

**Pass Criteria:**
- ✅ Cost record Amount_Calculated_On = ($7,000 - YTD_Before)
- ✅ YTD after current timecard = exactly $7,000
- ✅ Tax amount = calculated_on × tax_rate

**Key Validation:**
This tests the most complex scenario - partial wage calculation to reach exactly $7,000 cap.

---

### Validation Tests

---

#### TC011: Validate No Employee Exceeds Cap
**Category:** Validation  
**Priority:** Critical  
**Tags:** `validation`, `critical`, `data_integrity`

**Purpose:**
Ensures NO employee has total Amount_Calculated_On exceeding $7,000 in any year.

**How It Works:**

**For each year (2025, 2026):**
```sql
SELECT 
    employee_id, eor_id, state,
    SUM(amount_calculated_on) AS Total
FROM Ps_Eor_Tax
WHERE tax_type_id = 13341
  AND state IN ('CA', 'CT', 'NY')
  AND year = ${year}
GROUP BY employee_id, eor_id, state
HAVING SUM(amount_calculated_on) > 7000  -- Find violations
```

**Pass Criteria:**
- ✅ Query returns 0 rows (no employees exceed cap)
- ✅ Validation passes for both 2025 and 2026

**Fail Scenarios:**
- ❌ Any employee total > $7,000 → Critical data integrity violation

**This is a CRITICAL validation** - if this fails, the entire cost generation logic is broken.

---

#### TC012: Validate Cost Billing Alignment
**Category:** Validation  
**Priority:** High  
**Tags:** `validation`, `data_integrity`

**Purpose:**
Verifies that EVERY billing record has a corresponding cost record.

**How It Works (Single CTE Query):**

**CTE 1: BillingTaxRecords**
```sql
SELECT billing records
WHERE tax_type_id = 13341
  AND work_state IN ('CA', 'CT', 'NY')
  AND is_deleted = 0
```

**CTE 2: ValidTimecards**
```sql
JOIN billing with valid timecards
```

**CTE 3: FilteredByPayYear**
```sql
FILTER to pay_year IN (2025, 2026)
```

**CTE 4: ExistingCostRecords**
```sql
FIND cost records matching billing records
JOIN Ps_Eor_Tax ON timecard_header_id + tax_type_id
```

**Final SELECT:**
```sql
SELECT COUNT(*) AS MissingCostRecords
FROM FilteredByPayYear billing
LEFT JOIN ExistingCostRecords cost
WHERE cost IS NULL  -- Billing without cost
```

**Pass Criteria:**
- ✅ MissingCostRecords = 0
- ✅ All billing records have matching cost records

**Fail Scenarios:**
- ❌ MissingCostRecords > 0 → Stored procedure not generating all cost records

---

### EOR Rule Tests

---

#### TC013: EOR CAPS Work State Calculation
**Category:** EOR Rules  
**Priority:** High  
**Tags:** `eor_rules`, `CAPS`, `functional`

**Purpose:**
Validates CAPS EOR (ID=1) business rules.

**CAPS Rules:**
- **CA Residents:** Cost calculated on ALL work states (regardless of where work performed)
- **Non-CA Residents:** Cost calculated on work state only

**Example:**
```
CA Resident working in NY, CO, CA:
├─ NY work: Cost in CA state (CA resident rule)
├─ CO work: Cost in CA state (CA resident rule)
└─ CA work: Cost in CA state (CA resident rule)

TX Resident working in NY, CO:
├─ NY work: Cost in NY state (work state rule)
└─ CO work: Cost in CO state (work state rule)
```

**How It Works:**
Manual validation through stored procedure logic review and output inspection.

**Pass Criteria:**
- ✅ Stored procedure implements CAPS rules correctly
- ✅ Manual review confirms cost states match expected rules

---

#### TC014: EOR PAI Resident State Calculation
**Category:** EOR Rules  
**Priority:** High  
**Tags:** `eor_rules`, `PAI`, `functional`

**Purpose:**
Validates PAI EOR (ID=3) business rules.

**PAI Rules:**
- **ALL Employees:** Cost calculated on resident state (regardless of work location)

**Example:**
```
NY Resident working in CA, TX, NY:
├─ CA work: Cost in NY state (resident state)
├─ TX work: Cost in NY state (resident state)
└─ NY work: Cost in NY state (resident state)
```

**How It Works:**
Manual validation through stored procedure logic review and output inspection.

**Pass Criteria:**
- ✅ Stored procedure implements PAI rules correctly
- ✅ All PAI employees have cost in resident state

---

### Billing Pool Tests

---

#### TC015: Billing Pool Multi-Client Billing
**Category:** Billing Pool  
**Priority:** Medium  
**Tags:** `billing_pool`, `multi_client`, `functional`

**Purpose:**
Tests billing pool setup where clients in same pool share billing cap.

**Concept:**
```
Billing Pool "Production Studios":
├─ Client A
├─ Client B
└─ Client C

Employee works for all 3 clients:
- Billing: Capped at $7,000 total across all clients in pool
- Cost: Still calculated per employee per EOR (not affected by billing pool)
```

**How It Works:**

**Step 1:** Find billing pools with multiple clients
```sql
SELECT billing_pool_id, COUNT(DISTINCT client_id)
GROUP BY billing_pool_id
HAVING COUNT(DISTINCT client_id) > 1
```

**Step 2:** For each pool, verify employees
```sql
SELECT employee_id, SUM(amount_billed_on) as Total_Billing
WHERE client IN billing_pool
GROUP BY employee_id
HAVING COUNT(DISTINCT client_id) > 1  -- Works for multiple pool clients
```

**Step 3:** Validate billing doesn't exceed cap
```
Total_Billing <= $7,000 (across all pool clients)
```

**Pass Criteria:**
- ✅ Billing pooling working correctly
- ✅ No employee in pool exceeds billing cap

---

#### TC016: Multi-Client Cost Cap Per EOR
**Category:** Billing Pool  
**Priority:** Medium  
**Tags:** `multi_client`, `cost_capping`, `example4`, `functional`

**Purpose:**
Tests Example 4 (Chenna) - Employee working for multiple clients, cost capped at employee+EOR level.

**Scenario (Chenna Example):**
```
Employee: Chenna, NY Resident
EOR: CAPS (ID=1)
Works for: Client 1, Client 2, Client 3 (same billing pool)

Timecard 1: Client 1, $7,000 → Billing: $7,000, Cost: $7,000 (caps)
Timecard 2: Client 2, $4,000 → Billing: $0 (pool cap), Cost: $0 (employee capped)
Timecard 3: Client 3, $5,000 → Billing: $0 (pool cap), Cost: $0 (employee capped)

Result:
- Total Billing: $7,000 (pool cap enforced)
- Total Cost: $7,000 (employee cap enforced)
```

**How It Works:**
```sql
SELECT 
    employee_id, eor_id, state,
    COUNT(DISTINCT client_id) AS ClientCount,
    SUM(cost.amount_calculated_on) AS Total_Cost,
    SUM(billing.amount_billed_on) AS Total_Billing
WHERE multiple clients
GROUP BY employee_id, eor_id, state
```

**Pass Criteria:**
- ✅ Cost total ≤ $7,000 per employee per EOR per state
- ✅ Billing can be less than cost (pool capping)
- ✅ Cost cap enforced even with multiple clients

---

### Example Scenario Tests

---

#### TC017: Jane Doe Example - CA Resident CAPS EOR
**Category:** Example Scenarios  
**Priority:** Medium  
**Tags:** `example1`, `CA_resident`, `CAPS`, `multi_client`

**Purpose:**
Tests Example 1 from specification - Jane Doe, CA resident working in multiple states for CAPS.

**Scenario:**
```
Employee: Jane Doe
Resident State: California
EOR: CAPS (ID=1)

Timecard 1: $7,000 in NY, Client 1
    → Cost in CA: $7,000 (CA resident, caps)

Timecard 2: $7,000 in NY, Client 2
    → Cost in CA: $0 (already capped in CA)

Timecard 3: $7,000 in CO, Client 3
    → Cost in CA: $0 (already capped in CA)
```

**Key Rule:** CA residents in CAPS are taxed on ALL work states combined into CA state tracking.

**How It Works:**
Manual validation through preview output review for employees with:
- Resident state = CA
- EOR = CAPS
- Multiple clients/timecards

**Pass Criteria:**
- ✅ First timecard: Cost calculated
- ✅ Subsequent timecards: Cost = $0 (already capped)
- ✅ All costs in CA state (not work states)

---

#### TC018: Bill Bailey Example - Non-CA Resident CAPS EOR
**Category:** Example Scenarios  
**Priority:** Medium  
**Tags:** `example2`, `non_CA_resident`, `CAPS`, `NY`

**Purpose:**
Tests Example 2 from specification - Bill Bailey, non-CA resident working in NY for CAPS.

**Scenario:**
```
Employee: Bill Bailey
Resident State: Colorado (NOT CA)
EOR: CAPS (ID=1)

Timecard 1: $7,000 in NY, Client 1
    → Cost in NY: $7,000 (work state is NY, one of CA/CT/NY)
    → Tax: $7,000 × 1.1% = $77 (NY rate)
    → Status: Caps in NY

Timecard 2: $7,000 in NY, Client 2
    → Cost in NY: $0 (already capped in NY)
    → Tax: $0

Note: If Bill worked in Colorado or other states (not CA, CT, NY),
      NO Supplemental BCR tax would be calculated for CAPS.
```

**Key Rule:** Non-CA residents in CAPS are taxed on work state ONLY for CA, CT, or NY work locations. Each state has separate $7,000 cap.

**How It Works:**

**Query Logic:**
```sql
SELECT cost records for non-CA residents in CAPS
WHERE resident_state != 'CA'
  AND eor_id = 1 (CAPS)
  AND work_state IN ('CA', 'CT', 'NY')
VERIFY: cost.state = billing.work_state
```

**Pass Criteria:**
- ✅ Cost state = Work state (only when work state is CA, CT, or NY)
- ✅ No cost for work in other states
- ✅ Each applicable work state (CA/CT/NY) has separate $7,000 cap
- ✅ Cost calculated correctly per work state with correct tax rate

---

#### TC019: John Smith Example - PAI EOR Resident State
**Category:** Example Scenarios  
**Priority:** Medium  
**Tags:** `example3`, `PAI`, `NY_resident`, `resident_state`

**Purpose:**
Tests Example 3 from specification - John Smith, NY resident working in different states for PAI.

**Scenario:**
```
Employee: John Smith
Resident State: New York
EOR: PAI (ID=3)

Timecard 1: $7,000 in CA, Client 1
    → Cost in NY: $7,000 (resident state, caps)

Timecard 2: $7,000 in TX, Client 2
    → Cost in NY: $0 (already capped in resident state)

Timecard 3: $7,000 in NY, Client 3
    → Cost in NY: $0 (already capped in resident state)
```

**Key Rule:** PAI employees are taxed on resident state regardless of work location. Single $7,000 cap per resident state.

**How It Works:**

**Query Logic:**
```sql
SELECT cost records for PAI employees
WHERE eor_id = 3 (PAI)
VERIFY: cost.state = resident_state
        cost.state != work_state (unless they match)
```

**Pass Criteria:**
- ✅ Cost state = Resident state (regardless of work state)
- ✅ Single $7,000 cap per resident state (all work locations combined)
- ✅ Cost calculated on resident state

---

### Edge Case Tests

---

#### TC020: Cost Record After Cap Has Zero Values
**Category:** Edge Cases  
**Priority:** High  
**Tags:** `capping`, `post_cap`, `validation`

**Purpose:**
Comprehensive validation that ALL cost records created AFTER employee reaches cap have $0 values.

**How It Works:**

**Step 1: Find when each employee reached cap (CappingPoint CTE)**
```sql
WITH CappingPoint AS (
    SELECT employee_id, eor_id, state,
           MIN(pay_date) AS Cap_Reached_Date,
           YEAR(MIN(pay_date)) AS Cap_Year
    WHERE Running_Total >= $7,000
)
```

**Step 2: Find all cost records AFTER cap date**
```sql
SELECT cost records
WHERE pay_date > Cap_Reached_Date
  AND same employee, eor, state, year
```

**Step 3: Verify all have zero values**
```
FOR each post-cap record:
    Amount_Calculated_On = 0
    Amount = 0
```

**Pass Criteria:**
- ✅ All post-cap records have Amount_Calculated_On = 0
- ✅ All post-cap records have Amount = 0
- ✅ No tax calculated after cap reached

---

#### TC021: Taxable Gross Continues After Cap
**Category:** Edge Cases  
**Priority:** High  
**Tags:** `capping`, `taxable_gross`, `validation`

**Purpose:**
Validates that Taxable_Amount (gross wages) continues to be tracked even after cap is reached.

**Business Rule:**
- Amount_Calculated_On: Stops at $7,000 (cap enforced)
- Amount (tax): Stops when cap reached
- Taxable_Amount: Continues indefinitely (for reporting)

**How It Works:**

**Find employees at cap with multiple records:**
```sql
SELECT employee_id, eor_id, state,
       SUM(amount_calculated_on) AS Total_Calculated_On,
       SUM(taxable_amount) AS Total_Taxable_Gross,
       COUNT(*) AS RecordCount
GROUP BY employee_id, eor_id, state, year
HAVING SUM(amount_calculated_on) = 7000  -- At cap
   AND COUNT(*) > 1  -- Multiple timecards
```

**Validation:**
```
Total_Taxable_Gross >= Total_Calculated_On
```

**Example:**
```
Timecard 1: Calculated_On=$7,000, Taxable=$7,000 (caps)
Timecard 2: Calculated_On=$0, Taxable=$1,500 (gross continues)
Timecard 3: Calculated_On=$0, Taxable=$2,000 (gross continues)

Totals:
- Calculated_On: $7,000 (capped)
- Taxable_Gross: $10,500 (continues)
```

**Pass Criteria:**
- ✅ Taxable_Gross >= Calculated_On for capped employees
- ✅ Gross wages tracked even after cap

**Why Important:** Taxable gross is needed for quarterly/annual reporting even though tax isn't calculated.

---

#### TC022: Verify Tax Rate Application By Date
**Category:** Edge Cases  
**Priority:** Medium  
**Tags:** `tax_rates`, `date_based`, `validation`

**Purpose:**
Validates correct tax rate is applied based on invoice pay date.

**2025 Rate Changes:**
```
Before Dec 16, 2025:
├─ CA: 3.7%
├─ NY: 1.1%
└─ CT: 0.8%

After Dec 16, 2025:
├─ CA: 0% (eliminated)
├─ NY: 0% (eliminated)
└─ CT: 0% (eliminated)
```

**2026 Rates:**
```
All dates in 2026:
├─ CA: 3.8%
├─ NY: TBD
└─ CT: TBD
```

**How It Works:**

**Query 1: Check 2025 rates before Dec 16**
```sql
SELECT state, tax_rate, pay_date
WHERE pay_date >= '2025-05-28'
  AND pay_date < '2025-12-16'
```

**Validation:**
```
IF state = 'CA' THEN rate = 0.037000
IF state = 'NY' THEN rate = 0.011000
IF state = 'CT' THEN rate = 0.008000
```

**Query 2: Check 2025 rates after Dec 16**
```sql
SELECT state, tax_rate, pay_date
WHERE pay_date >= '2025-12-16'
  AND pay_date < '2026-01-01'
```

**Validation:**
```
ALL states: rate = 0.000000 (eliminated)
```

**Query 3: Check 2026 rates**
```sql
SELECT state, tax_rate, pay_date
WHERE pay_date >= '2026-01-01'
```

**Validation:**
```
IF state = 'CA' THEN rate = 0.038000
```

**Pass Criteria:**
- ✅ All rates match expected values for date ranges
- ✅ Rate changes applied on correct dates

---

## Database Schema

### Key Tables

#### Ps_Eor_Tax (Cost Records)
**Purpose:** Stores employee cost records for FUTA BCR supplemental tax

| Column | Type | Description |
|--------|------|-------------|
| `Ps_Eor_Tax_Id` | INT (PK) | Unique cost record ID |
| `Timecard_Header_Id` | INT (FK) | Links to timecard |
| `Tax_Type_Id` | INT (FK) | Tax type (13341 for FUTA BCR) |
| `State` | VARCHAR | State code (CA, CT, NY) |
| `Amount_Calculated_On` | DECIMAL | Subject wages (capped at $7,000 YTD) |
| `Amount` | DECIMAL | Tax amount (Amount_Calculated_On × Tax_Rate) |
| `Taxable_Amount` | DECIMAL | Gross wages (continues after cap) |
| `Pay_Year_Month` | INT | Pay year/month (YYYYMM format) |
| `Tax_Rate` | DECIMAL | Tax rate applied |
| `Created_On` | DATETIME | Record creation timestamp |
| `Updated_By` | INT | User ID who created/updated |
| `Is_Deleted` | BIT | Soft delete flag |

#### Tc_Timecard_Billing_Tax (Billing Records)
**Purpose:** Stores employer billing records for FUTA BCR

| Column | Type | Description |
|--------|------|-------------|
| `Timecard_Billing_Tax_Id` | INT (PK) | Unique billing record ID |
| `Timecard_Header_Id` | INT (FK) | Links to timecard |
| `Tax_Type_Id` | INT (FK) | Tax type (13341 for FUTA BCR) |
| `Work_State` | VARCHAR | Work location state |
| `Amount_Billed_On` | DECIMAL | Subject wages for billing |
| `Amount` | DECIMAL | Billing tax amount |
| `Taxable_Amount` | DECIMAL | Taxable gross wages |
| `Tax_Rate` | DECIMAL | Tax rate |
| `Created_On` | DATETIME | Billing record creation timestamp |
| `Is_Deleted` | BIT | Soft delete flag |

#### Pr_Tax_Type (Tax Type Definitions)
**Purpose:** Defines tax types and rates

| Column | Type | Description |
|--------|------|-------------|
| `Tax_Type_Id` | INT (PK) | Tax type ID (13341) |
| `Tax_Code` | VARCHAR | Tax code identifier |
| `State` | VARCHAR | State code |
| `Tax_Rate` | DECIMAL | Tax rate percentage |
| `Year` | INT | Applicable year |
| `Effective_Date` | DATE | Rate effective date |

---

## Test Execution Flow

### Suite Setup (Before All Tests)
```
1. Setup Database Connection
   └─ Connect to database (TEST or DEV environment)

2. Cleanup Existing Test Data
   └─ Soft-delete old test records (updated_by = 10347)
```

### For Each Test
```
1. Test Setup
   └─ Log test start with timestamp

2. Test Execution
   └─ Execute test logic (queries, validations)

3. Test Teardown
   └─ Log test end with execution time
   └─ Rollback transaction if test failed
```

### Suite Teardown (After All Tests)
```
1. Disconnect From Database
```

---

## Helper Keywords (Reusable Functions)

### Get YTD Subject Wages For Employee
**Purpose:** Calculate year-to-date subject wages for an employee

**Parameters:**
- `${employee_id}` - Employee ID
- `${eor_id}` - EOR ID (1=CAPS, 3=PAI)
- `${state_code}` - State code (CA, CT, NY)
- `${calendar_year}` - Year (2025, 2026)

**Returns:** YTD subject wages (Amount_Calculated_On sum)

**SQL Logic:**
```sql
SELECT SUM(Amount_Calculated_On)
FROM Ps_Eor_Tax
WHERE employee_id = ${employee_id}
  AND eor_id = ${eor_id}
  AND state = ${state_code}
  AND year = ${calendar_year}
  AND tax_type_id = 13341
```

**Usage:**
```robotframework
${ytd}=    Get YTD Subject Wages For Employee    12345    1    CA    2025
Log    Employee 12345 YTD in CA for CAPS: ${ytd}
```

---

### Get Billing Record Details
**Purpose:** Retrieve complete billing record information

**Parameters:**
- `${billing_record_id}` - Timecard_Billing_Tax_Id

**Returns:** List containing:
- Timecard_Billing_Tax_Id
- Timecard_Header_Id
- Tax_Type_Id
- Work_State
- Taxable_Amount
- Amount_Billed_On
- Amount
- Tax_Rate
- Bill_Record_Created_On

**Usage:**
```robotframework
@{billing}=    Get Billing Record Details    987654
${work_state}=    Set Variable    ${billing[0][3]}
```

---

### Verify Cost Record Exists For Billing
**Purpose:** Verify cost record exists for given billing record

**Parameters:**
- `${timecard_header_id}` - Timecard header ID
- `${tax_type_id}` - Tax type ID (13341)

**Validation:**
```sql
SELECT COUNT(*) 
FROM Ps_Eor_Tax
WHERE timecard_header_id = ${timecard_header_id}
  AND tax_type_id = ${tax_type_id}
  AND is_deleted = 0
```

**Pass Criteria:**
- ✅ COUNT > 0 (cost record exists)

**Usage:**
```robotframework
Verify Cost Record Exists For Billing    12345678    13341
```

---

### Verify Cost Record Values
**Purpose:** Validate cost record has expected values

**Parameters:**
- `${cost_record_id}` - Ps_Eor_Tax_Id
- `${expected_calculated_on}` - Expected Amount_Calculated_On
- `${expected_tax_amount}` - Expected Amount (tax)
- `${expected_taxable_amount}` - Expected Taxable_Amount

**Validation:**
```
Actual.Amount_Calculated_On = Expected_Calculated_On
Actual.Amount = Expected_Tax_Amount
Actual.Taxable_Amount = Expected_Taxable_Amount
```

**Usage:**
```robotframework
Verify Cost Record Values    111222    7000.00    259.00    7000.00
```

---

### Calculate Expected Tax Amount
**Purpose:** Calculate expected tax amount from subject wages and rate

**Parameters:**
- `${subject_wages}` - Amount_Calculated_On
- `${tax_rate}` - Tax rate (e.g., 0.037000)

**Returns:** Expected tax amount (rounded to 2 decimals)

**Formula:**
```
Tax_Amount = Subject_Wages × Tax_Rate
Tax_Amount = ROUND(Tax_Amount, 2)
```

**Usage:**
```robotframework
${expected_tax}=    Calculate Expected Tax Amount    7000.00    0.037000
# Returns: 259.00
```

---

## How to Run Tests

### Prerequisites

**Required Software:**
```powershell
# Check if installed
robot --version
pip list | Select-String robot

# Install if needed
pip install robotframework
pip install robotframework-databaselibrary
pip install pyodbc
```

**Required Access:**
- Database access to TEST or DEV environment
- Read/Write permissions on CapsPay database
- Network access to database server

---

### Running All Tests

**Basic Command:**
```powershell
cd d:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert
robot futa_bcr_cost_records_tests.robot
```

**Recommended Command (with organized output):**
```powershell
robot --outputdir results --console colors futa_bcr_cost_records_tests.robot
```

**Expected Output:**
```
🧹 Cleanup: Soft-deleted existing test data from previous runs
========================================
TC001_Verify_Database_Connection | PASS |
TC002_Verify_Required_Tables_Exist | PASS |
...
TC022_Verify_Tax_Rate_Application_By_Date | PASS |
========================================
All Tests | PASS |
20 tests, 20 passed, 0 failed
```

---

### Running Specific Tests

**Single Test:**
```powershell
robot --test "TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation" futa_bcr_cost_records_tests.robot
```

**Tests by Tag:**
```powershell
# Run only critical tests
robot --include critical futa_bcr_cost_records_tests.robot

# Run only setup tests
robot --include setup futa_bcr_cost_records_tests.robot

# Run only validation tests
robot --include validation futa_bcr_cost_records_tests.robot

# Run only scenario tests
robot --include scenario1 futa_bcr_cost_records_tests.robot
```

**Tests by Pattern:**
```powershell
# Run all scenario tests (TC008-TC010)
robot --test "TC00*Scenario*" futa_bcr_cost_records_tests.robot

# Run all validation tests (TC011-TC012)
robot --test "TC01*Validate*" futa_bcr_cost_records_tests.robot
```

---

### Viewing Results

**Open HTML Report:**
```powershell
start results\report.html
```

**Open Detailed Log:**
```powershell
start results\log.html
```

**Report Files Generated:**
- `report.html` - High-level test summary (pass/fail counts, timing)
- `log.html` - Detailed execution log (queries, assertions, errors)
- `output.xml` - Machine-readable results (for CI/CD integration)

---

## Understanding Test Results

### Success Indicators

**Console Output:**
```
TC001_Verify_Database_Connection | PASS |
⏱️  Test "TC001_Verify_Database_Connection" completed in 0.5 seconds
```

**HTML Report:**
- 🟢 Green status
- ✓ PASS indicator
- Execution time shown

### Failure Indicators

**Console Output:**
```
TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation | FAIL |
AssertionError: Expected 7000.00 but got 6500.00
```

**HTML Report:**
- 🔴 Red status
- ✗ FAIL indicator
- Error message with details
- Stack trace in log.html

---

## Test Data Requirements

### Minimum Data Needed

**For Tests to Pass:**

1. **Billing Records:**
   - At least 5-10 billing records in `Tc_Timecard_Billing_Tax`
   - Tax_Type_Id = 13341
   - Work_State IN ('CA', 'CT', 'NY')
   - Pay years: 2025, 2026

2. **Employee Data:**
   - Employees in both CAPS (EOR 1) and PAI (EOR 3)
   - CA residents and non-CA residents
   - Some employees with YTD < $7,000
   - Some employees with YTD = $7,000 (at cap)
   - Some employees with YTD that caps on specific timecard

3. **Multi-Client Scenarios:**
   - At least one employee working for multiple clients
   - At least one billing pool with multiple clients

4. **Date Range:**
   - Records spanning: May 2025 → Dec 2026
   - Some before Dec 16, 2025 (rate change date)
   - Some after Dec 16, 2025 (eliminated rate)
   - Some in 2026 (new rates)

---

## Test Scenarios Explained

### Scenario 1: Normal Cost Record Creation (YTD < Cap)

**Business Rule:**
When employee's YTD subject wages are below $7,000, cost records are created with full billing amount.

**Test Flow:**
```
1. Employee YTD: $5,000
2. New timecard billing: $1,500
3. YTD + Current: $6,500 (still below $7,000)

Expected Cost Record:
- Amount_Calculated_On: $1,500 (full amount)
- Amount: $1,500 × 0.037 = $55.50 (for CA 2025)
- Taxable_Amount: $1,500
```

**Query Logic:**
1. Calculate YTD per employee/EOR/state
2. Filter: YTD + Current < $7,000
3. Verify: Cost.Amount_Calculated_On = Billing.Amount_Billed_On

---

### Scenario 2: Post-Cap Cost Records (YTD = Cap)

**Business Rule:**
When employee has ALREADY reached $7,000 cap, subsequent cost records have $0 for Amount_Calculated_On and Amount.

**Test Flow:**
```
1. Employee YTD: $7,000 (already at cap)
2. New timecard billing: $2,000
3. YTD is already at cap

Expected Cost Record:
- Amount_Calculated_On: $0 (no more tax calculated)
- Amount: $0 (no tax due)
- Taxable_Amount: $2,000 (gross continues)
```

**Query Logic:**
1. Find employees with YTD = $7,000
2. Find their subsequent timecards
3. Verify: Cost.Amount_Calculated_On = $0 AND Cost.Amount = $0

---

### Scenario 3: Partial Wage Calculation (Caps on Current)

**Business Rule:**
When employee caps on the CURRENT timecard, calculate on only the remaining amount to reach $7,000.

**Test Flow:**
```
1. Employee YTD before: $6,200
2. New timecard billing: $1,500
3. YTD + Current: $7,700 (would exceed cap)
4. Remaining to cap: $7,000 - $6,200 = $800

Expected Cost Record:
- Amount_Calculated_On: $800 (only up to cap)
- Amount: $800 × 0.037 = $29.60 (for CA 2025)
- Taxable_Amount: $1,500 (full gross)
```

**Query Logic (CTE-based):**
1. Calculate YTD_Before_Current using window function
2. Filter: YTD_Before < $7,000 AND (YTD_Before + Current) >= $7,000
3. Verify: Cost.Amount_Calculated_On = ($7,000 - YTD_Before)

**This is the most complex scenario to test!**

---

## Common Test Patterns

### Pattern 1: YTD Calculation
```robotframework
${ytd}=    Get YTD Subject Wages For Employee    ${employee_id}    ${eor_id}    ${state}    ${year}
Log    Employee ${employee_id} YTD: ${ytd}
```

**Used in:** TC008, TC009, TC010, TC011

---

### Pattern 2: Cost-Billing Comparison
```robotframework
@{records}=    Execute SQL Query And Return Results    ${query}
FOR    ${record}    IN    @{records}
    ${billing_amount}=    Set Variable    ${record[4]}
    ${cost_amount}=    Set Variable    ${record[1]}
    Should Be Equal As Numbers    ${cost_amount}    ${billing_amount}
END
```

**Used in:** TC008, TC012

---

### Pattern 3: Cap Enforcement Validation
```robotframework
${total_calculated_on}=    [Get total for employee]
Should Be True    ${total_calculated_on} <= ${WAGE_CAP}
```

**Used in:** TC009, TC010, TC011, TC020

---

### Pattern 4: State-Based Validation
```robotframework
${cost_state}=    Set Variable    ${record[4]}
${work_state}=    Set Variable    ${record[5]}
${resident_state}=    Set Variable    ${record[2]}

# CAPS non-CA: cost state = work state
# PAI: cost state = resident state
```

**Used in:** TC013, TC014, TC018, TC019

---

## Troubleshooting

### Common Issues

#### Issue 1: Database Connection Failed
**Error:** `Unable to connect to database`

**Solution:**
```powershell
# Check network connectivity
Test-NetConnection cpas-db-qa1.dev.aws.castandcrew.com -Port 1433

# Verify you're on VPN (if required)
# Check database permissions
```

---

#### Issue 2: No Test Data Found
**Error:** `No capping scenarios found in test data`

**Solution:**
```sql
-- Check if test data exists
SELECT COUNT(*) 
FROM CapsPay.Ps_Eor_Tax
WHERE Tax_Type_Id = 13341
  AND State IN ('CA', 'CT', 'NY')
  AND Is_Deleted = 0

-- If 0, need to:
1. Run stored procedure to generate cost records
2. Or create test billing records first
```

---

#### Issue 3: Test Timeout
**Error:** `Test timeout 60 minutes exceeded`

**Solution:**
```robotframework
# In test file, increase timeout:
Test Timeout     120 minutes  # Increase from 60 to 120
```

---

#### Issue 4: Cleanup Fails
**Error:** `Error in Cleanup Existing Test Data`

**Solution:**
```sql
-- Manually run cleanup
UPDATE CapsPay.Ps_Eor_Tax
SET is_deleted = 1, updated_on = GETDATE(), updated_by = 10347
WHERE tax_type_id = 13341 AND updated_by = 10347 AND is_deleted = 0
```

---

#### Issue 5: ProgrammingError
**Error:** `ProgrammingError: No results. Previous SQL was not a query.`

**Cause:** Query contains non-SELECT statements (UPDATE, DROP TABLE)

**Solution:** 
- Use `Execute SQL String` for non-query SQL
- Use `Query` or `Execute SQL Query And Return Results` for SELECT queries
- TC010 and TC012 have been converted to single CTE queries to avoid this

---

## Expected Test Results

### All Tests Passing
```
==============================================================================
FUTA BCR Cost Records Test Suite - CPY-4767
==============================================================================
TC001_Verify_Database_Connection                              | PASS |
TC002_Verify_Required_Tables_Exist                            | PASS |
TC003_Verify_Cost_Generation_Stored_Procedure_Exists          | PASS |
TC004_Verify_Tax_Rates_2025_CA                                | PASS |
TC005_Verify_Tax_Rates_2025_NY                                | PASS |
TC006_Verify_Tax_Rates_2025_CT                                | PASS |
TC007_Verify_Tax_Rates_2026_CA                                | PASS |
TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation        | PASS |
TC009_Scenario2_YTD_Equals_Cap_Cost_Record_Zero_Values        | PASS |
TC010_Scenario3_YTD_Caps_On_Current_Timecard                  | PASS |
TC011_Validate_No_Employee_Exceeds_Cap                        | PASS |
TC012_Validate_Cost_Billing_Alignment                         | PASS |
TC013_EOR_CAPS_Work_State_Calculation                         | PASS |
TC014_EOR_PAI_Resident_State_Calculation                      | PASS |
TC015_Billing_Pool_Multi_Client_Billing                       | PASS |
TC016_Multi_Client_Cost_Cap_Per_EOR                           | PASS |
TC017_Jane_Doe_Example_CA_Resident_CAPS_EOR                   | PASS |
TC018_Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR            | PASS |
TC019_John_Smith_Example_PAI_EOR_Resident_State               | PASS |
TC020_Cost_Record_After_Cap_Has_Zero_Values                   | PASS |
TC021_Taxable_Gross_Continues_After_Cap                       | PASS |
TC022_Verify_Tax_Rate_Application_By_Date                     | PASS |
==============================================================================
20 tests, 20 passed, 0 failed
==============================================================================
```

### Typical Execution Time
- **Setup tests (TC001-TC007):** ~5-10 seconds total
- **Scenario tests (TC008-TC010):** ~10-30 seconds each
- **Validation tests (TC011-TC012):** ~15-45 seconds each
- **EOR/Pool tests (TC013-TC016):** ~5-15 seconds each
- **Example tests (TC017-TC019):** ~5-10 seconds each
- **Edge case tests (TC020-TC022):** ~15-30 seconds each

**Total Suite Time:** ~5-15 minutes (depending on data volume)

---

## Test Coverage Matrix

### By Test Category

| Category | Test Count | Coverage |
|----------|-----------|----------|
| **Setup & Configuration** | 7 | Database, tables, procedures, rates |
| **Core Functionality** | 3 | All 3 YTD cap scenarios |
| **Validation** | 2 | Cap enforcement, cost-billing alignment |
| **EOR Rules** | 2 | CAPS and PAI business rules |
| **Billing Pool** | 2 | Multi-client billing and cost capping |
| **Example Scenarios** | 3 | Real-world specification examples |
| **Edge Cases** | 3 | Post-cap, taxable gross, rate changes |
| **TOTAL** | **20** | **Comprehensive coverage** |

---

### By Business Rule

| Business Rule | Test Cases | Status |
|---------------|-----------|--------|
| **$7,000 Annual Cap** | TC008, TC009, TC010, TC011, TC020 | ✅ Covered |
| **YTD Calculation** | TC008, TC009, TC010, TC021 | ✅ Covered |
| **Cost-Billing Alignment** | TC008, TC012 | ✅ Covered |
| **CAPS EOR Rules** | TC013, TC017, TC018 | ✅ Covered |
| **PAI EOR Rules** | TC014, TC019 | ✅ Covered |
| **Billing Pool** | TC015, TC016 | ✅ Covered |
| **Tax Rates** | TC004-TC007, TC022 | ✅ Covered |
| **Processing Order** | TC010 (Created_On order) | ✅ Covered |
| **Taxable Gross Continuation** | TC021 | ✅ Covered |

---

## Key SQL Patterns Used

### Pattern 1: YTD Calculation with Window Function
```sql
SUM(Amount_Calculated_On) OVER (
    PARTITION BY Eor_Employee_Id, Eor_Id, State, Year
    ORDER BY Created_On
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
) AS YTD_Before_Current
```

**Purpose:** Calculate running total of subject wages up to (but not including) current record.

**Used in:** TC009, TC010, TC020

---

### Pattern 2: Common Table Expressions (CTEs)
```sql
WITH BaseCTE AS (
    SELECT ... FROM table1
),
DerivedCTE AS (
    SELECT ... FROM BaseCTE JOIN table2
)
SELECT ... FROM DerivedCTE
```

**Purpose:** Break complex queries into logical steps, avoid temp tables.

**Used in:** TC010, TC012, TC018, TC019, TC020

---

### Pattern 3: Multi-Table Joins
```sql
FROM Ps_Eor_Tax cost
INNER JOIN Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
```

**Purpose:** Link cost records through timecard → paysheet → invoice group hierarchy.

**Used in:** Most test cases

---

### Pattern 4: Date-Based Filtering
```sql
WHERE YEAR(CAST(CAST(Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = 2025
  -- OR --
WHERE ig.Pay_Date >= '2025-01-01' AND ig.Pay_Date < '2026-01-01'
```

**Purpose:** Filter records by calendar year.

**Used in:** TC008-TC011, TC020-TC022

---

## Test Assertions

### Numeric Assertions
```robotframework
Should Be Equal As Numbers    ${actual}    ${expected}
...    Error message if fails

Should Be True    ${value} <= ${WAGE_CAP}
...    Value should not exceed cap

Should Be True    ${taxable_gross} >= ${calculated_on}
...    Taxable should be >= calculated on
```

---

### String Assertions
```robotframework
Should Be Equal As Strings    ${cost_state}    ${work_state}
...    Cost state should match work state

Should Contain    ${state_list}    ${expected_state}
...    State should be in list
```

---

### Count Assertions
```robotframework
${count}=    Get Length    ${results}
Should Be Equal As Numbers    ${count}    0
...    Should find no violations

Should Be True    ${count} > 0
...    Should find at least one record
```

---

## Performance Expectations

### Query Performance Thresholds

**Per Variable:** `${PERFORMANCE_THRESHOLD_SECONDS}` = 60 seconds

**Expected Query Times:**
- Simple selects: < 1 second
- YTD calculations: 5-15 seconds
- Complex CTEs: 10-30 seconds
- Multi-state aggregations: 15-45 seconds

**If queries exceed 60 seconds:**
- Check database indexes
- Review query execution plan
- Consider adding indexes on:
  - `Ps_Eor_Tax.Tax_Type_Id`
  - `Ps_Eor_Tax.State`
  - `Ps_Eor_Tax.Created_On`
  - `Tc_Timecard_Billing_Tax.Tax_Type_Id`
  - `Tc_Timecard_Billing_Tax.Work_State`

---

## Data Cleanup

### Automatic Cleanup (Suite Setup)

**Keyword:** `Cleanup Existing Test Data`

**Executed:** Before all tests run

**SQL:**
```sql
UPDATE CapsPay.Ps_Eor_Tax
SET is_deleted = 1,
    updated_on = GETDATE(),
    updated_by = 10347
WHERE tax_type_id = 13341
  AND is_deleted = 0
  AND updated_by = 10347  -- Only test user data
```

**Purpose:**
- Removes data from previous test runs
- Ensures clean state
- Prevents conflicts/duplicates

**Safety:**
- ✅ Only deletes test user data (updated_by = 10347)
- ✅ Only affects FUTA BCR tax type (13341)
- ✅ Soft delete (can be recovered)

---

### Manual Cleanup (If Needed)

```sql
-- View test data to be cleaned
SELECT * 
FROM CapsPay.Ps_Eor_Tax
WHERE tax_type_id = 13341
  AND updated_by = 10347
  AND is_deleted = 0

-- Clean up
UPDATE CapsPay.Ps_Eor_Tax
SET is_deleted = 1, updated_on = GETDATE()
WHERE tax_type_id = 13341 AND updated_by = 10347 AND is_deleted = 0
```

---

## Real-World Examples from Specification

### Example 1: Jane Doe (CA Resident, CAPS)
**TC017**

**Employee:** Jane Doe  
**Resident:** California  
**EOR:** CAPS (ID=1)

| Timecard | Work State | Client | Billing Amount | Cost State | Cost Amount |
|----------|------------|--------|----------------|------------|-------------|
| 1 | NY | Client 1 | $7,000 | **CA** | $7,000 (caps) |
| 2 | NY | Client 2 | $7,000 | **CA** | $0 (capped) |
| 3 | CO | Client 3 | $7,000 | **CA** | $0 (capped) |

**Key:** CA residents in CAPS → All work states combined into CA cost tracking

---

### Example 2: Bill Bailey (Non-CA Resident, CAPS)
**TC018**

**Employee:** Bill Bailey  
**Resident:** Colorado  
**EOR:** CAPS (ID=1)

| Timecard | Work State | Client | Billing Amount | Cost State | Cost Amount | Tax Rate |
|----------|------------|--------|----------------|------------|-------------|----------|
| 1 | NY | Client 1 | $7,000 | **NY** | $7,000 (caps in NY) | 1.1% = $77 |
| 2 | NY | Client 2 | $7,000 | **NY** | $0 (capped in NY) | 0% = $0 |

**Note:** If Bill worked in Colorado (or any state besides CA, CT, NY), NO cost record would be created.

**Key:** Non-CA residents in CAPS → Only CA, CT, NY work states are taxed. Each has separate $7,000 cap.

---

### Example 3: John Smith (NY Resident, PAI)
**TC019**

**Employee:** John Smith  
**Resident:** New York  
**EOR:** PAI (ID=3)

| Timecard | Work State | Client | Billing Amount | Cost State | Cost Amount |
|----------|------------|--------|----------------|------------|-------------|
| 1 | CA | Client 1 | $7,000 | **NY** | $7,000 (resident state, caps) |
| 2 | TX | Client 2 | $7,000 | **NY** | $0 (capped in resident state) |
| 3 | NY | Client 3 | $7,000 | **NY** | $0 (capped in resident state) |

**Key:** PAI employees → Cost always in resident state, single cap regardless of work locations

---

### Example 4: Chenna (Multi-Client, Billing Pool)
**TC016**

**Employee:** Chenna  
**Resident:** New York  
**EOR:** CAPS (ID=1)  
**Billing Pool:** All clients in same pool

| Timecard | Work State | Client | Billing Amount | Cost State | Cost Amount |
|----------|------------|--------|----------------|------------|-------------|
| 1 | NY | Client 1 | $7,000 | **NY** | $7,000 (caps) |
| 2 | NY | Client 2 | $0 (pool cap) | **NY** | $0 (employee capped) |
| 3 | NY | Client 3 | $0 (pool cap) | **NY** | $0 (employee capped) |

**Key:** Billing pool caps billing at $7,000 across all clients, cost still capped per employee

---

## Test Execution Checklist

### Before Running Tests

- [ ] Database accessible (TEST or DEV)
- [ ] Robot Framework installed
- [ ] Database libraries installed (pyodbc, DatabaseLibrary)
- [ ] Correct environment set in `${ENVIRONMENT}` variable
- [ ] Test data exists (billing records for CA, CT, NY)
- [ ] Stored procedure exists (if testing procedure execution)

### After Running Tests

- [ ] Review HTML report (report.html)
- [ ] Check all tests passed
- [ ] Review execution times
- [ ] Investigate any failures
- [ ] Verify test data cleanup completed
- [ ] Document any issues found

---

## Continuous Integration

### For CI/CD Pipelines

**Command:**
```powershell
robot --outputdir test-results `
      --xunit junit-output.xml `
      --loglevel INFO `
      --console colors `
      futa_bcr_cost_records_tests.robot

# Check exit code
if ($LASTEXITCODE -ne 0) {
    Write-Error "FUTA BCR tests failed!"
    exit $LASTEXITCODE
}
```

**Jenkins/Azure DevOps Integration:**
- Parse `junit-output.xml` for test results
- Archive `log.html` and `report.html`
- Fail build if any test fails

---

## Appendix A: Complete Test List

| ID | Test Name | Category | Priority | Duration |
|----|-----------|----------|----------|----------|
| TC001 | Verify Database Connection | Setup | Critical | ~1s |
| TC002 | Verify Required Tables Exist | Setup | Critical | ~1s |
| TC003 | Verify Cost Generation Stored Procedure Exists | Setup | Critical | ~1s |
| TC004 | Verify Tax Rates 2025 CA | Setup | High | ~1s |
| TC005 | Verify Tax Rates 2025 NY | Setup | High | ~1s |
| TC006 | Verify Tax Rates 2025 CT | Setup | High | ~1s |
| TC007 | Verify Tax Rates 2026 CA | Setup | High | ~1s |
| TC008 | Scenario 1: YTD Less Than Cap | Core | Critical | ~15s |
| TC009 | Scenario 2: YTD Equals Cap | Core | Critical | ~15s |
| TC010 | Scenario 3: YTD Caps On Current | Core | Critical | ~20s |
| TC011 | Validate No Employee Exceeds Cap | Validation | Critical | ~30s |
| TC012 | Validate Cost Billing Alignment | Validation | High | ~25s |
| TC013 | EOR CAPS Work State Calculation | EOR Rules | High | ~5s |
| TC014 | EOR PAI Resident State Calculation | EOR Rules | High | ~5s |
| TC015 | Billing Pool Multi-Client Billing | Billing Pool | Medium | ~10s |
| TC016 | Multi-Client Cost Cap Per EOR | Billing Pool | Medium | ~15s |
| TC017 | Jane Doe Example (CA Resident CAPS) | Examples | Medium | ~5s |
| TC018 | Bill Bailey Example (Non-CA CAPS) | Examples | Medium | ~20s |
| TC019 | John Smith Example (PAI Resident) | Examples | Medium | ~15s |
| TC020 | Cost Record After Cap Has Zero | Edge Cases | High | ~25s |
| TC021 | Taxable Gross Continues After Cap | Edge Cases | High | ~20s |
| TC022 | Tax Rate Application By Date | Edge Cases | Medium | ~25s |

**Total:** 20 tests, ~5-15 minutes execution time

---

## Appendix B: Tag Reference

### Available Tags

| Tag | Purpose | Test Count | Usage |
|-----|---------|-----------|-------|
| `setup` | Setup tests | 7 | `--include setup` |
| `critical` | Critical tests | 5 | `--include critical` |
| `validation` | Validation tests | 4 | `--include validation` |
| `functional` | Functional tests | 9 | `--include functional` |
| `scenario1` | Scenario 1 tests | 1 | `--include scenario1` |
| `scenario2` | Scenario 2 tests | 1 | `--include scenario2` |
| `scenario3` | Scenario 3 tests | 1 | `--include scenario3` |
| `eor_rules` | EOR rule tests | 2 | `--include eor_rules` |
| `billing_pool` | Billing pool tests | 2 | `--include billing_pool` |
| `capping` | Cap-related tests | 6 | `--include capping` |
| `cost_creation` | Cost creation tests | 3 | `--include cost_creation` |
| `data_integrity` | Data integrity tests | 2 | `--include data_integrity` |
| `CAPS` | CAPS EOR tests | 3 | `--include CAPS` |
| `PAI` | PAI EOR tests | 2 | `--include PAI` |
| `CA` | California tests | 1 | `--include CA` |
| `NY` | New York tests | 2 | `--include NY` |
| `CT` | Connecticut tests | 1 | `--include CT` |
| `2025` | 2025 year tests | 3 | `--include 2025` |
| `2026` | 2026 year tests | 1 | `--include 2026` |

---

## Appendix C: Database Queries Reference

### Query 1: Find All FUTA BCR Cost Records
```sql
SELECT 
    cost.Ps_Eor_Tax_Id,
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    cost.State,
    cost.Amount_Calculated_On,
    cost.Amount,
    cost.Taxable_Amount,
    cost.Tax_Rate,
    cost.Pay_Year_Month,
    ig.Pay_Date
FROM CapsPay.Ps_Eor_Tax cost WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK) 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK) 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
INNER JOIN CapsPay.Pr_Invoice_Group ig WITH (NOLOCK) 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
WHERE cost.Tax_Type_Id = 13341
  AND cost.State IN ('CA', 'CT', 'NY')
  AND cost.Is_Deleted = 0
ORDER BY ps.Eor_Employee_Id, ig.Eor_Id, cost.State, cost.Created_On
```

---

### Query 2: Calculate Employee YTD
```sql
SELECT 
    ps.Eor_Employee_Id,
    ig.Eor_Id,
    cost.State,
    YEAR(ig.Pay_Date) AS Year,
    SUM(cost.Amount_Calculated_On) AS YTD_Subject_Wages,
    SUM(cost.Taxable_Amount) AS YTD_Taxable_Gross,
    COUNT(*) AS RecordCount
FROM CapsPay.Ps_Eor_Tax cost WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK) 
    ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK) 
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig WITH (NOLOCK) 
    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
GROUP BY ps.Eor_Employee_Id, ig.Eor_Id, cost.State, YEAR(ig.Pay_Date)
ORDER BY ps.Eor_Employee_Id, ig.Eor_Id, cost.State, YEAR(ig.Pay_Date)
```

---

### Query 3: Find Cost Records Without Billing
```sql
SELECT 
    cost.Ps_Eor_Tax_Id,
    cost.Timecard_Header_Id,
    cost.State
FROM CapsPay.Ps_Eor_Tax cost WITH (NOLOCK)
WHERE cost.Tax_Type_Id = 13341
  AND cost.State IN ('CA', 'CT', 'NY')
  AND cost.Is_Deleted = 0
  AND NOT EXISTS (
      SELECT 1
      FROM CapsPay.Tc_Timecard_Billing_Tax btax
      WHERE btax.Timecard_Header_Id = cost.Timecard_Header_Id
        AND btax.Tax_Type_Id = cost.Tax_Type_Id
        AND btax.Is_Deleted = 0
  )
```

---

## Document Maintenance

**Version:** 1.0  
**Date:** April 6, 2026  
**Author:** Development Team  
**Status:** Active

**Update Schedule:**
- Review after each test suite modification
- Update when new test cases added
- Update when business rules change
- Quarterly review for accuracy

**Change Log:**
| Date | Version | Changes | Author |
|------|---------|---------|--------|
| 2026-04-06 | 1.0 | Initial comprehensive documentation | Dev Team |

---

**Test Suite:** FUTA BCR Cost Records  
**Total Tests:** 20  
**Coverage:** Comprehensive  
**Status:** Production-Ready ✅

