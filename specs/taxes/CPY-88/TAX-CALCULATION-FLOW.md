# Tax Calculation Flow Diagram

## Visual Guide to CapsPay Tax Calculation Process

---

## High-Level GTN Process Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                  PreInvoiceAuditServiceImpl                     │
│                     runGtn() - Line 924                         │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 1: Update Timecards with PaySheet ID (Line 931)          │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 2: Run Pre-GTN Validations (Line 934)                    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 3: Delete Existing Taxes & Deductions (Lines 940-943)    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  *** Step 6: Calculate GTN Deductions (Line 953) ***           │
│  → Returns: Map<Integer, List<GtnDeductionDto>>                │
│  → Includes: 401k, 403b, S125, HSA, Transit, etc.              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 7: Fringe Recalculation for 401k (Lines 959-972)        │
│  → Only for timecards with 401k deductions                     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 8: Get MTD Local Tax Limits (Line 974)                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│  Employee    │    │    Canada    │    │   Employer   │
│    Taxes     │    │    Taxes     │    │    Taxes     │
│  (Line 976)  │    │  (Line 981)  │    │  (Line 986)  │
└──────────────┘    └──────────────┘    └──────────────┘
        │                    │                    │
        └────────────────────┼────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 12: Calculate Workers Compensation (Line 991)            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Steps 13-14: Calculate Fees (Lines 996-1018)                  │
│  → Fees on taxes, wcomp, gross, fringes, batch level           │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 18: Process Employee Payments (Line 1034)                │
│  → Net pay calculation                                          │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 20: Process Garnishments (Line 1048)                     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Steps 21-24: Accruals & Post-Processing                       │
│  → Sick time, vacation, handling fees                           │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 25: Run Post-GTN Validations (Line 1105)                 │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Step 26: Update Invoice Totals (Line 1107)                    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                          SUCCESS
```

---

## Employee Tax Calculation Detail (Line 976)

```
┌─────────────────────────────────────────────────────────────────┐
│         gtnService.calculatedEorTaxes()                         │
│         GtnServiceImpl.java                                     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Input: Deduction List from Line 953                            │
│  → 401k amounts                                                 │
│  → S125 amounts (health insurance, FSA, etc.)                  │
│  → HSA amounts                                                  │
│  → Other pre-tax deductions                                     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  For Each Employee/Paysheet:                                    │
│  1. Get gross wages                                             │
│  2. Subtract applicable pre-tax deductions                      │
│  3. Prepare Symmetry Tax Engine request                         │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│         Symmetry Tax Engine (STE)                               │
│         SymmetryTaxCalculationServiceImpl.java                  │
│         retrieveTaxes() - Line 1457                             │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Symmetry Calculates:                                           │
│  ✓ Federal Income Tax (FIT) - 00_001                           │
│  ✓ FICA (Social Security) - 00_002                             │
│  ✓ Medicare - 00_003                                            │
│  ✓ State Income Tax (SIT) - varies by state                    │
│  ✓ Local/City taxes - varies by locality                       │
│  ✓ SDI (e.g., CA, NJ) - state disability insurance             │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌──────────────┐    ┌──────────────┐     ┌──────────────┐
│ Pennsylvania │    │  New Jersey  │     │  Non-Taxing  │
│     SIT      │    │     SIT      │     │    States    │
│  Adjustment  │    │  Adjustment  │     │Wage Generation│
│ ⚠️ REQUIRED  │    │ ⚠️ REQUIRED  │     │ ⚠️ REQUIRED  │
└──────────────┘    └──────────────┘     └──────────────┘
        │                     │                     │
        └─────────────────────┼─────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Save to Database: PS_EOR_TAX                                   │
│  → PAY_SHEET_ID (FK to check)                                  │
│  → TAX_TYPE_ID (FK to tax type)                                │
│  → TAXABLE (taxable wages after pre-tax deductions)            │
│  → TAX_AMOUNT (calculated tax)                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Employer Tax Calculation Detail (Line 986)

