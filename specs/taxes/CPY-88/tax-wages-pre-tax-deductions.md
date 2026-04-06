# Tax Wages and Pre-Tax Deductions Specification

## Epic Ticket: #02591123
**Root Cause:** Update Symmetry Implementation for Employee taxes for State Income Taxable Wages (Federal vs State Income taxes wages issue)

**Date:** March 16, 2026 - Changed from 'bug' to 'Epic' to track all related issues for this bundle.

---

## Overview

This specification defines how pre-tax deductions (401k, 403b, Section 125, etc.) impact taxable wages for Federal Income Tax (FIT), State Income Tax (SIT), FICA, Medicare, and local/city taxes across different states and scenarios.

---

## General Requirements

### Core Principle
All employee taxes are calculated based on work location(s), with specific rules for residency, reciprocity, and pre-tax deduction treatment by jurisdiction.

---

## Federal Income Tax (FIT) Taxable Wages

### Rule: FIT-001
**All States (Taxable and Non-Taxable)**
- FIT taxable wages **SHALL** be reduced by both:
  - Pre-tax 401(k)/403(b) contributions
  - Section 125 (S125) pre-tax amounts (insurance, FSA, etc.)

---

## FICA and Medicare Taxable Wages

### Rule: FICA-001
**FICA and Medicare Tax Calculation**
- FICA and Medicare taxable wages **SHALL** be reduced **ONLY** by Section 125 (S125) pre-tax amounts
- FICA and Medicare taxable wages **SHALL NOT** be reduced by 401(k)/403(b) contributions

---

## State Income Tax (SIT) Taxable Wages

### General State Rules

#### Rule: SIT-001 - Non-Taxing States
**States with No Income Tax:** Alaska (AK), Florida (FL), Nevada (NV), New Hampshire (NH), South Dakota (SD), Tennessee (TN), Texas (TX), Washington (WA), Wyoming (WY)

- SIT Wages **SHALL NOT** be reduced by pre-tax deductions
- State taxable wages **SHALL** be generated and reported for W-2 purposes
- Wages equal gross wages without any pre-tax reductions

**Business Issue:** After 9/19/24 deployment, work done in non-taxing states was not generating State Taxable wages. This must be fixed for W-2 reporting.

#### Rule: SIT-002 - Default Taxing States
For most states (unless specified below with special rules):
- SIT taxable wages **SHALL** be reduced by both:
  - Pre-tax 401(k)/403(b) contributions
  - Section 125 (S125) pre-tax amounts

---

### State-Specific Rules

#### Rule: SIT-PA - Pennsylvania (PA)
**Pennsylvania State Income Tax Treatment**

1. **FIT Taxable Wages:**
   - **SHALL** be reduced by both pre-tax 401K and S125

2. **PA SIT Taxable Wages:**
   - **SHALL NOT** be reduced by pre-tax 401K
   - **SHALL NOT** be reduced by Section 125 (S125)
   - No change to PA SIT taxable wages for any pre-tax amounts

**Summary:** PA SIT does not recognize ANY pre-tax deductions

---

#### Rule: SIT-NJ - New Jersey (NJ)
**New Jersey State Income Tax Treatment**

- NJ SIT taxable wages **SHALL** be reduced by pre-tax 401K/403(b) contributions
- NJ SIT taxable wages **SHALL NOT** be reduced by Section 125 (S125) amounts

**Summary:** NJ SIT is reduced only by pretax 401K (and not S125)

---

#### Rule: SIT-CA - California (CA)
**California Resident and Tax Rules**

1. **CA Resident Working Anywhere:**
   - Use work location for employee (EE) taxes
   - CA SDI **SHALL** be calculated for CA Resident
   
2. **Employer (ER) Taxes:**
   - Employer **SHALL** pay CA SUTA regardless of work location for CA residents
   - SUTA **SHALL NOT** be calculated for any other state if employee is CA Resident

3. **Pre-tax Treatment:**
   - Follow general state rules for CA SIT wages (reduced by 401k and S125)

---

### Rule: SIT-003 - Reciprocity Rules
**States with Reciprocity Agreements**

When an employee resides in a state that has reciprocity with another state:
- **All work location wages SHALL be applied to the resident state**
- No state taxes for the work state
- $0 taxable wages for the work state with reciprocity

**Example:**
- AZ resident working in Oregon
- Result: AZ state taxable wages calculated, $0 for Oregon

**Test Case Required:** Verify reciprocity flag in calculation system

---

## Puerto Rico (PR) Tax Rules

### Rule: PR-001 - Puerto Rico Tax Treatment
**Special handling required for Puerto Rico**

**Test Cases Required:**
1. **PR Resident working in PR:**
   - Need separate test case for US resident vs PR Resident
   
2. **PR Resident working in mainland US (e.g., CA):**
   - Validate tax treatment

3. **US Resident working in PR:**
   - Separate test case required

**Note:** All PR tests must be done in both CAPS and PAI systems.

---

## Canada Tax Rules

### Rule: CAN-001 - Canada Work Location
**Canada work location wage impact on resident state**

**Investigation Required:** How do Canada work location wages impact the employee's Resident State Taxable wages?
**Reference:** Jesse Sandler case - Employee lived in Michigan and worked in both US and Canada (Ontario) on 1 timecard

**Test Cases Required:**
1. Employee working only in Canada
2. US Employee working in Canada and US on same timecard
3. Canada resident working in Canada

---

## City/Local Tax Rules

### Rule: LOCAL-001 - City/Local Taxable Wages
**City and Local tax subject wages**

City taxes must be validated for:
- New York City (NYC)
- San Francisco
- Colorado cities
- Oregon cities
- Philadelphia
- Pittsburgh
- Michigan cities
- Ohio cities
- Kentucky cities

