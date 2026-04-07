# FUTA BCR Credit Reduction - Architecture Diagrams

## System Architecture Overview

```
┌────────────────────────────────────────────────────────────────────────┐
│                         PAYROLL PROCESSING SYSTEM                       │
├────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────┐    │
│  │               Tax Calculation Layer                           │    │
│  │                                                                │    │
│  │  ┌────────────────────────────────────────────────────┐      │    │
│  │  │  SymmetryTaxCalculationServiceImpl                  │      │    │
│  │  │                                                      │      │    │
│  │  │  • calculateTaxes()                                 │      │    │
│  │  │  • calculateFLITaxes()                              │      │    │
│  │  │  • loadSutaBasedTaxes()                            │      │    │
│  │  │  • adjustForFUTACreditReduction()                  │      │    │
│  │  │  • adjustForFUTABCRCreditReduction() ◄─────────    │      │    │
│  │  │  • getRateFcrBCR()                                 │      │    │
│  │  │  • addTax()                                        │      │    │
│  │  └────────────────────────────────────────────────────┘      │    │
│  │                           │                                    │    │
│  └───────────────────────────┼────────────────────────────────────┘    │
│                              │                                          │
│  ┌───────────────────────────┼────────────────────────────────────┐    │
│  │               Data Layer  │                                     │    │
│  │                           ▼                                     │    │
│  │  ┌─────────────────────────────────────────────────────┐      │    │
│  │  │  DTOs (Data Transfer Objects)                        │      │    │
│  │  │                                                       │      │    │
│  │  │  • GtnGrossData                                      │      │    │
│  │  │  • GtnCalculatedTaxData                             │      │    │
│  │  │  • GtnFcrBCRData                                    │      │    │
│  │  │  • GtnStateGrossDataDetails                         │      │    │
│  │  │  • GtnDeductionDto                                  │      │    │
│  │  └─────────────────────────────────────────────────────┘      │    │
│  │                           │                                     │    │
│  └───────────────────────────┼────────────────────────────────────┘    │
│                              │                                          │
│  ┌───────────────────────────┼────────────────────────────────────┐    │
│  │         External APIs     ▼                                     │    │
│  │                                                                 │    │
│  │  ┌─────────────────┐     ┌─────────────────┐                  │    │
│  │  │  Symmetry Tax   │     │   Common DAO    │                  │    │
│  │  │     Engine      │     │   (Logging &    │                  │    │
│  │  │   (STEObject    │     │   Persistence)  │                  │    │
│  │  │      Pool)      │     │                 │                  │    │
│  │  └─────────────────┘     └─────────────────┘                  │    │
│  │                                                                 │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                         │
└────────────────────────────────────────────────────────────────────────┘
```

---

## Component Interaction Diagram

