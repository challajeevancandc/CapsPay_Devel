# Tax Wages Pre-Tax Deductions - Documentation Index

## Epic Ticket #02591123
**Root Cause:** Update Symmetry Implementation for Employee taxes for State Income Taxable Wages (Federal vs State Income taxes wages issue)

---

## Documentation Overview

This documentation package provides complete specifications and implementation details for correctly calculating tax wages with pre-tax deductions across different states and jurisdictions.

---

## Documents in This Package

### 1. [tax-wages-pre-tax-deductions.md](./tax-wages-pre-tax-deductions.md)
**Type:** Business Requirements & Test Specification WITH Implementation Details  
**Purpose:** Defines business rules AND technical implementation requirements for pre-tax deductions impact on taxable wages

**Contents:**
- Federal Income Tax (FIT) rules with implementation details
- FICA and Medicare wage calculation rules with database schema
- State Income Tax (SIT) rules for all states with custom logic requirements
- Special state rules (PA, NJ, CA) with code implementation guidance
- Non-taxing states handling with bug fix requirements
- Puerto Rico tax rules
- Canada work location rules with API integration details
- City/Local tax rules
- **Technical Implementation Overview** - Tax calculation flow and methods
- **Implementation Requirements by Rule** - Specific code requirements for each rule
- **Database Schema** - Complete table structures for tax storage
- **UAT Validation Query** - SQL query for Tax Department approval
- **Implementation Checklist** - Phased approach with priorities
- **Performance Considerations** - Optimization and monitoring
- **Error Handling** - Common scenarios and recovery
- Comprehensive test cases (12 scenarios)
- Sub-ticket breakdown (8 tickets)

**Key Rules:**
- **Rule FIT-001:** FIT reduced by both 401k and S125 (Symmetry implementation ✅)
- **Rule FICA-001:** FICA/Medicare reduced by S125 only (Symmetry implementation ✅)
- **Rule SIT-PA:** Pennsylvania SIT NOT reduced by ANY pre-tax deductions ⚠️ **Custom logic required**
- **Rule SIT-NJ:** New Jersey SIT reduced by 401k only (NOT S125) ⚠️ **Custom logic required**
- **Rule SIT-001:** Non-taxing states must generate state taxable wages for W-2 ⚠️ **Critical bug fix required**

**Implementation Status:**
- ✅ Federal taxes (FIT, FICA, Medicare) - Symmetry handled
- ✅ Default state SIT - Symmetry handled
- ⚠️ Pennsylvania SIT - Custom post-processing needed
- ⚠️ New Jersey SIT - Custom post-processing needed
- ⚠️ Non-taxing states - Wage generation logic missing
- ❓ Reciprocity - Verification needed
- ❓ Canada work impact - Investigation required

---

### 2. [tax-calculation-implementation.md](./tax-calculation-implementation.md)
**Type:** Technical Implementation Documentation  
**Purpose:** Documents the actual Java code implementation of tax calculations

**Contents:**
- Tax calculation flow in `PreInvoiceAuditServiceImpl`
- `runGtn()` method - main tax calculation orchestrator
- Three key tax calculation methods:
  1. `gtnService.calculatedEorTaxes()` - Employee taxes
  2. `payCalcService.calculateCanadaTaxes()` - Canada taxes
  3. `gtnService.calculatedBillingTaxes()` - Employer taxes
- Symmetry Tax Engine integration
- Pre-tax deduction calculation details
- Database schema for tax storage
- Implementation gaps and required changes
- Performance considerations

**Key Implementation Details:**
- Entry point: `PreInvoiceAuditServiceImpl.runGtn()` at line 924
- Employee tax calculation: Line 976
- Canada tax calculation: Line 981
- Employer tax calculation: Line 986
- Pre-tax deductions calculated at Line 953
- Fringe recalculation for 401k at Lines 959-972

---

### 3. [TAX-CALCULATION-FLOW.md](./TAX-CALCULATION-FLOW.md) 🆕
**Type:** Visual Flow Diagrams  
**Purpose:** ASCII diagrams showing tax calculation process flows

**Contents:**
- High-level GTN process flow diagram
- Employee tax calculation detail flow
- Employer tax calculation detail flow
- Pre-tax deduction impact visualization
- State-specific logic flows (PA, NJ, non-taxing states)
- Canada tax calculation flow
- Database interaction diagrams
- Error handling flow
- Performance optimization opportunities
- Testing validation flow
- Method call hierarchy tree