**Pre-tax Treatment:** Varies by locality - requires specific validation per city

---

## Multiple Work Locations

### Rule: MULTI-001 - Multiple State Work Locations
**Employee working in multiple states on single timecard**

- Taxable wages **SHALL** be allocated to each work location state
- Each state's pre-tax deduction rules **SHALL** apply to its portion of wages
- Resident state rules take precedence per reciprocity agreements

**Test Case Example:** MI resident working in OH, MI, SD, and Toronto Canada on 1 timecard

---

## Supplemental Wages

### Rule: SUPP-001 - Bonus and Supplemental Wage Treatment
**Supplemental wages (bonuses) with and without pre-tax**

**Test Cases Required:**
1. Bonus with pre-tax deductions
2. Bonus without pre-tax deductions

**Note:** Must validate in both CAPS and PAI

---

## Post-Tax Deductions

### Rule: POST-001 - Post-Tax Amount Treatment
**Post-tax deductions (Roth, transit, etc.)**

- Post-tax amounts **SHALL NOT** reduce any taxable wages
- FIT, SIT, FICA, Medicare wages remain at gross (minus any pre-tax deductions)

**Test Cases:** Include validation with post-tax amounts (Roth, transit, etc.)

---

## FICA/Medicare Capping

### Rule: CAP-001 - FICA and Medicare Wage Caps
**Employer and Employee FICA/Medicare capping with client pooling**

**Test Cases Required:**
1. Employee FICA/Medicare cap validation
2. Employer FICA/Medicare cap validation
3. Client pooling scenarios

---

## Testing Strategy

### Test Employee Naming Convention
**Rule: TEST-001**
- Create test employees with first/last name indicating resident state
- Examples:
  - "CARES Employee" for California resident
  - "NYRES Employee" for New York resident
  - "PARES Employee" for Pennsylvania resident
  - "NJRES Employee" for New Jersey resident

**Purpose:** Makes it easier to review invoice test results

---

### UAT Data Query Requirements
**Rule: TEST-002**
For UAT approval with Tax Department, provide a data query showing:
- Taxable Wages
- Calculated On Amount Wages
- Tax Amount
- Per Invoice, Employee, and Tax

**Format:** SQL query for actual liability records per employee per invoice

---

## Comprehensive Test Cases

### Test Case 1: CA Resident Working in NY
- **Resident State:** California
- **Work Location:** New York
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** CA SIT and NY SIT calculations

### Test Case 2: CA Resident Working in Colorado
- **Resident State:** California
- **Work Location:** Colorado
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** State and CO City taxes

### Test Case 3: CA Resident Working in Oregon
- **Resident State:** California
- **Work Location:** Oregon
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** State and OR City taxes


### Test Case 4: NY Resident Working Multiple Locations
- **Resident State:** New York
- **Work Locations:** NYC and San Francisco
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** State and City taxes (NYC)

### Test Case 5: Philadelphia Resident Working in Pittsburgh
- **Resident State:** Pennsylvania
- **Work Location:** Pittsburgh, PA
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** PA SIT (no pre-tax reduction) and city taxes

### Test Case 6: AZ Resident Working in Oregon
- **Resident State:** Arizona
- **Work Location:** Oregon
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** Reciprocity - AZ wages, $0 Oregon wages

### Test Case 7: MI Resident - Multiple States + Canada
- **Resident State:** Michigan
- **Work Locations:** OH, MI, SD, Toronto Canada (1 timecard)
- **Deductions:** 
  - First timecard: Pre-tax 401k
  - Second timecard: Pre-tax 401k and pre-tax insurance
- **Validate:** State and Michigan & OH City taxes

### Test Case 8: TX Resident - Multiple States
- **Resident State:** Texas
- **Work Locations:** CA, TX, PA, New York
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** Multiple state tax calculations (TX has no SIT)

### Test Case 9: Maryland Resident - Multiple States
- **Resident State:** Maryland
- **Work Locations:** MD, DC, VA, WV
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** Multiple state tax calculations

### Test Case 10: Virginia Resident - Multiple States
- **Resident State:** Virginia
- **Work Locations:** MD, DC, KY, WV
- **Deductions:** Pre-tax 401k and pre-tax insurance
- **Validate:** State and KY City taxes

### Test Case 11: CA Resident Working in NV (Non-Taxing State)
- **Resident State:** California
- **Work Location:** Nevada
- **Batch:** Stage Batch 1678412
- **Issue:** No taxable wages shown for NV after 9/19/24 deployment
- **Validate:** NV state taxable wages generated (equal to gross, no pre-tax reduction)

### Test Case 12: FL Resident/Worker (Non-Taxing State)
- **Resident State:** Florida
- **Work Location:** Florida
- **Employee:** Matthew Abbott 7881 (W2 environment)
- **Issue:** Check 606632852 (9/19/24) shows FL wages, but check 606930207 (9/26/24) does not
- **Validate:** FL state taxable wages generated for W-2 reporting

---

## Known Issues and Bugs

This section documents critical tax calculation bugs discovered during testing and implementation. These issues are actively being investigated and require immediate attention.

---

### 🔴 CPY-4310: FICA Amount Calculated On Shows Zero

**JIRA:** https://castandcrew.atlassian.net/browse/CPY-4310  
**Priority:** CRITICAL - Blocker  
**Status:** Open  
**Reported:** April 6, 2026

**Problem:**
FICA "amount calculated on" showing $0.00 for California resident employee working in Oregon, causing complete failure of FICA and Medicare tax calculations.