```
┌────────────────────┐
│  Payroll Engine    │
│  (Orchestrator)    │
└─────────┬──────────┘
          │
          │ 1. Invoke Tax Calculation
          ▼
┌─────────────────────────────────────────┐
│  SymmetryTaxCalculationServiceImpl      │
│  calculateTaxes()                       │
└─────────┬───────────────────────────────┘
          │
          │ 2. Load Employee/Wage Data
          ▼
┌─────────────────────────────────────────┐
│         GtnGrossData                     │
│  • Employee Info                         │
│  • Wage Details                          │
│  • State Information                     │
│  • FCR/BCR Rates                        │
│  • Flags & Settings                      │
└─────────┬───────────────────────────────┘
          │
          │ 3. Calculate Standard Taxes
          ▼
┌─────────────────────────────────────────┐
│    Symmetry Tax Engine (STE)            │
│  • Federal Taxes (FIT, FICA, FUTA)      │
│  • State Taxes (SIT, SUTA, SDI)         │
│  • Local Taxes                           │
└─────────┬───────────────────────────────┘
          │
          │ 4. Retrieve Calculated Taxes
          ▼
┌─────────────────────────────────────────┐
│  List<GtnCalculatedTaxData>             │
│  Standard Tax Records                    │
└─────────┬───────────────────────────────┘
          │
          │ 5. Process SUTA Taxes
          ▼
┌─────────────────────────────────────────┐
│  loadSutaBasedTaxes()                   │
│  Calculate SUTA/SUI/SDI/FLI             │
└─────────┬───────────────────────────────┘
          │
          │ 6. Add SUTA Taxes to List
          │
          │ 7. Check FUTA Supplemental Conditions
          ▼
┌─────────────────────────────────────────┐
│  Condition Check:                        │
│  • hasFutaTaxes == 1?                   │
│  • (isNoBillFutaCr == 0 OR              │
│     isBilling == 0)?                     │
│  • hasStateWithFutaCreditReduction == 1?│
└─────────┬───────────────────────────────┘
          │
          │ If TRUE
          ▼
┌─────────────────────────────────────────┐
│  adjustForFUTACreditReduction()         │
│  Handle Standard FCR                     │
└─────────┬───────────────────────────────┘
          │
          │
          ▼
╔═════════════════════════════════════════╗
║  adjustForFUTABCRCreditReduction()      ║  ◄── FOCUS
║                                          ║
║  1. Filter SUTA Taxes                   ║
║  2. For Each State SUTA:                ║
║     a. Get BCR Rate                     ║
║     b. Check Eligibility                ║
║     c. Determine Scenario (1, 2, or 3) ║
║     d. Calculate BCR Tax                ║
║     e. Create Tax Record                ║
║  3. Update Tax List                     ║
╚═════════┬═══════════════════════════════╝
          │
          │ 8. Updated Tax List
          ▼
┌─────────────────────────────────────────┐
│  Final List<GtnCalculatedTaxData>       │
│  • Standard Taxes                        │
│  • SUTA Taxes                           │
│  • FUTA-SUP Taxes                       │
│  • FUTA-SUP-BCR Taxes ◄── NEW           │
└─────────┬───────────────────────────────┘
          │
          │ 9. Return to Caller
          ▼
┌─────────────────────────────────────────┐
│  Tax Persistence / Payroll Processing   │
└─────────────────────────────────────────┘
```

---

## Data Flow Diagram - adjustForFUTABCRCreditReduction Method

```
           INPUT
             │
             ▼
┌────────────────────────────────────┐
│  GtnGrossData                       │
│  ├─ fcrBCRList                      │
│  ├─ additionalBCRSutaWages          │
│  ├─ futaSubjectWages                │
│  ├─ isNoBillFutaCr                  │
│  ├─ isBilling                       │
│  └─ applicableTaxList              │
└────────────┬───────────────────────┘
             │
             │
┌────────────▼───────────────────────┐
│  List<GtnCalculatedTaxData>        │
│  (All calculated taxes)             │
└────────────┬───────────────────────┘
             │
             ▼
    ┌────────────────────┐
    │  STREAM FILTER     │
    │  Filter taxes where│
    │  taxId.endsWith(   │
    │   "ER_SUTA-000")   │
    └────────┬───────────┘
             │
             ▼
    ┌────────────────────┐
    │  SUTA Taxes Only   │
    │  (State level)     │
    └────────┬───────────┘
             │
             ▼
    ┌────────────────────────────┐
    │  FOR EACH SUTA TAX         │
    └────────┬───────────────────┘
             │
             ├──────────────────────────────┐
             │                              │
             ▼                              ▼
    ┌────────────────┐           ┌─────────────────────┐
    │ Extract State  │           │  getRateFcrBCR()    │
    │ Code (first 2  │──────────▶│  - Search fcrBCRList│
    │ chars of taxId)│           │  - Return BCR rate  │
    └────────────────┘           └─────────┬───────────┘
             │                              │
             │◄─────────────────────────────┘
             │ BCR Rate
             ▼
    ┌────────────────────────────┐
    │  ELIGIBILITY CHECK         │
    │  1. (isNoBillFutaCr == 0   │
    │      OR isBilling == 0)    │
    │  AND                       │
    │  2. BCR Rate > 0           │
    └────────┬───────────────────┘
             │
         ┌───┴────┐
         │        │
      FALSE      TRUE
         │        │
         ▼        ▼
    ┌────────┐  ┌──────────────────────────┐
    │  SKIP  │  │  BUILD TAX DESCRIPTION   │
    │  STATE │  │  Base Desc + " - " + ST  │
    └────────┘  └──────────┬───────────────┘
                           │
                           ▼
             ┌─────────────────────────────┐
             │  DETERMINE SCENARIO         │
             │  Based on:                  │
             │  - additionalBCRSutaWages   │
             │  - taxGrossSubjectWages     │
             │  - futaSubjectWages         │
             └─────────┬───────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
┌───────────────┐ ┌──────────────┐ ┌─────────────┐
│  SCENARIO 1   │ │ SCENARIO 2   │ │ SCENARIO 3  │
│  Below Limit  │ │ Partial Over │ │ Maxed Out   │
└───────┬───────┘ └──────┬───────┘ └──────┬──────┘
        │                │                │
        │                │                │
        ▼                ▼                ▼
┌────────────────────────────────────────────────┐
│         SCENARIO PROCESSING                     │
├────────────────────────────────────────────────┤
│                                                 │
│  SCENARIO 1: Below Limit                       │
│  ┌──────────────────────────────────────────┐ │
│  │ 1. Add to additionalBCRSutaWages         │ │
│  │ 2. Calculate: Wages × BCR Rate           │ │
│  │ 3. Full subject wages applied            │ │
│  └──────────────────────────────────────────┘ │
│                                                 │
│  SCENARIO 2: Partial Overage                   │
│  ┌──────────────────────────────────────────┐ │
│  │ 1. Calculate remaining capacity:          │ │
│  │    (FUTA Limit - accumulated)             │ │
│  │ 2. Apply to remaining only                │ │
│  │ 3. Set additionalBCRSutaWages to limit   │ │
│  └──────────────────────────────────────────┘ │
│                                                 │
│  SCENARIO 3: Already Maxed                     │
│  ┌──────────────────────────────────────────┐ │
│  │ 1. Create $0 tax record                   │ │
│  │ 2. For tracking/audit purposes            │ │
│  └──────────────────────────────────────────┘ │
│                                                 │
└────────────────┬───────────────────────────────┘
                 │
                 ▼
        ┌────────────────────┐
        │   addTax()         │
        │   Create Tax DTO   │
        └────────┬───────────┘
                 │
                 ▼
        ┌────────────────────┐
        │  GtnCalculatedTax  │
        │  Data Object       │
        │  ├─ taxId          │
        │  ├─ taxGeoCode     │
        │  ├─ taxGrossWages  │
        │  ├─ taxSubject...  │
        │  ├─ taxAmount      │
        │  └─ description    │
        └────────┬───────────┘
                 │
                 ▼
        ┌────────────────────┐
        │  ADD TO LIST       │
        │  calculatedTaxes   │
        └────────┬───────────┘
                 │
    END OF FOREACH LOOP
                 │
                 ▼
           OUTPUT
┌──────────────────────────────────┐
│  Updated List<GtnCalculatedTax>  │
│  with BCR taxes added            │
└──────────────────────────────────┘
```