**Visual Guides for:**
- Default state tax calculation with examples
- Pennsylvania custom logic flow
- New Jersey custom logic flow
- Non-taxing states wage generation
- Multi-jurisdiction scenarios

**Use Cases:**
- Onboarding new developers
- Debugging tax calculation issues
- Understanding data flow through system
- Explaining process to non-technical stakeholders

---

### 4. [INTEGRATION-SUMMARY.md](./INTEGRATION-SUMMARY.md) 🆕
**Type:** Project Documentation  
**Purpose:** Documents what was integrated from implementation to specification

**Contents:**
- Summary of enhancements made to each document
- Key improvements for each stakeholder group
- Critical findings documented
- Implementation priority by phase
- Files modified with before/after line counts
- Usage guidelines by role
- Next actions with timeline
- Success criteria
- Risk mitigation strategies
- Approval sign-off checkboxes

**Audience:**
- Project managers tracking progress
- Team leads reviewing integration completeness
- Stakeholders understanding documentation scope

---


## Quick Reference: Pre-Tax Deduction Rules

### Summary Table

| Tax Type | 401k Reduces? | S125 Reduces? | Implementation Status | Tax Code |
|----------|---------------|---------------|----------------------|----------|
| **Federal Income Tax (FIT)** | ✓ Yes | ✓ Yes | ✅ Symmetry | `00_001` |
| **FICA (Social Security)** | ✗ No | ✓ Yes | ✅ Symmetry | `00_002` |
| **Medicare** | ✗ No | ✓ Yes | ✅ Symmetry | `00_003` |
| **Default State SIT** | ✓ Yes | ✓ Yes | ✅ Symmetry | Varies |
| **Pennsylvania SIT** | ✗ No | ✗ No | ⚠️ **Custom Logic Required** | `42_001` |
| **New Jersey SIT** | ✓ Yes | ✗ No | ⚠️ **Custom Logic Required** | `34_001` |
| **Non-Taxing States** | ✗ No | ✗ No | ⚠️ **Bug Fix Required** | Varies |
| **Employer FICA/Medicare** | ✗ No | ✓ Yes | ✅ Symmetry | `00_011`, `00_012` |
| **SUTA (State Unemployment)** | Varies | Varies | ✅ Symmetry | Varies |

**Implementation Files:**
- Main Orchestration: `PreInvoiceAuditServiceImpl.java` (Line 924: `runGtn()`)
- Employee Taxes: `GtnServiceImpl.calculatedEorTaxes()` (called Line 976)
- Employer Taxes: `GtnServiceImpl.calculatedBillingTaxes()` (called Line 986)
- Symmetry Integration: `SymmetryTaxCalculationServiceImpl.java`
- Pre-tax Deductions: `GtnServiceImpl.calculateGtnDeductions()` (called Line 953)

---

## Critical Business Issue

### Non-Taxing States Wage Reporting

**Issue Reported:** After 9/19/24 deployment, work done in non-taxing states (AK, FL, NV, NH, SD, TN, TX, WA, WY) is not generating State Taxable wages.

**Impact:** W-2 reporting failure for employees working in non-taxing states

**Root Cause:** Tax calculation logic fails to generate state wage records when state has no income tax.

**Test Cases:**
- **Test Batch:** Stage Batch 1678412 - CA resident working in NV
- **Test Employee:** Matthew Abbott 7881 - FL resident working in FL
  - Check 606632852 (9/19/24) - Shows FL wages ✓
  - Check 606930207 (9/26/24) - Missing FL wages ✗

**Required Fix:**
1. Implement `generateNonTaxingStateWages()` method
2. State taxable wages for non-taxing states = gross wages (no pre-tax reduction)
3. Tax amount = $0 for non-taxing states
4. Wages must be stored in `PS_EOR_TAX` table for W-2 reporting

**Implementation Location:**
- **File:** `GtnServiceImpl.java` or `SymmetryTaxCalculationServiceImpl.java`
- **Call Point:** After Symmetry calculation in `calculatedEorTaxes()` (Line 976)
- **Method:** Add post-processing to generate wage records for non-taxing states

**Pseudo-code:**
```java
// After Symmetry calculates employee taxes
List<String> nonTaxingStates = Arrays.asList("AK", "FL", "NV", "NH", "SD", "TN", "TX", "WA", "WY");
for (WorkLocationDto workLocation : employeeWorkLocations) {
    if (nonTaxingStates.contains(workLocation.getState())) {
        // Create state tax record with $0 tax but full wages
        createStateTaxRecord(
            paySheetId,
            workLocation.getState(),
            workLocation.getGrossWages(), // Full gross, no pre-tax reduction
            0.00 // No tax amount
        );
    }
}
```

