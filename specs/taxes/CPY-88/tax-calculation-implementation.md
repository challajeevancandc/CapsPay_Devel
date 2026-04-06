# Tax Calculation Implementation Documentation

## Related Specification
This document provides implementation details for: [tax-wages-pre-tax-deductions.md](./tax-wages-pre-tax-deductions.md)

---

## Overview

This document describes the actual implementation of tax calculation in the CapsPay system, specifically focusing on how pre-tax deductions impact taxable wages for Federal Income Tax (FIT), State Income Tax (SIT), FICA, Medicare, and billing taxes.

---

## Tax Calculation Flow

### Entry Point: PreInvoiceAuditServiceImpl

**File:** `D:\newcaps\CapsPay\src\main\java\com\capspay\service\eor\impl\PreInvoiceAuditServiceImpl.java`

**Main Method:** `runGtn()` - Lines 924-1127

The GTN (Gross-to-Net) process is the central tax calculation workflow that runs when an invoice group is processed.

#### Call Hierarchy

```
PreInvoiceAuditServiceImpl
  └── performGtnProcess() - Line 262
  └── performGtnProcessToQueue() - Line 354
  └── performConsolidateGtnProcess() - Line 501
  └── performRerunGtnProcess() - Line 574
  └── finalizeInvoiceGroup() - Line 682
      └── runGtn() - Line 924 *** MAIN TAX CALCULATION METHOD ***
```

---

## Main Tax Calculation Method: runGtn()

**Location:** `PreInvoiceAuditServiceImpl.java` Lines 924-1127

### Process Flow

```java
private String runGtn(Integer clientId, Long invoiceGroupId, Integer eorId, 
                      Integer updateUser, String payDate, int isFinalized) throws Exception
```

### Step-by-Step Process

| Step | Line | Method/Action | Description |
|------|------|---------------|-------------|
| 1 | 931 | `gtnService.updateTimecardsWithPaySheetId()` | Update timecards with paysheet associations |
| 2 | 934 | `gtnService.runPreGtnByInvoiceGroupId()` | Run pre-GTN validations and setup |
| 3 | 940 | `gtnService.deleteFeesTaxesByInvg()` | Delete existing fees and taxes for recalculation |
| 4 | 943 | `gtnService.deleteTimecardDeductionsByInvoiceGroup()` | Delete existing GTN deductions |
| 5 | 947-949 | `gtnService.createPositivesForCustomCreditDebitAdjustments()` | Handle custom credit/debit adjustments |
| 6 | 953 | `gtnService.calculateGtnDeductions()` | **Calculate all deductions (including pre-tax)** |
| 7 | 959-972 | Fringe Calculation for 401K deductions | Recalculate fringes after 401k deductions |
| 8 | 974 | `gtnService.getMtdLocalTaxLimitList()` | Get month-to-date local tax limits |
| **9** | **976** | **`gtnService.calculatedEorTaxes()`** | **CALCULATE EMPLOYEE TAXES (EOR)** |
| **10** | **981** | **`payCalcService.calculateCanadaTaxes()`** | **CALCULATE CANADA TAXES** |
| **11** | **986** | **`gtnService.calculatedBillingTaxes()`** | **CALCULATE EMPLOYER/BILLING TAXES** |
| 12 | 991 | `gtnService.calculatedWorkersComp()` | Calculate workers compensation |
| 13 | 996-1018 | Fee calculations | Calculate various fees (on taxes, wcomp, gross, fringes, batch level) |
| 14 | 1022 | `gtnService.updateTaxIdsByInvoiceGroup()` | Update tax IDs for calculated taxes |
| 15 | 1025 | `payCalcService.reduceUSTaxBasedOnCanada()` | Apply foreign tax credit for Canada work |
| 16 | 1028 | `gtnService.deleteEmployeeCheckPayments()` | Delete old payment records |
| 17 | 1031 | `gtnService.taxReliefInsert()` | Apply tax relief (CARES Act) |
| 18 | 1034 | `paymentService.processEmployeePayments()` | Process employee payment calculations |
| 19 | 1045 | `gtnService.saveOrUpdateMinorTrustFunds()` | Process minor trust funds |
| 20 | 1048 | `garnishmentService.processEmployeeGarnishments()` | Process garnishments |
| 21 | 1067-1081 | Sick time calculations | Calculate various sick time accruals |
| 22 | 1084 | `gtnService.vacationAccrualCalculation()` | Calculate vacation accruals |
| 23 | 1087 | `gtnService.runProrateBillingProcess()` | Run proration billing/split GTN billing |
| 24 | 1094 | `gtnService.calculateHandlingFeeByTimecard()` | Calculate handling fees |
| 25 | 1105 | `gtnService.runPostGtnByInvoiceGroupId()` | Run post-GTN validations |
| 26 | 1107 | `gtnService.updateInvoiceTotalByInvoiceGroup()` | Update invoice totals |