**Scenario:**
- Employee Resident State: California (CA)
- Work Location State: Oregon (OR)
- Issue: FICA amount calculated on = $0.00

**Test Data:**
- **CAPS:** Batch #1924088, Timecard Header ID: 12542199
- **PAI:** Batch #1925825, Timecard Header ID: 12548402

**Expected Behavior:**
```
FICA Calculated On = Gross Wages - S125 Deductions ONLY
Example: $10,000 - $300 = $9,700
FICA Tax = $9,700 × 6.2% = $601.40
```

**Actual Behavior:**
```
FICA Calculated On = $0.00 ❌
FICA Tax = $0.00 ❌
Result: No FICA or Medicare taxes withheld
```

**Business Impact:**
- ❌ Federal tax underpayment (IRS compliance violation)
- ❌ Employer liability not calculated
- ❌ W-2 Box 3 & 5 incorrect
- 🔴 BLOCKING: Cannot process payroll

**Root Cause:**
**File:** `SymmetryTaxCalculationServiceImpl.java`, Lines 1661-1698  
**Issue:** Commented-out resident state wage logic causing state residency rules to incorrectly affect FEDERAL taxes (FICA/Medicare)

**Related Rules Violated:**
- **Rule FICA-001:** FICA SHALL be reduced by S125 only
- **Rule SIT-003:** Reciprocity applies to SIT ONLY, NOT federal taxes


---

### 🔴 CPY-4407: FICA Amount Calculated On Shows Zero (Duplicate of CPY-4310)

**JIRA:** https://castandcrew.atlassian.net/browse/CPY-4407  
**Priority:** CRITICAL - Blocker  
**Status:** Open  
**Reported:** April 6, 2026

**Problem:**
Same as CPY-4310 - FICA amount calculated on = $0.00 for CA resident working in Oregon.

**Test Data:**
- **CAPS:** Batch #1924088, Timecard Header ID: 12542199
- **PAI:** Batch #1925825, Timecard Header ID: 12548402

**Note:** This ticket describes the same issue as CPY-4310. Both should be resolved with the same fix.


---

### 🔴 CPY-4408: SIT Amount Calculated On Exceeds Gross Amount

**JIRA:** https://castandcrew.atlassian.net/browse/CPY-4408  
**Priority:** HIGH  
**Status:** Open  
**Reported:** April 6, 2026

**Problem:**
SIT "amount calculated on" is displaying MORE than the gross amount for California resident working in Kentucky.

**Scenario:**
- Employee Resident State: California (CA)
- Work Location State: Kentucky (KY)
- Timecard Gross Amount: $5,000
- Issue: SIT amount calculated on > $5,000 ❌

**Test Data:**
- **Batch:** #1924088 (same batch as CPY-4407)
- **Timecard Header ID:** 12542179

**Expected Behavior:**
```
Maximum SIT Calculated On = Gross Wages = $5,000
With deductions: SIT Calculated On ≤ $5,000

CA SIT: $0 (no work in CA)
KY SIT: ≤ $5,000 (actual work wages)
```

**Actual Behavior:**
```
SIT Calculated On > $5,000 ❌
(Mathematically impossible - cannot exceed gross!)
```

**Business Impact:**
- ❌ Over-taxation - Employee paying tax on wages not earned
- ❌ State compliance issue
- ❌ W-2 state wage reporting incorrect
- 🔴 HIGH: Incorrect tax withholding

**Root Cause:**
**File:** `SymmetryTaxCalculationServiceImpl.java`, Lines 1661-1698  
**Issue:** SAME as CPY-4407 - Resident state wages + work state wages being incorrectly combined/double-counted

**Likely Cause:**
Resident state (CA) wages and work state (KY) wages are being SUMMED together instead of allocated separately, causing total SIT wages to exceed gross.


---

### Relationship Between Bugs

**All three bugs share the SAME root cause:**

**Batch #1924088 has multiple tax calculation failures:**

| Ticket | Timecard ID | Employee Scenario | Issue | Tax Type |
|--------|-------------|-------------------|-------|----------|
| **CPY-4310** | 12542199 | CA → OR | FICA = $0 | Federal (FICA/Medicare) |
| **CPY-4407** | 12542199 | CA → OR | FICA = $0 | Federal (FICA/Medicare) |
| **CPY-4408** | 12542179 | CA → KY | SIT > gross | State (SIT) |

**Common Pattern:**
- All involve CA residents working out of state
- All in Batch #1924088
- All point to same code location (SymmetryTaxCalculationServiceImpl.java lines 1661-1698)

**The Root Cause:**
Commented-out code that handled resident vs non-resident state wage allocation. When disabled:
- **Federal taxes (CPY-4310, CPY-4407):** Getting $0 wages (under-allocated)
- **State taxes (CPY-4408):** Getting >gross wages (over-allocated/double-counted)

**Recommended Fix Strategy:**
Implement COMPREHENSIVE fix that addresses both wage under-allocation (federal) AND over-allocation (state) issues together.


---

### Diagnostic Query for All Bugs