---

## Test Employee Naming Convention

**Rule TEST-001:** Create test employees with first/last name indicating resident state

**Examples:**
- `CARES Employee` - California resident
- `NYRES Employee` - New York resident
- `PARES Employee` - Pennsylvania resident
- `NJRES Employee` - New Jersey resident
- `AZRES Employee` - Arizona resident
- `FLRES Employee` - Florida resident
- `TXRES Employee` - Texas resident

**Purpose:** Makes it easier to identify test employees in invoice and liability reports

---

## UAT Data Validation Query

**Rule TEST-002:** For UAT approval with Tax Department, provide SQL query showing:
- Taxable Wages
- Calculated On Amount Wages
- Tax Amount
- Per Invoice, Employee, and Tax

### Sample Query

```sql
SELECT 
    ig.INVOICE_GROUP_ID,
    ig.INVOICE_NUMBER,
    ps.CHECK_NUMBER,
    ee.FIRST_NAME + ' ' + ee.LAST_NAME AS [Employee Name],
    ee.RESIDENT_STATE,
    tt.TAX_CODE,
    tt.TAX_DESCRIPTION,
    tt.STATE AS [Tax State],
    et.TAXABLE AS [Taxable Wages],
    et.CALCULATED_ON AS [Calculated On Amount],
    et.TAX_AMOUNT AS [Tax Amount],
    et.IS_SUPPLEMENTAL
FROM PR_INVOICE_GROUP ig
JOIN PS_PAY_SHEET ps ON ps.INVOICE_GROUP_ID = ig.INVOICE_GROUP_ID
JOIN EO_EOR_EMPLOYEE ee ON ee.EOR_EMPLOYEE_ID = ps.EOR_EMPLOYEE_ID
JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID AND et.IS_DELETED = 0
JOIN SY_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE ig.INVOICE_GROUP_ID = @InvoiceGroupId
ORDER BY ps.CHECK_NUMBER, tt.TAX_CODE
```

---

## Sub-Tickets to Create

This EPIC should be broken down into the following implementation tickets:


### 1. Subject Wages - Pre-tax Amounts
**Scope:** 
- Implement Pennsylvania SIT rules (no pre-tax reduction)
- Implement New Jersey SIT rules (401k only, not S125)
- Validate FIT, FICA, Medicare calculations
- Test with post-tax amounts (Roth, transit)

**Implementation:**
- **File:** `SymmetryTaxCalculationServiceImpl.java` or `GtnServiceHelper.java`
- **Method:** `adjustPennsylvaniaTaxes()` - Reset PA SIT wages to gross
- **Method:** `adjustNewJerseyTaxes()` - Add back S125 to NJ SIT wages
- **Call Point:** After Symmetry calculation, before saving to database

**Test Cases:**
- PA Resident working in Pittsburgh (Test Case 5)
- NJ Resident working in NJ
- CA Resident working out of State with 401k and S125 (Test Cases 1-3)

**Database Validation:**
- Query `PS_EOR_TAX` for tax code `42_001` (PA SIT)
  - Verify: `TAXABLE` = Gross wages (no deductions)
- Query `PS_EOR_TAX` for tax code `34_001` (NJ SIT)  
  - Verify: `TAXABLE` = Gross - 401k only (S125 not subtracted)

---

### 2. Non-Taxing States Fix
**Scope:**
- Fix bug causing missing state taxable wages for non-taxing states
- Implement wage generation for AK, FL, NV, NH, SD, TN, TX, WA, WY
- Ensure W-2 reporting compatibility

**Implementation:**
- **File:** `GtnServiceImpl.java` or `SymmetryTaxCalculationServiceImpl.java`
- **Method:** `generateNonTaxingStateWages(Long invoiceGroupId, List<WorkLocationDto> workLocations)`
- **Logic:** 
  1. Identify all work locations in non-taxing states
  2. For each location, create `PS_EOR_TAX` record
  3. Set `TAXABLE` = gross wages (no pre-tax reduction)
  4. Set `TAX_AMOUNT` = 0.00
  5. Use appropriate state tax type ID
- **Call Point:** In `calculatedEorTaxes()` after Symmetry processing

**Test Cases:**
- CA Resident working in NV (Stage Batch 1678412)
- FL Resident working in FL (Matthew Abbott 7881)
- TX Resident working in multiple states including TX (Test Case 8)