---

## Class Diagram

```
┌─────────────────────────────────────────────────────────────┐
│  <<Service>>                                                 │
│  SymmetryTaxCalculationServiceImpl                          │
├─────────────────────────────────────────────────────────────┤
│  - steObjectPool: STEObjectPool                             │
│  - eorEmployeeDao: EorEmployeeDao                           │
│  - invoiceService: InvoiceService                           │
│  - commonDao: CommonDao                                     │
├─────────────────────────────────────────────────────────────┤
│  + calculateTaxes(STEPayrollCalculator, GtnGrossData)       │
│      : List<GtnCalculatedTaxData>                           │
│  + calculateFLITaxes(STEPayrollCalculator, GtnGrossData)    │
│      : List<GtnCalculatedTaxData>                           │
│  - loadSutaBasedTaxes(STEPayrollCalculator, GtnGrossData)   │
│      : List<GtnCalculatedTaxData>                           │
│  - adjustForFUTACreditReduction(GtnGrossData,               │
│      List<GtnCalculatedTaxData>): void                      │
│  - adjustForFUTABCRCreditReduction(GtnGrossData,            │
│      List<GtnCalculatedTaxData>): void         ◄────────   │
│  - getRateFcrBCR(GtnGrossData, String): BigDecimal          │
│  - addTax(...): void                                        │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ uses
                         ▼
        ┌────────────────────────────────────┐
        │  <<DTO>>                            │
        │  GtnGrossData                       │
        ├────────────────────────────────────┤
        │  - eorEmployeeId: Integer           │
        │  - invoiceGroupId: Long             │
        │  - timecardHeaderId: Long           │
        │  - hasFutaTaxes: int                │
        │  - isNoBillFutaCr: int              │
        │  - isBilling: int                   │
        │  - hasStateWithFutaCreditReduction  │
        │  - additionalBCRSutaWages           │
        │  - futaSubjectWages: BigDecimal     │
        │  - additionalFuta: BigDecimal       │
        │  - fcrBCRList: List<GtnFcrBCRData>  │
        │  - applicableTaxList: Map<...>      │
        │  - stateGrossDetails: List<...>     │
        │  - deductionList: List<...>         │
        ├────────────────────────────────────┤
        │  + getters/setters for all fields   │
        └─────────────┬──────────────────────┘
                      │
                      │ contains
                      ▼
        ┌──────────────────────────────────┐
        │  <<DTO>>                          │
        │  GtnFcrBCRData                    │
        ├──────────────────────────────────┤
        │  - rateFcrBCR: BigDecimal         │
        │  - state: String                  │
        ├──────────────────────────────────┤
        │  + getRateFcrBCR(): BigDecimal    │
        │  + setRateFcrBCR(BigDecimal)      │
        │  + getState(): String             │
        │  + setState(String)               │
        └──────────────────────────────────┘


        ┌──────────────────────────────────┐
        │  <<DTO>>                          │
        │  GtnCalculatedTaxData             │
        ├──────────────────────────────────┤
        │  - taxId: String                  │
        │  - taxGeoCode: String             │
        │  - taxGrossWages: BigDecimal      │
        │  - taxGrossSubjectWages           │
        │  - taxSubjectWages: BigDecimal    │
        │  - taxAmount: BigDecimal          │
        │  - taxDescription: String         │
        │  - taxPayType: String             │
        │  - taxPercentage: BigDecimal      │
        │  - calcBy: String                 │
        │  - timecardHeaderId: Long         │
        ├──────────────────────────────────┤
        │  + getters/setters for all fields │
        └──────────────────────────────────┘
```