---

## 1. Employee (EOR) Tax Calculation

### Method: calculatedEorTaxes()

**Service Interface:** `GtnService.calculatedEorTaxes()`  
**Implementation:** `GtnServiceImpl.java`

**Called at:** `PreInvoiceAuditServiceImpl.java` Line 976

```java
if (!gtnService.calculatedEorTaxes(eorId, invoiceGroupId, payDate, 
                                    deductionList, mtdLocalTaxLimitData, 
                                    updateUser, invGrpDetails)) {
    return ERRORED;
}
```

### Purpose
Calculates all **employee-side taxes**, including:
- Federal Income Tax (FIT)
- State Income Tax (SIT) 
- FICA (Social Security)
- Medicare
- Local/City taxes
- State Disability Insurance (SDI) - e.g., CA SDI
- State Unemployment (SUI) - employee portion if applicable

### Tax Calculation Engine
Uses **Symmetry Tax Engine (STE)** for tax calculations via:
- `SymmetryTaxCalculationServiceImpl.java`

### Key Implementation Details

#### Deduction List Input
The `deductionList` parameter passed to `calculatedEorTaxes()` contains **pre-tax deductions** calculated in step 6:

```java
Map<Integer, List<GtnDeductionDto>> deductionList = 
    gtnService.calculateGtnDeductions(invoiceGroupId, updateUser, payDate, invGrpDetails);
```

**Pre-tax deductions include:**
- 401(k) contributions
- 403(b) contributions  
- Section 125 (S125) - health insurance, FSA, dependent care
- HSA contributions
- Transit benefits (if pre-tax)

#### How Pre-Tax Deductions Are Applied

**Symmetry Tax Engine Integration:**
1. Gross wages are calculated per timecard
2. Pre-tax deductions are subtracted from gross wages **before** passing to Symmetry
3. Symmetry calculates taxes based on reduced taxable wages
4. Tax calculations respect:
   - Federal rules (FIT reduced by 401k and S125)
   - State-specific rules (PA, NJ, etc.)
   - FICA/Medicare rules (reduced by S125 only)

#### State-Specific Tax Rules

The implementation must handle special cases defined in the specification:

**Pennsylvania (PA):**
- FIT: Reduced by 401k + S125
- PA SIT: NOT reduced by any pre-tax deductions
- Implementation: Symmetry configuration or post-calculation adjustment

**New Jersey (NJ):**
- FIT: Reduced by 401k + S125
- NJ SIT: Reduced by 401k only, NOT by S125
- Implementation: Custom calculation logic

**Non-Taxing States (AK, FL, NV, NH, SD, TN, TX, WA, WY):**
- No state income tax calculated
- State taxable wages = gross wages (no pre-tax reduction)
- **Critical:** State taxable wages MUST still be generated for W-2 reporting

**California (CA):**
- CA SDI calculated for CA residents
- Employer pays CA SUTA regardless of work location for CA residents
- CA SIT: Reduced by 401k + S125 (standard)

#### Tax Calculation Data Flow

```
Gross Wages
    ↓
Subtract Pre-Tax Deductions (401k, S125)
    ↓
Symmetry Tax Engine Input
    ↓
Symmetry Calculates Taxes
    ↓
Post-Processing (State-specific adjustments)
    ↓
Save to Database (PS_EOR_TAX table)
```

### Database Tables

**Output Table:** `PS_EOR_TAX`
- Stores calculated employee taxes per paysheet
- Fields: `TAX_TYPE_ID`, `TAX_AMOUNT`, `TAXABLE_WAGES`, `CALCULATED_ON_WAGES`

---

## 2. Canada Tax Calculation

### Method: calculateCanadaTaxes()

**Service Interface:** `PayCalcService.calculateCanadaTaxes()`  
**Implementation:** `PayCalcServiceImpl.java` Lines 79-350