**Priority:** **HIGH** - Required for W-2 reporting

**Validation Query:**
```sql
-- Verify non-taxing state wages generated
SELECT ps.CHECK_NUMBER, tt.STATE, et.TAXABLE, et.TAX_AMOUNT
FROM PS_PAY_SHEET ps
JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID
JOIN SY_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE ps.INVOICE_GROUP_ID = @InvoiceGroupId
  AND tt.STATE IN ('AK','FL','NV','NH','SD','TN','TX','WA','WY')
  AND tt.IS_STATE = 1
  AND et.IS_DELETED = 0
-- Expected: Wages = gross, Tax Amount = 0
```

---

### 3. Reciprocity for Multiple States
**Scope:**
- Implement or verify reciprocity logic
- Test with multiple state work locations
- Ensure resident state receives all wages when reciprocity exists

**Implementation:**
- **Verification Required:** Check if Symmetry Tax Engine handles reciprocity automatically
- **Database Check:** Look for `SY_TAX_RECIPROCITY` or similar configuration table
- **Logic:** When reciprocity exists between work state and resident state:
  1. All wages assigned to resident state
  2. Work state receives $0 taxable wages
  3. No tax calculated for work state

**Reciprocity Pairs to Validate:**
- Arizona ↔ Oregon (Test Case 6)
- Kentucky ↔ Illinois, Indiana, Michigan, Ohio, Virginia, West Virginia, Wisconsin
- Maryland ↔ District of Columbia, Pennsylvania, Virginia, West Virginia
- And others per state agreements

**Test Cases:**
- AZ Resident working in Oregon (Test Case 6)
- Multi-state scenarios with reciprocity agreements

**Validation:**
```sql
-- Check reciprocity handling
SELECT 
    ps.CHECK_NUMBER,
    res_addr.STATE AS [Resident State],
    tt.STATE AS [Tax State],
    et.TAXABLE,
    et.TAX_AMOUNT
FROM PS_PAY_SHEET ps
JOIN EO_EOR_EMPLOYEE_ADDRESS res_addr ON res_addr.EOR_EMPLOYEE_ADDRESS_ID = ps.EOR_EMPLOYEE_ADDRESS_RES_ID
JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID
JOIN SY_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE ps.INVOICE_GROUP_ID = @InvoiceGroupId
  AND tt.IS_STATE = 1
ORDER BY ps.CHECK_NUMBER
-- Verify work state with reciprocity shows $0 wages
```

---

### 4. Canada Work Location Rules
**Scope:**
- Clarify Canada work impact on US resident state wages
- Test multi-jurisdiction scenarios (US + Canada on same timecard)

**Implementation:**
- **File:** `PayCalcServiceImpl.java` - Lines 79-350
- **Method:** `calculateCanadaTaxes(Long invoiceGroupId, Integer updateUser)`
- **Foreign Tax Credit:** `PayCalcServiceImpl.reduceUSTaxBasedOnCanada()` (called Line 1025)

**Investigation Required:**
1. How do Canada work location wages impact employee's resident state taxable wages?
2. Are Canada wages included or excluded from US state SIT calculations?
3. How are multi-jurisdiction timecards handled (US + Canada on same timecard)?

**Test Cases:**
- MI resident working in OH, MI, SD, and Toronto Canada on 1 timecard (Test Case 7)
- US Employee working in Canada and US on same timecard
- Canada resident working only in Canada

**Reference:** Jesse Sandler case - Employee lived in Michigan and worked in both US and Canada (Ontario) on 1 timecard

**Related Documentation:** See `specs/canada-year-end/` for detailed Canada tax specifications

**SQL Query for Canada Work Detection:**
```sql
-- Find Canadian work scenarios
SELECT 
    ps.CHECK_NUMBER,
    res_addr.STATE AS [Resident State],
    res_addr.COUNTRY AS [Resident Country],
    STRING_AGG(DISTINCT projloc.COUNTRY, ',') AS [Work Countries],
    STRING_AGG(DISTINCT projloc.STATE, ',') AS [Work States]
FROM PS_PAY_SHEET ps
JOIN EO_EOR_EMPLOYEE_ADDRESS res_addr ON res_addr.EOR_EMPLOYEE_ADDRESS_ID = ps.EOR_EMPLOYEE_ADDRESS_RES_ID
JOIN TC_TIMECARD_HEADER tch ON tch.PAY_SHEET_ID = ps.PAY_SHEET_ID AND tch.IS_DELETED = 0
JOIN TC_TIMECARD_GROSS tcg ON tcg.TIMECARD_HEADER_ID = tch.TIMECARD_HEADER_ID AND tcg.IS_DELETED = 0
JOIN CL_PROJECT_LOCATION projloc ON projloc.PROJECT_LOCATION_ID = tcg.PROJECT_LOCATION_ID
WHERE ps.INVOICE_GROUP_ID = @InvoiceGroupId
GROUP BY ps.CHECK_NUMBER, res_addr.STATE, res_addr.COUNTRY
HAVING STRING_AGG(DISTINCT projloc.COUNTRY, ',') LIKE '%CA%'
```