```sql
-- Check for BOTH bugs in Batch #1924088
SELECT 
    tch.TIMECARD_HEADER_ID,
    ps.CHECK_NUMBER,
    ee.FIRST_NAME + ' ' + ee.LAST_NAME AS [Employee],
    res_addr.STATE AS [Resident State],
    (SELECT STRING_AGG(DISTINCT pl.STATE, ', ')
     FROM TC_TIMECARD_GROSS tcg
     JOIN CL_PROJECT_LOCATION pl ON pl.PROJECT_LOCATION_ID = tcg.PROJECT_LOCATION_ID
     WHERE tcg.TIMECARD_HEADER_ID = tch.TIMECARD_HEADER_ID
       AND tcg.IS_DELETED = 0
    ) AS [Work States],
    tch.GROSS_TOTAL,
    tt.TAX_CODE,
    tt.TAX_DESCRIPTION,
    et.CALCULATED_ON AS [Tax Calculated On],
    et.TAX_AMOUNT,
    -- Issue Detection
    CASE 
        WHEN tt.TAX_CODE IN ('00_002', '00_003') AND et.CALCULATED_ON = 0 
        THEN '🔴 CPY-4310/CPY-4407: FICA/MEDICARE ZERO'
        WHEN tt.IS_STATE = 1 AND et.CALCULATED_ON > tch.GROSS_TOTAL 
        THEN '🔴 CPY-4408: SIT EXCEEDS GROSS'
        WHEN et.CALCULATED_ON < 0
        THEN '⚠️ NEGATIVE WAGES'
        ELSE '✓ OK'
    END AS [Issue Status]
FROM TC_TIMECARD_HEADER tch
JOIN PS_PAY_SHEET ps ON ps.PAY_SHEET_ID = tch.PAY_SHEET_ID
JOIN PA_BATCH pb ON pb.BATCH_ID = tch.BATCH_ID
JOIN EO_EOR_EMPLOYEE ee ON ee.EOR_EMPLOYEE_ID = ps.EOR_EMPLOYEE_ID
JOIN EO_EOR_EMPLOYEE_ADDRESS res_addr ON res_addr.EOR_EMPLOYEE_ADDRESS_ID = ps.EOR_EMPLOYEE_ADDRESS_RES_ID
    AND res_addr.IS_DELETED = 0
LEFT JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID AND et.IS_DELETED = 0
LEFT JOIN PR_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE pb.BATCH_ID = 1924088
  AND res_addr.STATE = 'CA'  -- CA residents
ORDER BY tch.TIMECARD_HEADER_ID, tt.TAX_CODE
```

**This query identifies ALL tax calculation issues in the affected batch.**

---

### Fix Status

**Status:** Root cause identified, fix code ready for implementation

**Target Resolution:** Within 48 hours (immediate hotfix)

**Fix Approach:** 
Comprehensive defensive checks in `SymmetryTaxCalculationServiceImpl.java` (line ~1647) to:
1. Detect and correct zero FICA wages (CPY-4310, CPY-4407)
2. Detect and correct SIT wages exceeding gross (CPY-4408)
3. Ensure federal taxes calculate on ALL work locations
4. Ensure state taxes don't exceed gross wages

**Next Actions:**
1. Run diagnostic queries to confirm current state
2. Implement comprehensive defensive checks
3. Test with Batch #1924088 (all affected timecards)
4. Deploy through DEV → TEST → STAGE → PROD
5. Reprocess affected batches

**Estimated Effort:** 3-5 days (combined fix for all three tickets)

---

## Sub-Tickets to be Created

This EPIC should be broken down into the following sub-tickets:

### Priority 0: CRITICAL Bug Fixes (IMMEDIATE)

**0. Critical Tax Calculation Bugs - Batch #1924088**
   - **CPY-4310:** Fix FICA "calculated on" = $0 for CA resident working in Oregon
   - **CPY-4407:** Fix FICA "calculated on" = $0 for CA resident working in Oregon (duplicate)
   - **CPY-4408:** Fix SIT "calculated on" exceeding gross for CA resident working in Kentucky
   - **Root Cause:** Commented-out resident state wage logic (SymmetryTaxCalculationServiceImpl.java lines 1661-1698)
   - **Test Data:** CAPS Batch #1924088, Timecards 12542199 & 12542179
   - **Timeline:** IMMEDIATE (within 48 hours)
   - **Fix Approach:** Comprehensive defensive checks for federal and state tax wage validation
   - **See:** Known Issues and Bugs section above for complete details

### Priority 1: Core Functionality

1. **Subject Wages - Pre-tax Amounts**
   - Pre-tax Insurance, 401K, 403B
   - California Resident working out of State
   - Verify with post-tax amounts (Roth, transit, etc.)

2. **Reciprocity for Multiple States**
   - Implement reciprocity rules
   - Testing with multiple state work locations

3. **Subject Wages - No Income Tax States**
   - Non-taxing states: AK, FL, NV, NH, SD, TN, TX, WA, WY
   - Fix for W-2 reporting issue (post 9/19/24 deployment)
   - Multiple work locations including non-taxing states

4. **Canada Work Location Rules**
   - Employee working only in Canada
   - US Employee working in Canada and US on same timecard
   - Canada resident working in Canada

5. **City/Local Taxes Subject Wages**
   - NYC, San Francisco, CO cities, OR cities
   - Philadelphia, Pittsburgh
   - Michigan cities, Ohio cities, Kentucky cities

6. **FICA/Medicare Capping**
   - Employer and Employee capping
   - Client pooling scenarios

7. **Supplemental Wages (Bonus)**
   - With pre-tax deductions
   - Without pre-tax deductions

8. **Puerto Rico Tax Treatment**
   - PR Resident working in CA
   - PR Resident working in PR
   - US Resident working in PR

**Note:** All tests must be done in both CAPS and PAI systems.

---

## SQL Query for Canada Work Detection

```sql
-- Query to find Canadian residents working in Canada
SELECT ig.Eor_Id, ps.Check_Number, tch.Timecard_Header_Id
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    AND addr.Is_Deleted = 0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id 
    AND ig.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id 
    AND tch.Is_Deleted = 0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id 
    AND pb.Is_Deleted = 0
WHERE addr.Country = 'CA'
    AND ps.Pay_Year = 2025
    AND pb.Batch_Type IN ('crew','extras')
    -- AND ps.Check_Number = 501239958
    -- Employee worked in Canada
    AND EXISTS(
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
            AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id
            AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'CA'
            AND tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
    )
    -- Employee did NOT work outside Canada
    AND NOT EXISTS(
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
            AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id
            AND projloc.Is_Deleted = 0
        WHERE projloc.Country != 'CA'
            AND tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
    )
```