**Called at:** `PreInvoiceAuditServiceImpl.java` Line 981

```java
if (!payCalcService.calculateCanadaTaxes(invoiceGroupId, updateUser)){
    return ERRORED;
}
```

### Purpose
Calculates taxes for employees working in **Canada**, including:
- Canadian federal tax
- Provincial/territorial tax
- Canada Pension Plan (CPP)
- Employment Insurance (EI)
- Quebec taxes (if applicable)

### Implementation Details

**External API:** Symmetry Tax Engine (STE) PayCalc API
- Different endpoint than US tax calculation
- Handles Canadian tax jurisdictions

**Process:**
1. Retrieve employees with Canadian work locations
2. Build PayCalc API request with gross wages and deductions
3. Send to Symmetry PayCalc API
4. Process response and save Canadian taxes
5. Apply foreign tax credit to US federal taxes (if applicable)

**Related Specification:** See `specs/canada-year-end/` for detailed Canada tax documentation

### Special Considerations

**US Resident Working in Canada:**
- Canada taxes calculated first
- US federal tax reduced by foreign tax credit
- Method: `reduceUSTaxBasedOnCanada()` called at Line 1025

**Canada Resident Working in Canada:**
- Only Canadian taxes apply
- No US tax calculations

---

## 3. Employer/Billing Tax Calculation

### Method: calculatedBillingTaxes()

**Service Interface:** `GtnService.calculatedBillingTaxes()`  
**Implementation:** `GtnServiceImpl.java`

**Called at:** `PreInvoiceAuditServiceImpl.java` Line 986

```java
if (!gtnService.calculatedBillingTaxes(eorId, invoiceGroupId, payDate, 
                                        deductionList, mtdLocalTaxLimitData, 
                                        updateUser, invGrpDetails)) {
    return ERRORED;
}
```

### Purpose
Calculates **employer-side taxes** that are billed to the client, including:
- Employer FICA (Social Security - ER portion)
- Employer Medicare (ER portion)
- Federal Unemployment Tax (FUTA)
- State Unemployment Tax (SUTA/SUI)
- State-specific employer taxes (e.g., CA ETT)
- Local employer taxes
- Workers compensation (calculated separately at Line 991)

### Key Implementation Details

#### Tax Base Calculation
Employer taxes are typically calculated on:
- Gross wages (before pre-tax deductions for FICA/Medicare)
- Gross wages minus S125 deductions (per federal rules)
- State-specific rules for SUTA

#### SUTA Rules

**California Example (from specification):**
- CA resident: Employer pays CA SUTA regardless of work location
- SUTA should NOT be calculated for any other state if employee is CA resident

**Implementation Requirement:**
- Must identify employee resident state
- Apply SUTA to resident state only (for applicable states)
- Handle multi-state work scenarios correctly

#### Database Tables

**Output Table:** `TC_TIMECARD_BILLING_TAX`
- Stores calculated employer taxes per timecard
- Fields: `TAX_TYPE_ID`, `AMOUNT`, `TAXABLE`, `CALCULATED_ON`

---

## Pre-Tax Deduction Calculation Details

### Method: calculateGtnDeductions()

**Called at:** `PreInvoiceAuditServiceImpl.java` Line 953

```java
Map<Integer, List<GtnDeductionDto>> deductionList = 
    gtnService.calculateGtnDeductions(invoiceGroupId, updateUser, payDate, invGrpDetails);
```

### Deduction Classes

**Pre-Tax Deductions:**
- `401K` - 401(k) retirement contributions
- `403B` - 403(b) retirement contributions
- `S125` - Section 125 cafeteria plan deductions
  - Health insurance premiums
  - Flexible Spending Account (FSA)
  - Dependent Care FSA
  - Dental/Vision insurance
- `HSA` - Health Savings Account (may be pre-tax)
- `TRANSIT` - Transit benefits (if pre-tax)

**Post-Tax Deductions:**
- `ROTH` - Roth 401(k) contributions
- `GARNISHMENT` - Court-ordered garnishments
- `UNION_DUES` - Union dues
- `CHARITABLE` - Charitable contributions

### Impact on Tax Wages

#### Federal Income Tax (FIT)
```
FIT Taxable Wages = Gross Wages - 401k - 403b - S125 - HSA
```