---

## State Machine Diagram - Wage Accumulation

```
                      START
                        │
                        ▼
          ┌─────────────────────────┐
          │  Initial State          │
          │  additionalBCRSutaWages │
          │  = $0                   │
          └─────────────┬───────────┘
                        │
                        │ Process SUTA Tax 1
                        ▼
          ┌─────────────────────────┐
          │  Check: Current +       │
          │  Accumulated < Limit?   │
          └─────────┬───────┬───────┘
                    │       │
                 YES│       │NO (Skip or Partial)
                    │       │
                    ▼       ▼
    ┌──────────────────┐  ┌──────────────────┐
    │  State: ACTIVE   │  │  State: PARTIAL  │
    │  Add Full Amount │  │  Add Prorated    │
    │  ├─ Update Wages │  │  ├─ Update Wages │
    │  ├─ Calc BCR Tax │  │  ├─ Calc BCR Tax │
    │  └─ Add Tax      │  │  └─ Add Tax      │
    └────────┬─────────┘  └────────┬─────────┘
             │                     │
             │ Process SUTA Tax 2  │
             ▼                     │
    ┌─────────────────────┐       │
    │  Check Again:       │       │
    │  Current +          │       │
    │  Accumulated < ?    │       │
    └────┬───────┬────────┘       │
         │       │                │
      YES│       │NO              │
         │       │                │
         ▼       ▼                ▼
  ┌─────────┐ ┌───────────────────────┐
  │ ACTIVE  │ │  State: MAXED_OUT     │
  │ (Loop)  │ │  Wage limit reached   │
  └────┬────┘ │  ├─ No more BCR calc  │
       │      │  ├─ Create $0 record  │
       │      │  └─ For audit only    │
       │      └───────────────────────┘
       │                  │
       │                  │ Process Any More SUTA
       │                  ▼
       │      ┌───────────────────────┐
       │      │  All Subsequent       │
       │      │  = MAXED_OUT          │
       └─────▶│  No BCR calculated    │
              └───────────────────────┘
                          │
                          ▼
                    ┌──────────┐
                    │   END    │
                    └──────────┘
```

---

## Scenario Decision Tree