---

## References

- **Original Bug Report:** Ashley Huliganga, Payroll Service Administrator
- **W2 Exception Report:** "State taxable wages does not Equal federal taxable wages"
- **Deployment Date Issue:** 9/19/24 deployment
- **Tax Issues Working Session:** Jane Augustine, Michael (Thursday 22:57, 23:09)
- **Test Batch:** Stage Batch 1678412
- **Test Employee:** Matthew Abbott 7881 (W2 environment)
- **Test Checks:** 606632852 (9/19/24), 606930207 (9/26/24)

---

## Decision Log

### Meeting: Tax Issues Working Session - Thursday

**Decision 1:** Non-taxing states SIT Wages will not be reduced by pre-tax deductions
- **Rationale:** States without income tax still need wage reporting for W-2

**Decision 2:** FICA and Medicare taxes reduced only by Section 125 (S125) pre-tax amounts
- **Rationale:** Federal tax code requires this specific treatment

**Decision 3:** Pennsylvania (PA) SIT does not reduce for BOTH pretax-401K and S125
- **Rationale:** PA state tax law does not recognize pre-tax deductions

**Decision 4:** New Jersey (NJ) SIT reduced only by pretax 401K (and not S125)
- **Rationale:** NJ state tax law treats retirement contributions differently from other pre-tax items

**Decision 5:** Need separate test case for US resident vs PR Resident
- **Rationale:** Puerto Rico has unique tax treatment

---

## Implementation Notes

1. **Symmetry Integration:** All rules must be properly configured in Symmetry tax engine
2. **Configuration Priority:** State-specific rules override general rules
3. **Testing Environment:** Both CAPS and PAI systems must be tested
4. **W-2 Impact:** Critical for year-end reporting accuracy
5. **Historical Data:** May need to correct historical data from 9/19/24 deployment forward

---

## Technical Implementation Overview

### Main Tax Calculation Flow

**Entry Point:** `PreInvoiceAuditServiceImpl.runGtn()` - Lines 924-1127

The GTN (Gross-to-Net) process orchestrates all tax calculations:

#### Key Tax Calculation Methods

1. **Line 953:** `gtnService.calculateGtnDeductions()` 
   - Calculates ALL deductions including pre-tax (401k, S125, HSA)
   - Returns deduction list used by tax calculations
   - Pre-tax deductions reduce taxable wages BEFORE tax calculation

2. **Line 976:** `gtnService.calculatedEorTaxes()` 
   - **Employee (EE) Tax Calculation**
   - Calculates: FIT, SIT, FICA, Medicare, SDI, Local taxes
   - Uses Symmetry Tax Engine (STE)
   - Receives pre-tax deduction list as parameter
   - **This is where state-specific rules must be applied**

3. **Line 981:** `payCalcService.calculateCanadaTaxes()`
   - **Canada Tax Calculation**
   - Handles Canadian federal, provincial, CPP, EI
   - Separate API endpoint from US taxes

4. **Line 986:** `gtnService.calculatedBillingTaxes()`
   - **Employer (ER) Tax Calculation**
   - Calculates: Employer FICA, Medicare, FUTA, SUTA
   - Uses same Symmetry engine with employer tax rules

### Pre-Tax Deduction Flow

```
Step 1: Calculate Gross Wages
   ↓
Step 2: Calculate Pre-Tax Deductions (Line 953)
   - 401k, 403b, S125, HSA
   ↓
Step 3: Pass deductions to Tax Calculation
   ↓
Step 4: Symmetry Tax Engine calculates taxes
   - Gross wages minus applicable pre-tax deductions
   ↓
Step 5: Post-processing for state-specific rules
   - PA adjustment (no pre-tax reduction)
   - NJ adjustment (add back S125)
   - Non-taxing state wage generation
   ↓
Step 6: Save to Database
   - PS_EOR_TAX (employee taxes)
   - TC_TIMECARD_BILLING_TAX (employer taxes)
```

---

## Implementation Requirements by Rule

### FIT-001: Federal Income Tax
**Implementation:** Handled by Symmetry Tax Engine  
**File:** `SymmetryTaxCalculationServiceImpl.java`  
**Method:** `retrieveTaxes()` - Line 1457  
**Status:** ✅ Implemented  
**Tax Code:** `00_001`

Symmetry automatically reduces FIT wages by 401k and S125 deductions passed in the request.

---

### FICA-001: FICA and Medicare
**Implementation:** Handled by Symmetry Tax Engine  
**File:** `SymmetryTaxCalculationServiceImpl.java`  
**Status:** ✅ Implemented  
**Tax Codes:** `00_002` (FICA), `00_003` (Medicare)

Symmetry configuration ensures only S125 deductions reduce FICA/Medicare wages.

---

### SIT-PA: Pennsylvania Custom Logic
**Implementation:** ⚠️ **REQUIRES CUSTOM IMPLEMENTATION**  
**File:** `SymmetryTaxCalculationServiceImpl.java` or `GtnServiceHelper.java`  
**Suggested Method:** `adjustPennsylvaniaTaxes()`  
**Tax Code:** `42_001`

**Required Logic:**
```java
private void adjustPennsylvaniaTaxes(GtnGrossData gtnData) {
    // Find PA SIT tax in calculated list
    // Reset taxable wages to gross wages (reverse pre-tax deductions)
    // Recalculate PA SIT amount = gross wages * PA rate
    // Update tax record
}
```