#### FICA Tax
```
FICA Taxable Wages = Gross Wages - S125 ONLY
(NOT reduced by 401k/403b)
```

#### Medicare Tax
```
Medicare Taxable Wages = Gross Wages - S125 ONLY
(NOT reduced by 401k/403b)
```

#### State Income Tax (SIT) - Default States
```
SIT Taxable Wages = Gross Wages - 401k - 403b - S125
```

#### State Income Tax (SIT) - Pennsylvania
```
PA SIT Taxable Wages = Gross Wages
(NO pre-tax deductions reduce PA SIT)
```

#### State Income Tax (SIT) - New Jersey
```
NJ SIT Taxable Wages = Gross Wages - 401k - 403b
(S125 does NOT reduce NJ SIT)
```

#### Non-Taxing States (AK, FL, NV, NH, SD, TN, TX, WA, WY)
```
State Taxable Wages = Gross Wages
(NO reduction, but wages must be reported for W-2)
```

---

## Fringe Recalculation After 401k Deductions

**Location:** `PreInvoiceAuditServiceImpl.java` Lines 959-972

### Why Necessary?

When 401(k) deductions are calculated, they may affect fringe calculations if:
- Fringes are calculated on gross wages
- Fringes have caps or limits affected by 401k contributions
- Union rules require fringe recalculation

### Implementation

```java
if (!deductionList.isEmpty()) {
    Set<Long> fringe401KSet = deductionList.values().stream()
        .flatMap(e->e.stream())
        .filter(e->e.getDeductionClass().contains("401K"))
        .map(e->e.getTimecardHeaderId())
        .collect(Collectors.toSet());
        
    for (Long timecardHeaderId : fringe401KSet) {
        Integer fringeResult = fringeService.calculateFringes(
            timecardHeaderId, updateUser, true, true);
        gtnService.updateTimecardHeaderTotals(timecardHeaderId);
    }
}
```

**Process:**
1. Identify all timecards with 401k deductions
2. Recalculate fringes for those timecards
3. Update timecard totals

---

## Symmetry Tax Engine Integration

### Implementation Files

**Primary Service:**
- `SymmetryTaxCalculationServiceImpl.java`
- `d:\newcaps\CapsPay\src\main\java\com\capspay\service\symmetry\impl\SymmetryTaxCalculationServiceImpl.java`

**Helper Classes:**
- `GtnServiceHelper.java` - Helper methods for tax calculations
- `EorTaxService.java` - Employee tax service wrapper

### Key Methods

#### retrieveTaxes()
**Location:** `SymmetryTaxCalculationServiceImpl.java` Line 1457

Retrieves calculated taxes from Symmetry Tax Engine response:

```java
private List<GtnCalculatedTaxData> retrieveTaxes(STEPayrollCalculator ste, GtnGrossData gtnData)
```

**Process:**
1. Gets tax calculation list from STE: `ste.getTaxCalcList()`
2. Iterates through each `TaxCalculation` result
3. Maps Symmetry tax data to internal `GtnCalculatedTaxData` objects
4. Stores taxable wages, subject wages, tax amounts, and percentages

**Key Fields Extracted:**
- `getUniqueTaxID()` - Unique tax identifier (e.g., "00_001" for FIT)
- `getGrossWages()` - Gross wages for this tax
- `getGrossSubjectWages()` - Gross subject wages (after pre-tax deductions)
- `getSubjectWages()` - Final subject wages
- `getTaxAmt()` - Calculated tax amount
- `getLocationCode()` - Geographic location code

#### retrievePopAndHeadTaxes()
**Location:** `SymmetryTaxCalculationServiceImpl.java` Line 1277

Retrieves employer-specific taxes:

```java
private List<GtnCalculatedTaxData> retrievePopAndHeadTaxes(STEPayrollCalculator ste, GtnGrossData gtnData)
```

**Employer Taxes Retrieved:**
- `ER_EHT` - Employer Health Tax
- `HEAD_TAX` - Head tax
- `ER_POP` - Employer payroll tax
- `PERCENT_PAYROLL_TAX` - Percentage of payroll tax

---

## Non-Symmetry Tax Handling

### Purpose
Some taxes are **not** calculated by Symmetry Tax Engine and require custom calculation:
- Special local taxes
- Client-specific taxes
- Temporary tax programs
- Custom state taxes with unique rules

### Implementation

**Service:** `GtnServiceHelper.java`