---

### 5. City/Local Taxes Subject Wages
**Scope:**
- Validate city/local tax calculations
- Verify pre-tax deduction impact on local taxes
- Test major cities

**Test Cases:**
- NYC, San Francisco, CO cities, OR cities
- Philadelphia, Pittsburgh
- Michigan cities, Ohio cities, Kentucky cities

---

### 6. Multiple Work Locations
**Scope:**
- Test employees working in multiple states on single timecard
- Validate wage allocation to each work location state
- Ensure state-specific pre-tax rules apply correctly

**Test Cases:**
- TX Resident working in CA, TX, PA, New York
- Maryland Resident working in MD, DC, VA, WV
- Virginia Resident working in MD, DC, KY, WV

---

### 7. FICA/Medicare Capping
**Scope:**
- Validate FICA wage base cap ($168,600 for 2024)
- Test employer and employee FICA/Medicare capping
- Verify client pooling scenarios

**Test Cases:**
- Employee reaching FICA cap
- Employer FICA cap validation
- Client pooling scenarios

---

### 8. Supplemental Wages (Bonus)
**Scope:**
- Test bonus wage tax calculations
- Validate with and without pre-tax deductions

**Test Cases:**
- Bonus with pre-tax 401k and S125
- Bonus without pre-tax deductions

---

### 9. Puerto Rico Tax Treatment
**Scope:**
- Implement PR-specific tax rules
- Test PR resident vs US resident scenarios

**Test Cases:**
- PR Resident working in PR
- PR Resident working in CA
- US Resident working in PR

**Note:** Requires separate test case for US resident vs PR Resident

---

## Implementation Priority