```
┌─────────────────────────────────────────────────────────────────┐
│         gtnService.calculatedBillingTaxes()                     │
│         GtnServiceImpl.java                                     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Input: Same Deduction List from Line 953                       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Symmetry Tax Engine Calculates:                                │
│  ✓ Employer FICA - 00_011                                       │
│  ✓ Employer Medicare - 00_012                                   │
│  ✓ FUTA (Federal Unemployment) - 00_040                         │
│  ✓ SUTA/SUI (State Unemployment) - varies by state             │
│  ✓ State-specific employer taxes (e.g., CA ETT)                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Special Rule: CA Resident SUTA                                 │
│  → If employee is CA resident                                   │
│  → Calculate CA SUTA regardless of work location               │
│  → Do NOT calculate other state SUTA                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Save to Database: TC_TIMECARD_BILLING_TAX                      │
│  → TIMECARD_HEADER_ID (FK to timecard)                         │
│  → TAX_TYPE_ID (FK to tax type)                                │
│  → TAXABLE (taxable wages)                                      │
│  → AMOUNT (calculated employer tax)                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## Pre-Tax Deduction Impact Flow

```
                        GROSS WAGES
                             │
                             ▼
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
   ┌────────┐          ┌────────┐          ┌────────┐
   │  401k  │          │  S125  │          │  HSA   │
   │ $1,000 │          │  $500  │          │  $200  │
   └────────┘          └────────┘          └────────┘
        │                    │                    │
        └─────────┬──────────┴──────────┬─────────┘
                  │                     │
                  ▼                     ▼
        ┌──────────────────┐  ┌──────────────────┐
        │  Federal Taxes   │  │   FICA/Medicare  │
        │  FIT: Reduce by  │  │   Reduce by S125 │
        │  401k + S125 +   │  │   ONLY           │
        │  HSA             │  │   (NOT 401k/HSA) │
        └──────────────────┘  └──────────────────┘
                  │                     │
                  ▼                     ▼
        ┌──────────────────────────────────────────┐
        │  State Income Tax (SIT)                  │
        │  → Default: Reduce by 401k + S125 + HSA │
        │  → PA: NO reduction                      │
        │  → NJ: Reduce by 401k + HSA only        │
        │  → Non-taxing: NO reduction (but $0 tax)│
        └──────────────────────────────────────────┘
```

---

## State-Specific Tax Calculation Logic

### Default States Flow
```
Gross Wages ($10,000)
    │
    ├─ Subtract 401k ($1,000) → $9,000
    ├─ Subtract S125 ($500)   → $8,500
    └─ Subtract HSA ($200)    → $8,300
    │
    ▼
State SIT Taxable Wages = $8,300
    │
    ▼
Calculate SIT Tax (e.g., 5% rate)
    │
    ▼
SIT Tax = $415.00
```

### Pennsylvania (PA) Flow
```
Gross Wages ($10,000)
    │
    ├─ 401k ($1,000) → IGNORED for PA SIT
    ├─ S125 ($500)   → IGNORED for PA SIT
    └─ HSA ($200)    → IGNORED for PA SIT
    │
    ▼
PA SIT Taxable Wages = $10,000 (NO reduction)
    │
    ▼
⚠️ CUSTOM LOGIC REQUIRED:
   adjustPennsylvaniaTaxes() {
       // Reset taxable wages to gross
       paSitTax.setTaxableWages(grossWages);
       // Recalculate tax at PA flat rate (3.07%)
       paSitTax.setTaxAmount(grossWages * 0.0307);
   }
    │
    ▼
PA SIT Tax = $307.00 (on $10,000)
```

### New Jersey (NJ) Flow
```
Gross Wages ($10,000)
    │
    ├─ Subtract 401k ($1,000) → $9,000 ✓ Applied
    ├─ S125 ($500)            → IGNORED for NJ SIT
    └─ Subtract HSA ($200)    → $8,800 ✓ Applied
    │
    ▼