**Key Methods:**
- `calculateNonSymmetryTax()` - Calculate custom taxes
- Logic to replace or supplement Symmetry-calculated taxes

**Database Table:** `SY_NON_SYMMETRY_TAX`
- Defines custom tax rules
- Includes tax rates, caps, and calculation methods

**Example Use Cases:**
1. Pennsylvania local taxes not in Symmetry
2. Special COVID-19 era tax relief programs
3. Client-negotiated custom tax treatments
4. Temporary state tax programs

---

## Tax Adjustment Handling

### Custom Credit/Debit Adjustments

**Location:** `PreInvoiceAuditServiceImpl.java` Lines 947-949

```java
if (StringUtils.isNotBlank(adjustmentType) && 
    adjustmentType.equalsIgnoreCase("CUSTOM_CREDIT_DEBIT")) {
    gtnService.createPositivesForCustomCreditDebitAdjustments(invoiceGroupId, updateUser);
}
```

**Purpose:**
- Handle manual tax adjustments
- Apply credits or debits to specific taxes
- Used for corrections, refunds, or special circumstances

### Customer Void Adjustments

**Location:** `PreInvoiceAuditServiceImpl.java` Line 313

```java
if (batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
    gtnService.processVoidAdjustments(invoiceGroupId, updateUser, 
                                      batchInfo.getVoidType(), 
                                      batchInfo.getIsNetReturned());
}
```

**Purpose:**
- Create offsetting transactions for voided checks
- Handle tax implications of voided payments
- Create recoup deductions

---

## Reciprocity Implementation

### Current Implementation Status

**Specification Requirement (Rule SIT-003):**
> When an employee resides in a state that has reciprocity with another state, all work location wages SHALL be applied to the resident state, with $0 taxable wages for the work state.

**Implementation Location:**
- Must be configured in Symmetry Tax Engine
- Or custom logic in `SymmetryTaxCalculationServiceImpl.java`

**Database Support:**
- Reciprocity table may exist in `SY_TAX_RECIPROCITY` or similar
- Work state and resident state must be identified for each employee

**Test Case Required:**
- AZ resident working in Oregon → All wages to AZ, $0 to OR

---

## Database Schema for Tax Storage

### Employee Taxes (EOR)

**Table:** `PS_EOR_TAX`

**Key Fields:**
- `EOR_TAX_ID` (PK) - Unique identifier
- `PAY_SHEET_ID` (FK) - Link to paysheet
- `TAX_TYPE_ID` (FK) - Link to tax type
- `TAX_AMOUNT` - Calculated tax amount
- `TAXABLE` - Taxable wages
- `CALCULATED_ON` - Amount tax was calculated on
- `IS_SUPPLEMENTAL` - Flag for supplemental wages
- `GEO_CODE` - Geographic location code
- `IS_DELETED` - Soft delete flag

### Employer/Billing Taxes

**Table:** `TC_TIMECARD_BILLING_TAX`

**Key Fields:**
- `TIMECARD_BILLING_TAX_ID` (PK) - Unique identifier
- `TIMECARD_HEADER_ID` (FK) - Link to timecard
- `TAX_TYPE_ID` (FK) - Link to tax type
- `AMOUNT` - Calculated tax amount
- `TAXABLE` - Taxable wages
- `CALCULATED_ON` - Amount tax was calculated on (legacy name: `AMOUNT_BILLED_ON`)
- `TAX_RATE` - Tax rate/percentage
- `CALCULATE_BY` - Calculation method (RATE, FLAT, etc.)
- `IS_DELETED` - Soft delete flag

### Tax Types

**Table:** `SY_TAX_TYPE`

**Key Fields:**
- `TAX_TYPE_ID` (PK) - Unique identifier
- `TAX_CODE` - Tax code (e.g., "00_001" for FIT, "06_001" for CA SIT)
- `TAX_DESCRIPTION` - Tax description
- `STATE` - State abbreviation (if applicable)
- `TAX_AUTHORITY` - EE (employee) or ER (employer)
- `IS_FEDERAL` - Federal tax flag
- `IS_STATE` - State tax flag
- `IS_LOCAL` - Local tax flag

---

## Logging and Debugging

### API Logging

The implementation includes extensive logging via `commonDao.saveAPILog()`:

**Example:**
```java
commonDao.saveAPILog("calculateCanadaTaxes", "Started Calculating Canada taxes", 
                     "For Invoice Group" + invGrpId, userId + "");
```