### Priority 1: Critical - W-2 Impact
1. **Non-Taxing States Fix** (Ticket #2)
   - Required for year-end W-2 reporting
   - Affects employees in 9 states
   - **Estimated Effort:** 24-32 hours

### Priority 2: High - State-Specific Rules
2. **Pennsylvania SIT Implementation** (Part of Ticket #1)
   - Many employees affected
   - State audit compliance

3. **New Jersey SIT Implementation** (Part of Ticket #1)
   - State audit compliance

### Priority 3: Medium - Multi-State Scenarios
4. **Reciprocity Implementation** (Ticket #3)
5. **Multiple Work Locations** (Ticket #6)
6. **Canada Work Location Rules** (Ticket #4)

### Priority 4: Standard - Validation & Edge Cases
7. **City/Local Taxes** (Ticket #5)
8. **FICA/Medicare Capping** (Ticket #7)
9. **Supplemental Wages** (Ticket #8)
10. **Puerto Rico** (Ticket #9)

---

## Development Workflow

### Phase 1: Analysis & Design
1. Review specification documents
2. Identify implementation gaps
3. Design custom logic for PA and NJ
4. Design non-taxing state wage generation
5. Create detailed technical design document

### Phase 2: Implementation
1. Implement non-taxing state fix (Priority 1)
2. Implement PA SIT custom logic
3. Implement NJ SIT custom logic
4. Implement reciprocity logic (if not exists)
5. Implement Canada work location clarifications

### Phase 3: Testing
1. Create test employees per naming convention
2. Execute all 12 comprehensive test cases
3. Generate UAT data query results
4. Tax department review
5. Fix identified issues

### Phase 4: UAT & Approval
1. Tax department approval
2. Engineering review
3. QA sign-off
4. Business stakeholder approval

### Phase 5: Deployment
1. Deploy to TEST environment
2. Run regression tests
3. Deploy to STAGE environment
4. Final UAT in STAGE
5. Deploy to PRODUCTION
6. Post-deployment validation

---

## Testing Environments

### TEST Environment
- Initial development testing
- Unit test execution
- Integration test execution

### STAGE Environment
- UAT testing
- Tax department review
- Pre-production validation
- **Test Batch:** 1678412 (CA resident working in NV)

### W2 Environment
- Year-end W-2 testing
- Historical data validation
- **Test Employee:** Matthew Abbott 7881

### PRODUCTION
- Final deployment
- Monitoring and validation
- Issue tracking

---

## Key Stakeholders

### Business
- **Jane Augustine** - Tax Issues Working Session lead
- **Michael** - Tax Issues Working Session participant
- **Ashley Huliganga** - Payroll Service Administrator (reported original issue)
- **Jesse Sandler** - Canada work location test case reference

### Development Team
- **Ravi Teja Kumar Reddy Gowreddy** - Developer
- **Sampath Kumar Asealu** - Developer
- **Srinivas Marumoju** - Developer
- **Mahender** - Developer (SQL query support)

### Testing
- Tax Department - UAT approval
- QA Team - Test execution
- Business Stakeholders - Final approval

---

## References

### External Documentation
- Symmetry Tax Engine documentation
- IRS Publication 15 (Employer's Tax Guide)
- State tax authority websites
- Canada Revenue Agency (CRA) documentation

### Internal Documentation
- `specs/canada-year-end/` - Canada tax specifications
- Database schema documentation
- Symmetry integration guides

### Related Tickets
- Original Bug Report - W2 Exception Report: "State taxable wages does not Equal federal taxable wages"
- Deployment causing issue: 9/19/24 deployment

---

## Contact Information

For questions or clarifications:
- **Tax Department:** Tax Issues Working Session team
- **Development Team:** Ravi, Sampath, Srinivas
- **Payroll Operations:** Ashley Huliganga

---

## Document Maintenance

### Review Schedule
- Review after each sub-ticket completion
- Update with new findings or rule changes
- Quarterly review for state tax law changes

### Version Control
All documents maintained in repository:
- `specs/taxes/tax-wages-pre-tax-deductions.md`
- `specs/taxes/tax-calculation-implementation.md`
- `specs/taxes/README.md` (this file)

---

## Conclusion

This documentation package provides complete specifications and implementation details for correctly calculating tax wages with pre-tax deductions. 

### Implementation Summary

**✅ Working (Symmetry-handled):**
- Federal Income Tax (FIT) with 401k and S125 reduction
- FICA/Medicare with S125 reduction only
- Default state SIT with 401k and S125 reduction
- Employer taxes (FICA, Medicare, FUTA, SUTA)
- Canada tax calculation with foreign tax credit

**⚠️ Requires Implementation:**
1. **CRITICAL:** Non-taxing states wage generation (Priority 1 - W-2 impact)
2. **HIGH:** Pennsylvania SIT custom logic (Priority 2 - compliance)
3. **HIGH:** New Jersey SIT custom logic (Priority 2 - compliance)
4. **MEDIUM:** Reciprocity verification (Priority 3)
5. **MEDIUM:** Canada work location impact clarification (Priority 3)

### Key Implementation Files

| File | Purpose | Line # |
|------|---------|--------|
| `PreInvoiceAuditServiceImpl.java` | Main GTN orchestration | 924-1127 |
| `GtnServiceImpl.java` | Employee/employer tax calculation | Multiple |
| `PayCalcServiceImpl.java` | Canada tax calculation | 79-350 |
| `SymmetryTaxCalculationServiceImpl.java` | Symmetry Tax Engine integration | 1457+ |
| `GtnServiceHelper.java` | Helper methods, custom logic | Multiple |

### Next Steps

1. **Engineering Review:** Review implementation requirements (Week 1)
2. **Create Sub-Tickets:** Break down into 9 implementation tickets (Week 1)
3. **Priority 1 Development:** Fix non-taxing states bug (Week 2)
4. **Priority 2 Development:** Implement PA/NJ custom logic (Week 3)
5. **Create Test Data:** Generate test employees per naming convention (Week 3)
6. **Execute Test Cases:** Run all 12 comprehensive test scenarios (Week 4)
7. **UAT Preparation:** Generate validation queries for Tax Department (Week 4)
8. **Tax Department UAT:** Review and approval (Week 5)
9. **Deployment:** TEST → STAGE → PRODUCTION (Week 6)

### Critical Dates

- **W-2 Reporting Deadline:** Year-end 2026
- **Non-Taxing States Fix:** Must deploy before year-end W-2 generation
- **Historical Data:** May need correction from 9/19/24 forward

All development work should reference these documents and follow the test case requirements for UAT approval.

---

**Document Version:** 2.0  
**Last Updated:** April 6, 2026  
**Status:** Active - Enhanced with Implementation Details