⚠️ CUSTOM LOGIC REQUIRED:
   adjustNewJerseyTaxes() {
       // Symmetry subtracted all deductions
       // Need to add back S125 only
       njSitTax.setTaxableWages(
           njSitTax.getTaxableWages() + s125Amount
       );
       // Recalculate tax
       njSitTax.setTaxAmount(
           njSitTax.getTaxableWages() * njTaxRate
       );
   }
    │
    ▼
NJ SIT Taxable Wages = $9,300 (Gross - 401k - HSA)
    │
    ▼
NJ SIT Tax = Calculated on $9,300
```

### Non-Taxing States Flow (AK, FL, NV, NH, SD, TN, TX, WA, WY)
```
Gross Wages ($10,000)
    │
    ├─ 401k ($1,000) → IGNORED (no SIT)
    ├─ S125 ($500)   → IGNORED (no SIT)
    └─ HSA ($200)    → IGNORED (no SIT)
    │
    ▼
⚠️ CRITICAL BUG FIX REQUIRED:
   generateNonTaxingStateWages() {
       // Symmetry doesn't create record (no SIT)
       // But we NEED record for W-2 reporting
       
       if (isNonTaxingState(workState)) {
           TaxRecord stateTax = new TaxRecord();
           stateTax.setStateCode(workState);
           stateTax.setTaxableWages(grossWages); // Full gross
           stateTax.setTaxAmount(0.00);          // No tax
           saveTaxRecord(stateTax);
       }
   }
    │
    ▼
State Taxable Wages = $10,000 (for W-2 Box 16)
State Tax = $0.00 (for W-2 Box 17)
```

---

## Canada Tax Calculation Flow (Line 981)

```
┌─────────────────────────────────────────────────────────────────┐
│         payCalcService.calculateCanadaTaxes()                   │
│         PayCalcServiceImpl.java - Lines 79-350                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Identify Employees with Canadian Work                          │
│  → Resident in Canada, or                                       │
│  → US resident working in Canada                                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Symmetry PayCalc API (Canada-specific endpoint)                │
│  → Canadian federal tax                                         │
│  → Provincial/territorial tax                                   │
│  → CPP (Canada Pension Plan)                                    │
│  → EI (Employment Insurance)                                    │
│  → Quebec taxes (if applicable)                                 │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  Save Canadian Taxes to Database                                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  US Resident Working in Canada?                                 │
│  → YES: Apply Foreign Tax Credit                               │
│  → payCalcService.reduceUSTaxBasedOnCanada() - Line 1025       │
│     - Reduces US Federal Income Tax                             │
│     - Based on Canadian taxes paid                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  ❓ INVESTIGATION REQUIRED:                                     │
│  How do Canada wages impact US State SIT calculations?          │
│  → Are Canada wages included in resident state wages?          │
│  → Test: MI resident working in OH, MI, SD, and Toronto        │
└─────────────────────────────────────────────────────────────────┘
```

---

## Database Interaction Flow

```
                    TAX CALCULATION
                           │
           ┌───────────────┼───────────────┐
           │               │               │
           ▼               ▼               ▼
    ┌───────────┐  ┌───────────┐  ┌───────────┐
    │ PS_EOR_   │  │TC_TIMECARD│  │ SY_TAX_   │
    │   TAX     │  │ _BILLING_ │  │   TYPE    │
    │           │  │    TAX    │  │           │
    │ Employee  │  │ Employer  │  │ Tax Type  │
    │   Taxes   │  │   Taxes   │  │ Reference │
    └───────────┘  └───────────┘  └───────────┘
           │               │               │
           │               │               │
           └───────────────┼───────────────┘
                           │
                           ▼
                ┌──────────────────┐
                │  W-2 Reporting   │
                │  Payroll Reports │
                │  Liability Reports│
                └──────────────────┘