```
                      SUTA Tax Encountered
                              │
                              ▼
                    ┌──────────────────────┐
                    │  Get BCR Rate        │
                    │  for State           │
                    └──────────┬───────────┘
                               │
                               ▼
                    ┌──────────────────────┐
                    │  BCR Rate > 0?       │
                    └──────┬───────┬───────┘
                           │       │
                        NO │       │ YES
                           │       │
                           ▼       ▼
                    ┌──────────┐  ┌──────────────────┐
                    │  SKIP    │  │  Check Billing   │
                    │  (Exit)  │  │  Flags           │
                    └──────────┘  └────┬──────┬──────┘
                                       │      │
                            Exclude    │      │ Include
                                       │      │
                                       ▼      ▼
                                ┌──────────┐  ┌────────────────┐
                                │  SKIP    │  │  Calculate:    │
                                │  (Exit)  │  │  Current +     │
                                └──────────┘  │  Accumulated   │
                                              └────────┬───────┘
                                                       │
                                    ┌──────────────────┼──────────────────┐
                                    │                  │                  │
                                    ▼                  ▼                  ▼
                            ┌───────────────┐  ┌──────────────┐  ┌───────────────┐
                            │  Result       │  │  Result      │  │  Result       │
                            │  < FUTA Limit │  │  > FUTA Limit│  │  Already >=   │
                            └───────┬───────┘  └──────┬───────┘  └───────┬───────┘
                                    │                 │                  │
                                    ▼                 ▼                  ▼
                            ┌───────────────┐  ┌──────────────┐  ┌───────────────┐
                            │  SCENARIO 1   │  │  SCENARIO 2  │  │  SCENARIO 3   │
                            │               │  │              │  │               │
                            │  • Add Full   │  │  • Prorate   │  │  • Zero Tax   │
                            │    Amount     │  │    Remaining │  │  • Audit Only │
                            │  • Update     │  │  • Cap at    │  │  • Track      │
                            │    Accum      │  │    Limit     │  │    Overflow   │
                            │  • Calc Tax   │  │  • Calc Tax  │  │               │
                            └───────┬───────┘  └──────┬───────┘  └───────┬───────┘
                                    │                 │                  │
                                    └─────────┬───────┴──────────────────┘
                                              │
                                              ▼
                                    ┌─────────────────┐
                                    │  Add Tax to     │
                                    │  Collection     │
                                    └─────────────────┘
```

---

## Database Interaction Flow

```
┌────────────────────────────────────────────────────────────┐
│  APPLICATION LAYER                                          │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 1. Load Tax Rates
                     ▼
┌────────────────────────────────────────────────────────────┐
│  DATABASE - Tax Configuration Tables                       │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  State_Tax_Configuration                              │ │
│  │  ├─ state_code (PK)                                   │ │
│  │  ├─ fcr_rate                                          │ │
│  │  ├─ bcr_rate ◄────────────── Retrieved                │ │
│  │  ├─ effective_date                                    │ │
│  │  └─ tax_year                                          │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 2. Populate GtnFcrBCRData List
                     ▼
┌────────────────────────────────────────────────────────────┐
│  MEMORY - GtnGrossData Object                              │
│                                                             │
│  fcrBCRList: [                                             │
│    { state: "06", rateFcrBCR: 0.003 },  // CA              │
│    { state: "36", rateFcrBCR: 0.0045 }, // NY              │
│    { state: "09", rateFcrBCR: 0.003 }   // CT              │
│  ]                                                          │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 3. Process Calculations
                     ▼
┌────────────────────────────────────────────────────────────┐
│  adjustForFUTABCRCreditReduction()                         │
│  (In-Memory Calculations)                                  │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 4. Log Events (Optional)
                     ▼
┌────────────────────────────────────────────────────────────┐
│  DATABASE - API Log Table                                  │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  API_Log                                              │ │
│  │  ├─ log_id (PK)                                       │ │
│  │  ├─ method_name                                       │ │
│  │  ├─ step                                              │ │
│  │  ├─ message                                           │ │
│  │  ├─ user_id                                           │ │
│  │  └─ timestamp                                         │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 5. Return Tax List
                     ▼
┌────────────────────────────────────────────────────────────┐
│  MEMORY - List<GtnCalculatedTaxData>                       │
│                                                             │
│  [                                                          │
│    { taxId: "06-000-0000-ER_FUTA-SUP-BCR", ... },         │
│    { taxId: "36-000-0000-ER_FUTA-SUP-BCR", ... }          │
│  ]                                                          │
└────────────────────┬───────────────────────────────────────┘
                     │
                     │ 6. Persist Tax Records
                     ▼
┌────────────────────────────────────────────────────────────┐
│  DATABASE - Payroll Tax Tables                             │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  Timecard_Tax_Detail                                  │ │
│  │  ├─ timecard_header_id (FK)                           │ │
│  │  ├─ tax_id                                            │ │
│  │  ├─ tax_geo_code                                      │ │
│  │  ├─ gross_wages                                       │ │
│  │  ├─ subject_wages                                     │ │
│  │  ├─ tax_amount ◄────── BCR tax stored here            │ │
│  │  ├─ description                                       │ │
│  │  └─ calc_method                                       │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

---

## Deployment Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│  PRODUCTION ENVIRONMENT                                           │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  Application Server (Tomcat/JBoss)                         │ │
│  │                                                              │ │
│  │  ┌────────────────────────────────────────────────────┐    │ │
│  │  │  CapsPay Application WAR                            │    │ │
│  │  │                                                      │    │ │
│  │  │  ┌──────────────────────────────────────────────┐  │    │ │
│  │  │  │  Service Layer                                │  │    │ │
│  │  │  │  • SymmetryTaxCalculationServiceImpl         │  │    │ │
│  │  │  │    - adjustForFUTABCRCreditReduction()      │  │    │ │
│  │  │  └──────────────────────────────────────────────┘  │    │ │
│  │  │                                                      │    │ │
│  │  │  ┌──────────────────────────────────────────────┐  │    │ │
│  │  │  │  External Libraries                           │  │    │ │
│  │  │  │  • Symmetry Tax Engine (STE) JAR             │  │    │ │
│  │  │  │  • Tax Data Files (Updated Annually)         │  │    │ │
│  │  │  └──────────────────────────────────────────────┘  │    │ │
│  │  │                                                      │    │ │
│  │  └──────────────────────────────────────────────────────┘    │ │
│  │                                                              │ │
│  └────────────────────────┬─────────────────────────────────────┘ │
│                           │                                       │
│                           │ JDBC/Database Calls                   │
│                           ▼                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  Database Server (SQL Server)                              │ │
│  │                                                              │ │
│  │  ┌─────────────────────────────────────────────────────┐  │ │
│  │  │  CapsPay Database                                    │  │ │
│  │  │  • State_Tax_Configuration (BCR Rates)              │  │ │
│  │  │  • Timecard_Header                                   │  │ │
│  │  │  • Timecard_Tax_Detail (Output)                     │  │ │
│  │  │  • API_Log (Audit Trail)                            │  │ │
│  │  └─────────────────────────────────────────────────────┘  │ │
│  │                                                              │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                   │
└──────────────────────────────────────────────────────────────────┘
```