**Table:** `UTIL_API_LOG`
- Method name
- Log message
- Additional details
- User ID
- Timestamp

### Invoice Log

**Method:** `gtnService.saveInvoiceLog()`

Logs significant GTN process events per invoice group:

**Examples:**
- "Started GTN Process"
- "Calculated EOR Taxes"
- "Calculated Billing Taxes"
- "Completed GTN Process"
- "Error in GTN Process"

**Table:** `PR_INVOICE_LOG`

---

## Error Handling

### Tax Calculation Errors

**Return Value:** Boolean success/failure

**Error Handling Pattern:**
```java
if (!gtnService.calculatedEorTaxes(...)) {
    return ERRORED;
}
```

**Error Status:** `ERRORED`
- Stops GTN process
- Invoice group status set to "Errored"
- User notified (email in auto mode)
- Can be rerun after fixing issues

### Common Error Scenarios

1. **Missing Tax Configuration**
   - Tax type not found in system
   - State/local tax not configured

2. **Symmetry Engine Errors**
   - API timeout
   - Invalid data sent to Symmetry
   - Symmetry service unavailable

3. **Pre-Tax Deduction Errors**
   - Invalid deduction amounts
   - Deduction exceeds wages
   - Missing deduction configuration

4. **State-Specific Rule Errors**
   - PA/NJ custom rules not applied
   - Reciprocity not handled
   - Non-taxing state wages not generated

---

## Testing Considerations

### Unit Test Requirements

Based on specification test cases, the following scenarios must be tested:

**File:** `GtnServiceImplTest.java`
- Location: `d:\newcaps\CapsPay\src\test\java\com\capspay\service\gtn\impl\GtnServiceImplTest.java`

**Test Methods:**
```java
@Nested
@DisplayName("calculatedEorTaxes Tests")
class CalculatedEorTaxesTests {
    @Test
    void testCalculatedEorTaxes_Success() { ... }
    
    @Test
    void testCalculatedEorTaxes_ReturnsFalse() { ... }
}

@Nested
@DisplayName("calculatedBillingTaxes Tests")
class CalculatedBillingTaxesTests {
    @Test
    void testCalculatedBillingTaxes_Success() { ... }
}
```

### Integration Test Requirements

**Test Cases from Specification:**

1. **CA Resident working in NY** - with 401k and S125
2. **PA Resident working in Pittsburgh** - verify no SIT reduction
3. **NJ Resident working in NJ** - verify only 401k reduces SIT
4. **AZ Resident working in Oregon** - verify reciprocity
5. **FL Resident working in FL** - verify non-taxing state wages generated
6. **MI Resident working in multiple states + Canada** - verify all scenarios
7. **TX Resident working in multiple states** - verify no TX SIT

**Data Validation Query:**
```sql
-- Per specification TEST-002 requirement
SELECT 
    ps.PAY_SHEET_ID,
    ps.CHECK_NUMBER,
    ee.FIRST_NAME,
    ee.LAST_NAME,
    et.TAX_TYPE_ID,
    tt.TAX_DESCRIPTION,
    et.TAXABLE AS [Taxable Wages],
    et.CALCULATED_ON AS [Calculated On Amount Wages],
    et.TAX_AMOUNT AS [Tax Amount]
FROM PS_PAY_SHEET ps
JOIN EO_EOR_EMPLOYEE ee ON ee.EOR_EMPLOYEE_ID = ps.EOR_EMPLOYEE_ID
JOIN PS_EOR_TAX et ON et.PAY_SHEET_ID = ps.PAY_SHEET_ID
JOIN SY_TAX_TYPE tt ON tt.TAX_TYPE_ID = et.TAX_TYPE_ID
WHERE ps.INVOICE_GROUP_ID = @InvoiceGroupId
  AND et.IS_DELETED = 0
ORDER BY ps.CHECK_NUMBER, tt.TAX_CODE
```

---

## Implementation Gaps and Required Changes

### Based on Specification Analysis

#### 1. Pennsylvania (PA) SIT Implementation

**Specification Rule SIT-PA:**
> PA SIT taxable wages SHALL NOT be reduced by pre-tax 401K or Section 125

**Required Implementation:**
- Post-calculation adjustment after Symmetry calculation
- OR Symmetry configuration override for PA
- Ensure PA SIT wages = gross wages (no pre-tax reduction)