```

### PS_EOR_TAX (Employee Taxes)
```
┌─────────────────────────────────────────────────────────────┐
│ EOR_TAX_ID (PK)      │ Unique identifier                    │
├──────────────────────┼──────────────────────────────────────┤
│ PAY_SHEET_ID (FK)    │ → PS_PAY_SHEET                       │
├──────────────────────┼──────────────────────────────────────┤
│ TAX_TYPE_ID (FK)     │ → SY_TAX_TYPE                        │
├──────────────────────┼──────────────────────────────────────┤
│ TAXABLE              │ Taxable wages (after pre-tax ded.)   │
├──────────────────────┼──────────────────────────────────────┤
│ CALCULATED_ON        │ Amount tax calculated on             │
├──────────────────────┼──────────────────────────────────────┤
│ TAX_AMOUNT           │ Calculated tax withheld              │
├──────────────────────┼──────────────────────────────────────┤
│ GEO_CODE             │ Geographic location code             │
├──────────────────────┼──────────────────────────────────────┤
│ IS_SUPPLEMENTAL      │ Bonus/supplemental flag              │
└──────────────────────┴──────────────────────────────────────┘
```

### TC_TIMECARD_BILLING_TAX (Employer Taxes)
```
┌──────────────────────────────────┬────────────────────────────┐
│ TIMECARD_BILLING_TAX_ID (PK)     │ Unique identifier          │
├──────────────────────────────────┼────────────────────────────┤
│ TIMECARD_HEADER_ID (FK)          │ → TC_TIMECARD_HEADER       │
├──────────────────────────────────┼────────────────────────────┤
│ TAX_TYPE_ID (FK)                 │ → SY_TAX_TYPE              │
├──────────────────────────────────┼────────────────────────────┤
│ TAXABLE                          │ Taxable wages              │
├──────────────────────────────────┼────────────────────────────┤
│ AMOUNT                           │ Calculated employer tax    │
├──────────────────────────────────┼────────────────────────────┤
│ TAX_RATE                         │ Tax rate/percentage        │
└──────────────────────────────────┴────────────────────────────┘
```

---

## Error Handling Flow

```
    TAX CALCULATION STARTS
            │
            ▼
    ┌───────────────┐
    │ Try to        │
    │ Calculate     │
    └───────┬───────┘
            │
            ├─── SUCCESS ──→ Continue to next step
            │
            └─── ERROR ────→ ┌─────────────────────┐
                             │ Return false        │
                             │ Mark invoice ERRORED│
                             │ Log error details   │
                             └─────────────────────┘
                                      │
                                      ▼
                             ┌─────────────────────┐
                             │ User Notification   │
                             │ (Email if auto mode)│
                             └─────────────────────┘
                                      │
                                      ▼
                             ┌─────────────────────┐
                             │ Fix issue           │
                             │ Re-run GTN process  │
                             └─────────────────────┘
```

### Common Error Scenarios
1. **Missing Tax Configuration**
   - Tax type not in SY_TAX_TYPE
   - State/local tax not configured
   - Resolution: Add tax configuration

2. **Symmetry API Errors**
   - Timeout or service unavailable
   - Invalid data format
   - Resolution: Check API connectivity, validate data

3. **Pre-Tax Deduction Errors**
   - Deduction exceeds gross wages
   - Missing deduction configuration
   - Resolution: Validate deduction amounts

4. **State-Specific Rule Errors**
   - PA/NJ adjustment not applied
   - Non-taxing state wages missing
   - Resolution: Fix custom logic

---

## Performance Optimization Flow

```
    INVOICE GROUP (1000 employees)
                │
                ▼
    ┌────────────────────────────┐
    │ Current: Sequential        │
    │ Process each employee      │
    │ one at a time              │
    │ Time: ~40 minutes          │
    └────────────────────────────┘
                │
                ▼
    ┌────────────────────────────┐
    │ Opportunity: Batch API     │
    │ Group Symmetry calls       │
    │ Reduce API round trips     │
    └────────────────────────────┘
                │
                ▼
    ┌────────────────────────────┐
    │ Opportunity: Parallel      │
    │ Process independent        │
    │ timecards in parallel      │
    └────────────────────────────┘
                │
                ▼
    ┌────────────────────────────┐
    │ Opportunity: Caching       │
    │ Cache tax rates/config     │
    │ Reduce DB lookups          │
    └────────────────────────────┘