**Call Location:** After Symmetry calculation in `calculatedEorTaxes()`

---

### SIT-NJ: New Jersey Custom Logic
**Implementation:** ⚠️ **REQUIRES CUSTOM IMPLEMENTATION**  
**File:** `SymmetryTaxCalculationServiceImpl.java` or `GtnServiceHelper.java`  
**Suggested Method:** `adjustNewJerseyTaxes()`  
**Tax Code:** `34_001`

**Required Logic:**
```java
private void adjustNewJerseyTaxes(GtnGrossData gtnData, List<GtnDeductionDto> deductions) {
    // Find NJ SIT tax in calculated list
    // Calculate S125 total from deductions
    // Add back S125 to taxable wages (keep 401k subtracted)
    // Recalculate NJ SIT amount
    // Update tax record
}
```

**Call Location:** After Symmetry calculation in `calculatedEorTaxes()`

---

### SIT-001: Non-Taxing States
**Implementation:** ⚠️ **CRITICAL BUG FIX REQUIRED**  
**File:** `GtnServiceImpl.java` or `SymmetryTaxCalculationServiceImpl.java`  
**Suggested Method:** `generateNonTaxingStateWages()`  
**Affected States:** AK, FL, NV, NH, SD, TN, TX, WA, WY

**Required Logic:**
```java
private void generateNonTaxingStateWages(Long invoiceGroupId, List<WorkLocationDto> workLocations) {
    // For each work location in non-taxing states
    for (WorkLocationDto location : workLocations) {
        if (isNonTaxingState(location.getState())) {
            // Create state wage record
            TaxRecord stateTax = new TaxRecord();
            stateTax.setStateCode(location.getState());
            stateTax.setTaxableWages(location.getGrossWages()); // NO pre-tax reduction
            stateTax.setTaxAmount(0.00); // No tax calculated
            stateTax.setTaxTypeId(getStateTaxTypeId(location.getState()));
            
            // Save for W-2 reporting
            saveTaxRecord(stateTax);
        }
    }
}
```

**Call Location:** After Symmetry calculation in `calculatedEorTaxes()`, before saving results

---

### SIT-003: Reciprocity Implementation
**Implementation:** ⚠️ **VERIFICATION REQUIRED**  
**File:** `SymmetryTaxCalculationServiceImpl.java`  
**Database Table:** `SY_TAX_RECIPROCITY` (if exists)

**Required Verification:**
1. Check if Symmetry handles reciprocity automatically
2. Verify database configuration for reciprocity agreements
3. Test AZ resident working in Oregon scenario
4. Ensure work state shows $0 wages, resident state shows all wages

**Test Required:** AZ resident working in Oregon (Test Case 6)

---

### SIT-CA: California SUTA Rules
**Implementation:** Handled by Symmetry Tax Engine  
**File:** `GtnServiceImpl.java` - `calculatedBillingTaxes()`  
**Status:** ✅ Likely implemented, needs verification  
**Tax Code:** `06_120` (CA SUTA)

**Business Rule:** CA residents require CA SUTA regardless of work location

**Verification Required:**
1. Check if employer SUTA logic identifies resident state
2. Ensure CA SUTA calculated for CA residents working out of state
3. Ensure no other state SUTA calculated for CA residents

---

### CAN-001: Canada Work Location
**Implementation:** Separate API Integration  
**File:** `PayCalcServiceImpl.java` - Lines 79-350  
**Method:** `calculateCanadaTaxes()`  
**Status:** ✅ Implemented  
**Foreign Tax Credit:** Line 1025 - `reduceUSTaxBasedOnCanada()`

**Investigation Required:**
- How do Canada wages impact US state taxable wages?
- Are Canada wages included or excluded from resident state wages?
- Test MI resident working in OH, MI, SD, and Toronto Canada (Test Case 7)

---

## Database Schema

### Employee Tax Storage
**Table:** `PS_EOR_TAX`

**Key Fields:**
- `EOR_TAX_ID` (PK) - Unique identifier
- `PAY_SHEET_ID` (FK) - Link to paysheet/check
- `TAX_TYPE_ID` (FK) - Tax type reference
- `TAX_AMOUNT` - Calculated tax
- `TAXABLE` - Taxable wages (after pre-tax deductions)
- `CALCULATED_ON` - Wages tax calculated on
- `GEO_CODE` - Geographic location
- `IS_SUPPLEMENTAL` - Bonus/supplemental flag

### Employer Tax Storage
**Table:** `TC_TIMECARD_BILLING_TAX`

**Key Fields:**
- `TIMECARD_BILLING_TAX_ID` (PK)
- `TIMECARD_HEADER_ID` (FK) - Link to timecard
- `TAX_TYPE_ID` (FK) - Tax type reference
- `AMOUNT` - Calculated employer tax
- `TAXABLE` - Taxable wages
- `CALCULATED_ON` - Wages calculated on
- `TAX_RATE` - Tax rate/percentage

### Tax Type Reference
**Table:** `PR_TAX_TYPE`

**Key Fields:**
- `TAX_TYPE_ID` (PK)
- `TAX_CODE` - Symmetry tax code (e.g., "00_001", "06_001")
- `TAX_DESCRIPTION` - Human readable description
- `STATE` - State abbreviation
- `TAX_AUTHORITY` - "EE" (employee) or "ER" (employer)

---

## Validation Query for UAT

This query provides the required data for Tax Department UAT approval:

```sql
-- Employee Tax Validation Query
SELECT 
    ig.INVOICE_GROUP_ID,
    ig.INVOICE_NUMBER,
    ps.CHECK_NUMBER,
    ee.FIRST_NAME + ' ' + ee.LAST_NAME AS [Employee Name],
    res_addr.STATE AS [Resident State],
    tt.TAX_CODE,
    tt.TAX_DESCRIPTION,
    tt.STATE AS [Tax State],
    tt.TAX_AUTHORITY AS [EE/ER],
    et.TAXABLE AS [Taxable Wages],
    et.CALCULATED_ON AS [Calculated On Amount],
    et.TAX_AMOUNT AS [Tax Amount],
    et.IS_SUPPLEMENTAL,
    et.GEO_CODE,
    -- Show deductions for context
    (SELECT SUM(d.AMOUNT) 
     FROM TC_TIMECARD_DEDUCTION d
     JOIN SY_DEDUCTION_CLASS dc ON dc.DEDUCTION_CLASS_ID = d.DEDUCTION_CLASS_ID
     WHERE d.TIMECARD_HEADER_ID IN (
         SELECT TIMECARD_HEADER_ID 
         FROM TC_TIMECARD_HEADER 
         WHERE PAY_SHEET_ID = ps.PAY_SHEET_ID
     )
     AND dc.CLASS_NAME IN ('401K', '403B')
     AND d.IS_DELETED = 0
    ) AS [401k Deductions],
    (SELECT SUM(d.AMOUNT) 
     FROM TC_TIMECARD_DEDUCTION d
     JOIN SY_DEDUCTION_CLASS dc ON dc.DEDUCTION_CLASS_ID = d.DEDUCTION_CLASS_ID
     WHERE d.TIMECARD_HEADER_ID IN (
         SELECT TIMECARD_HEADER_ID 
         FROM TC_TIMECARD_HEADER 
         WHERE PAY_SHEET_ID = ps.PAY_SHEET_ID
     )
     AND dc.CLASS_NAME = 'S125'
     AND d.IS_DELETED = 0
    ) AS [S125 Deductions]
FROM PR_INVOICE_GROUP ig
JOIN PS_PAY_SHEET ps ON ps.INVOICE_GROUP_ID = ig.INVOICE_GROUP_ID
JOIN EO_EOR_EMPLOYEE ee ON ee.EOR_EMPLOYEE_ID = ps.EOR_EMPLOYEE_ID
JOIN EO_EOR_EMPLOYEE_ADDRESS res_addr ON res_addr.EOR_EMPLOYEE_ADDRESS_ID = ps.EOR_EMPLOYEE_ADDRESS_RES_ID
    AND res_addr.IS_DELETED = 0
JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID 
    AND et.IS_DELETED = 0
JOIN PR_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE ig.INVOICE_GROUP_ID = @InvoiceGroupId
ORDER BY ps.CHECK_NUMBER, tt.TAX_CODE
```

### Expected Results Validation

For each test case, verify:

1. **Federal Income Tax (00_001):**
   - Taxable Wages = Gross - 401k - S125

2. **FICA (00_002):**
   - Taxable Wages = Gross - S125 (NOT reduced by 401k)

3. **Medicare (00_003):**
   - Taxable Wages = Gross - S125 (NOT reduced by 401k)

4. **Default State SIT:**
   - Taxable Wages = Gross - 401k - S125

5. **Pennsylvania SIT (42_001):**
   - Taxable Wages = Gross (NO reduction)

6. **New Jersey SIT (34_001):**
   - Taxable Wages = Gross - 401k (S125 NOT subtracted)

7. **Non-Taxing States:**
   - Taxable Wages = Gross (NO reduction)
   - Tax Amount = $0.00
   - Record MUST exist for W-2 reporting

---

## Implementation Checklist

### Phase 1: Analysis
- [ ] Review all specification rules
- [ ] Review implementation code files
- [ ] Identify gaps between specification and implementation
- [ ] Document required changes

### Phase 2: Critical Bug Fix (Priority 1)
- [ ] Implement `generateNonTaxingStateWages()` method
- [ ] Test with FL resident in FL (Matthew Abbott case)
- [ ] Test with CA resident in NV (Stage Batch 1678412)
- [ ] Verify W-2 data generation

### Phase 3: State-Specific Rules (Priority 2)
- [ ] Implement `adjustPennsylvaniaTaxes()` method
- [ ] Implement `adjustNewJerseyTaxes()` method
- [ ] Test with PA resident in Pittsburgh (Test Case 5)
- [ ] Test with NJ resident in NJ

### Phase 4: Multi-State Scenarios (Priority 3)
- [ ] Verify reciprocity implementation
- [ ] Test AZ resident in Oregon (Test Case 6)
- [ ] Test multi-state timecards (Test Cases 7-10)
- [ ] Verify Canada work location handling (Test Case 7)

### Phase 5: Additional Validations
- [ ] Test supplemental wages with pre-tax deductions
- [ ] Validate FICA/Medicare capping
- [ ] Test city/local taxes
- [ ] Validate Puerto Rico scenarios

### Phase 6: UAT Preparation
- [ ] Create test employees per naming convention
- [ ] Execute all 12 test cases
- [ ] Generate UAT validation query results
- [ ] Document results for Tax Department review

---

## Performance Considerations

### Tax Calculation Performance
- Tax calculation is the most time-intensive part of GTN process
- Symmetry API calls can be slow for large invoice groups
- Transaction timeout set to 2400 seconds (40 minutes)

### Optimization Opportunities
1. **Batch Processing:** Group Symmetry API calls where possible
2. **Parallel Processing:** Consider parallel calculation for independent timecards
3. **Caching:** Cache tax configuration and rates
4. **Database Indexing:** Ensure proper indexes on tax lookup tables