**Implementation File:** `SymmetryTaxCalculationServiceImpl.java`

**Suggested Method:**
```java
private void adjustPennsylvaniaTaxes(GtnGrossData gtnData) {
    // Find PA SIT tax in calculated list
    // Reset taxable wages to gross wages (reverse pre-tax deductions)
    // Recalculate PA SIT tax amount
}
```

#### 2. New Jersey (NJ) SIT Implementation

**Specification Rule SIT-NJ:**
> NJ SIT reduced only by pretax 401K (and not S125)

**Required Implementation:**
- After Symmetry calculation, adjust NJ SIT wages
- Add back S125 deductions to taxable wages
- Keep 401k deductions subtracted
- Recalculate NJ SIT tax amount

**Suggested Method:**
```java
private void adjustNewJerseyTaxes(GtnGrossData gtnData, List<GtnDeductionDto> deductions) {
    // Find NJ SIT tax in calculated list
    // Add back S125 deductions to taxable wages
    // Keep 401k deductions subtracted
    // Recalculate NJ SIT tax amount
}
```

#### 3. Non-Taxing States Wage Reporting

**Specification Rule SIT-001:**
> Non-taxing states: State taxable wages SHALL be generated and reported for W-2 purposes

**Business Issue:**
> After 9/19/24 deployment, work done in non-taxing states was not generating State Taxable wages

**Required Implementation:**
- Ensure state taxable wages are always generated for work states
- Even if state has no income tax (AK, FL, NV, NH, SD, TN, TX, WA, WY)
- State taxable wages = gross wages (no pre-tax reduction)
- Store in appropriate table for W-2 reporting

**Suggested Implementation:**
```java
private void generateNonTaxingStateWages(GtnGrossData gtnData) {
    // Identify non-taxing states from work locations
    // For each non-taxing state:
    //   - Create state wage record
    //   - Set state taxable wages = gross wages
    //   - Set tax amount = $0
    //   - Save for W-2 reporting
}
```

#### 4. Reciprocity Implementation

**Specification Rule SIT-003:**
> When reciprocity exists, all work location wages SHALL be applied to resident state

**Required Verification:**
- Check if reciprocity logic exists in current implementation
- Verify reciprocity table/configuration
- Test AZ resident working in Oregon scenario

**Investigation Required:**
- Database table for reciprocity agreements
- Symmetry configuration for reciprocity
- Custom logic in tax calculation

#### 5. Canada Work Location Impact on Resident State

**Specification Rule CAN-001:**
> Investigation Required: How do Canada work location wages impact the employee's Resident State Taxable wages?

**Current Implementation:**
- `calculateCanadaTaxes()` handles Canada tax calculation
- `reduceUSTaxBasedOnCanada()` applies foreign tax credit

**Required Clarification:**
- Do Canada wages reduce US state taxable wages?
- How are multi-jurisdiction scenarios handled (US + Canada on same timecard)?
- Test case: MI resident working in OH, MI, SD, and Toronto Canada

---

## Configuration Requirements

### Symmetry Tax Engine Configuration

**Configuration Files/Tables:**
- Tax rates and rules configured in Symmetry backend
- May require custom configuration for:
  - Pennsylvania (no pre-tax deduction reduction)
  - New Jersey (only 401k reduction)
  - Reciprocity agreements
  - Non-taxing state reporting

### Pre-Tax Deduction Classification

**Database Table:** `SY_DEDUCTION_CLASS` or similar

**Required Classifications:**
- `401K` - 401(k) contributions
- `403B` - 403(b) contributions
- `S125` - Section 125 deductions
- `HSA` - Health Savings Account
- `ROTH` - Roth (post-tax)
- `TRANSIT` - Transit benefits

**Impact:**
- Federal taxes: 401K, 403B, S125, HSA
- FICA/Medicare: S125 only
- State taxes: Varies by state

---

## Performance Considerations

### Tax Calculation Performance

**Large Invoice Groups:**
- Tax calculation is the most time-intensive part of GTN
- Symmetry API calls can be slow for large batches
- Consider:
  - Batch processing optimization
  - Parallel processing where possible
  - Caching of tax configuration