---

## Monitoring and Observability Architecture

```
┌───────────────────────────────────────────────────────────────┐
│  MONITORING LAYER                                              │
├───────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │  Application Logging                                     │ │
│  │                                                           │ │
│  │  adjustForFUTABCRCreditReduction()                       │ │
│  │         │                                                 │ │
│  │         ├─► Entry Log (Employee ID, Timecard ID)        │ │
│  │         ├─► BCR Rate Retrieved (State, Rate)            │ │
│  │         ├─► Scenario Determined (1/2/3)                 │ │
│  │         ├─► Calculation Performed (Wages, Tax)          │ │
│  │         └─► Tax Record Created                          │ │
│  │                                                           │ │
│  └────────────────────┬──────────────────────────────────────┘ │
│                       │                                        │
│                       ▼                                        │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │  Database Audit Log                                      │ │
│  │  • commonDao.saveAPILog()                               │ │
│  │  • Permanent record in API_Log table                    │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │  Performance Metrics                                     │ │
│  │  • Execution time per employee                          │ │
│  │  • Number of BCR taxes calculated                       │ │
│  │  • Total BCR tax amount                                 │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │  Error Tracking                                          │ │
│  │  • NullPointerExceptions                                │ │
│  │  • Data validation errors                               │ │
│  │  • Calculation anomalies                                │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                                │
└───────────────────────────────────────────────────────────────┘
```

---

## Summary

These architecture diagrams illustrate:

1. **System Architecture**: Overall placement within the payroll system
2. **Component Interaction**: How components communicate
3. **Data Flow**: Step-by-step data transformation
4. **Class Relationships**: Object-oriented design
5. **State Management**: Wage accumulation logic
6. **Decision Logic**: Scenario determination
7. **Database Integration**: Persistence layer
8. **Deployment**: Production environment
9. **Monitoring**: Observability and logging

The `adjustForFUTABCRCreditReduction` method is a focused component within a larger tax calculation ecosystem, handling a specific regulatory requirement with well-defined inputs, processing logic, and outputs.