### Monitoring
- API logging via `commonDao.saveAPILog()` in `UTIL_API_LOG` table
- Invoice logging via `gtnService.saveInvoiceLog()` in `PR_INVOICE_LOG` table
- Monitor Symmetry API response times
- Track GTN process duration per invoice group

---

## Error Handling

### Tax Calculation Errors
**Return Pattern:** Boolean success/failure from tax calculation methods

**Error Flow:**
```java
if (!gtnService.calculatedEorTaxes(...)) {
    return "ERRORED"; // Invoice group marked as errored
}
```

### Common Error Scenarios
1. **Missing Tax Configuration**
   - Tax type not found in `PR_TAX_TYPE`
   - State/local tax not configured
   
2. **Symmetry Engine Errors**
   - API timeout or unavailable
   - Invalid data sent to Symmetry
   
3. **Pre-Tax Deduction Errors**
   - Deduction exceeds gross wages
   - Missing deduction configuration
   
4. **State-Specific Rule Errors**
   - PA/NJ custom logic not applied
   - Non-taxing state wages not generated
   - Reciprocity not handled correctly

### Error Recovery
- Invoice group can be re-run after fixing issues
- Previous tax calculations are deleted before recalculation (Line 940)
- User notified via email in automated mode

---

---

## Tax Code Reference

### Common Tax Type Codes

| Tax Code | Description | Authority | Table |
|----------|-------------|-----------|-------|
| `00_001` | Federal Income Tax (FIT) | Employee (EE) | PS_EOR_TAX |
| `00_002` | Social Security (FICA) | Employee (EE) | PS_EOR_TAX |
| `00_003` | Medicare | Employee (EE) | PS_EOR_TAX |
| `00_006` | Additional Medicare (0.9%) | Employee (EE) | PS_EOR_TAX |
| `00_011` | Employer FICA | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `00_012` | Employer Medicare | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `00_040` | FUTA | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `06_001` | California SIT | Employee (EE) | PS_EOR_TAX |
| `06_011` | California SDI | Employee (EE) | PS_EOR_TAX |
| `06_110` | California ETT | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `06_120` | California SUI/SUTA | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `36_001` | New York SIT | Employee (EE) | PS_EOR_TAX |
| `36_101` | New York SUTA | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `42_001` | **Pennsylvania SIT** | Employee (EE) | PS_EOR_TAX |
| `42_101` | Pennsylvania UC | Employer (ER) | TC_TIMECARD_BILLING_TAX |
| `34_001` | **New Jersey SIT** | Employee (EE) | PS_EOR_TAX |
| `34_011` | New Jersey SDI/TDI | Employee (EE) | PS_EOR_TAX |
| `34_012` | New Jersey FLI | Employee (EE) | PS_EOR_TAX |
| `34_101` | New Jersey SUTA | Employer (ER) | TC_TIMECARD_BILLING_TAX |

**Note:** Tax codes follow Symmetry convention: `[State FIPS]_[Tax ID]`
- `00_xxx` = Federal taxes
- State FIPS: `06` = CA, `36` = NY, `42` = PA, `34` = NJ, etc.
- IDs < 100 = Employee taxes, IDs >= 100 = Employer taxes

---

## Pre-Tax Deduction Impact Matrix

| Tax Type | 401k/403b Reduces | S125 Reduces | HSA Reduces | Implementation Status |
|----------|-------------------|--------------|-------------|----------------------|
| **Federal Income Tax (FIT)** | ✅ Yes | ✅ Yes | ✅ Yes | ✅ Symmetry |
| **FICA (Social Security)** | ❌ No | ✅ Yes | ❌ No | ✅ Symmetry |
| **Medicare** | ❌ No | ✅ Yes | ❌ No | ✅ Symmetry |
| **FUTA (Employer)** | ❌ No | ✅ Yes | ❌ No | ✅ Symmetry |
| **Default State SIT** | ✅ Yes | ✅ Yes | ✅ Yes | ✅ Symmetry |
| **Pennsylvania SIT (42_001)** | ❌ No | ❌ No | ❌ No | ⚠️ **Custom Logic Required** |
| **New Jersey SIT (34_001)** | ✅ Yes | ❌ No | ✅ Yes | ⚠️ **Custom Logic Required** |
| **Non-Taxing States (9 states)** | ❌ No | ❌ No | ❌ No | ⚠️ **Bug Fix Required** |
| **SUTA (Employer)** | ❌ No | ✅ Yes | ❌ No | ✅ Symmetry |

---

## Related Documentation

### Implementation Details
- [tax-calculation-implementation.md](./tax-calculation-implementation.md) - Complete technical implementation documentation
  - Entry points and call hierarchy
  - Method-by-method breakdown
  - Symmetry Tax Engine integration
  - Database schema details
  - Performance considerations

### Additional Specifications
- `specs/canada-year-end/` - Canada tax year-end documentation
- Database schema documentation
- Symmetry Tax Engine configuration guides

---

## Document Version
- **Version:** 2.0
- **Date:** April 6, 2026
- **Author:** Development Team
- **Status:** Active Specification - Enhanced with Implementation Details

**Change Log:**
- **v2.0 (Apr 6, 2026):** Added comprehensive implementation details, technical specifications, database schema, validation queries, and implementation checklist
- **v1.0 (Mar 16, 2026):** Initial specification document

---

## Approval Status
- [ ] Tax Department Review
- [ ] Engineering Review  
- [ ] QA Review
- [ ] Business Stakeholder Approval

**Next Steps:**
1. Engineering team to review implementation requirements
2. Create sub-tickets per implementation checklist
3. Prioritize non-taxing states bug fix (W-2 critical)
4. Schedule UAT with Tax Department