**Database Queries:**
- Tax calculation generates many database inserts
- Use batch inserts where possible
- Ensure proper indexing on:
  - `PS_EOR_TAX` by `PAY_SHEET_ID`
  - `TC_TIMECARD_BILLING_TAX` by `TIMECARD_HEADER_ID`
  - Tax type lookups

### Timeout Configuration

**Transaction Timeout:**
```java
@Transactional(propagation = Propagation.REQUIRED, timeout = 2400)
```
- Current timeout: 2400 seconds (40 minutes)
- May need adjustment for very large invoice groups

---

## Related Documentation

### Specifications
- [tax-wages-pre-tax-deductions.md](./tax-wages-pre-tax-deductions.md) - Main specification
- `specs/canada-year-end/` - Canada tax specifications

### Database Documentation
- Database schema documentation (if exists)
- Table relationship diagrams

### Symmetry Documentation
- Symmetry Tax Engine API documentation
- Tax calculation guides
- State-specific tax rules

---

## Appendix A: Tax Code Reference

### Common Tax Codes

| Tax Code | Description | Authority | Calculated By |
|----------|-------------|-----------|---------------|
| `00_001` | Federal Income Tax (FIT) | Employee (EE) | Symmetry |
| `00_002` | Social Security (FICA) | Employee (EE) | Symmetry |
| `00_003` | Medicare | Employee (EE) | Symmetry |
| `00_006` | Additional Medicare (0.9%) | Employee (EE) | Symmetry |
| `00_011` | Employer FICA | Employer (ER) | Symmetry |
| `00_012` | Employer Medicare | Employer (ER) | Symmetry |
| `00_040` | FUTA | Employer (ER) | Symmetry |
| `06_001` | California SIT | Employee (EE) | Symmetry |
| `06_011` | California SDI | Employee (EE) | Symmetry |
| `06_110` | California ETT | Employer (ER) | Symmetry |
| `06_120` | California SUI/SUTA | Employer (ER) | Symmetry |
| `36_001` | New York SIT | Employee (EE) | Symmetry |
| `36_101` | New York SUTA | Employer (ER) | Symmetry |
| `42_001` | Pennsylvania SIT | Employee (EE) | Symmetry + Adjustment |
| `42_101` | Pennsylvania UC | Employer (ER) | Symmetry |
| `34_001` | New Jersey SIT | Employee (EE) | Symmetry + Adjustment |
| `34_011` | New Jersey SDI/TDI | Employee (EE) | Symmetry |
| `34_012` | New Jersey FLI | Employee (EE) | Symmetry |
| `34_101` | New Jersey SUTA | Employer (ER) | Symmetry |

**Note:** Tax codes follow Symmetry's numbering convention:
- `00_xxx` - Federal taxes
- `[State FIPS]_xxx` - State taxes (e.g., `06` = California, `36` = New York)
- `xxx` < 100 - Employee taxes
- `xxx` >= 100 - Employer taxes

---

## Appendix B: Pre-Tax Deduction Impact Matrix

| Tax Type | 401k/403b Reduces | S125 Reduces | HSA Reduces | Notes |
|----------|-------------------|--------------|-------------|-------|
| **Federal Income Tax** | ✓ Yes | ✓ Yes | ✓ Yes | Standard federal treatment |
| **FICA (Social Security)** | ✗ No | ✓ Yes | ✗ No | Only S125 reduces FICA |
| **Medicare** | ✗ No | ✓ Yes | ✗ No | Only S125 reduces Medicare |
| **FUTA (Employer)** | ✗ No | ✓ Yes | ✗ No | Follows FICA rules |
| **Default State SIT** | ✓ Yes | ✓ Yes | ✓ Yes | Most states follow federal |
| **Pennsylvania SIT** | ✗ No | ✗ No | ✗ No | **PA exception: No reductions** |
| **New Jersey SIT** | ✓ Yes | ✗ No | ✓ Yes | **NJ exception: S125 doesn't reduce** |
| **Non-Taxing States** | ✗ No | ✗ No | ✗ No | No SIT calculated, but wages reported |
| **SUTA (Employer)** | ✗ No | ✓ Yes | ✗ No | Varies by state |

---

## Document Version
- **Version:** 1.0
- **Date:** April 6, 2026
- **Author:** Development Team
- **Status:** Implementation Reference

---

## Change Log

| Date | Version | Changes | Author |
|------|---------|---------|--------|
| 2026-04-06 | 1.0 | Initial implementation documentation | Dev Team |