```

---

## Testing Validation Flow

```
    CREATE TEST EMPLOYEES
            │
            ▼
    ┌─────────────────────────┐
    │ CARES Employee (CA res) │
    │ NYRES Employee (NY res) │
    │ PARES Employee (PA res) │
    │ NJRES Employee (NJ res) │
    │ FLRES Employee (FL res) │
    └─────────────────────────┘
            │
            ▼
    RUN GTN PROCESS
            │
            ▼
    ┌─────────────────────────┐
    │ Execute UAT Query       │
    │ Extract tax data        │
    └─────────────────────────┘
            │
            ▼
    ┌─────────────────────────────────────────┐
    │ VALIDATE EXPECTED RESULTS               │
    ├─────────────────────────────────────────┤
    │ FIT: Gross - 401k - S125    ✓          │
    │ FICA: Gross - S125 only     ✓          │
    │ PA SIT: Gross (no reduction) ✓         │
    │ NJ SIT: Gross - 401k only   ✓          │
    │ FL wages: Gross, $0 tax     ✓          │
    └─────────────────────────────────────────┘
            │
            ▼
    TAX DEPARTMENT APPROVAL
```

---

## Quick Reference: Method Call Hierarchy

```
PreInvoiceAuditServiceImpl.runGtn() [Line 924]
│
├─► gtnService.calculateGtnDeductions() [Line 953]
│   └─► Returns: Map<Integer, List<GtnDeductionDto>>
│
├─► fringeService.calculateFringes() [Lines 959-972]
│   └─► For timecards with 401k deductions
│
├─► gtnService.calculatedEorTaxes() [Line 976] ⭐ EMPLOYEE TAXES
│   ├─► SymmetryTaxCalculationServiceImpl.calculateTaxes()
│   │   └─► retrieveTaxes() [Line 1457]
│   ├─► adjustPennsylvaniaTaxes() ⚠️ REQUIRED
│   ├─► adjustNewJerseyTaxes() ⚠️ REQUIRED
│   └─► generateNonTaxingStateWages() ⚠️ REQUIRED
│
├─► payCalcService.calculateCanadaTaxes() [Line 981] ⭐ CANADA TAXES
│   └─► Symmetry PayCalc API (Canada endpoint)
│
├─► gtnService.calculatedBillingTaxes() [Line 986] ⭐ EMPLOYER TAXES
│   ├─► SymmetryTaxCalculationServiceImpl.calculateEmployerTaxes()
│   └─► retrievePopAndHeadTaxes() [Line 1277]
│
├─► gtnService.calculatedWorkersComp() [Line 991]
│
├─► Various fee calculations [Lines 996-1018]
│
├─► payCalcService.reduceUSTaxBasedOnCanada() [Line 1025]
│
├─► paymentService.processEmployeePayments() [Line 1034]
│
└─► garnishmentService.processEmployeeGarnishments() [Line 1048]
```

---

## Status Legend

- ✅ **Implemented** - Currently working via Symmetry
- ⚠️ **Required** - Custom implementation needed
- ❓ **Investigation** - Verification or clarification needed
- ⭐ **Critical** - High priority for W-2 compliance

---

**Document Version:** 1.0  
**Date:** April 6, 2026  
**Purpose:** Visual guide to tax calculation flow for developers and testers

