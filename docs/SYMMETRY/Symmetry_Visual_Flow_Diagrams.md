# Symmetry Tax Calculation - Visual Flow Diagrams

## Table of Contents
1. [High-Level System Flow](#high-level-system-flow)
2. [Detailed Calculation Flow](#detailed-calculation-flow)
3. [Federal Tax Flow](#federal-tax-flow)
4. [State Tax Flow](#state-tax-flow)
5. [Multi-State Tax Flow](#multi-state-tax-flow)
6. [Pre-Tax Deduction Flow](#pre-tax-deduction-flow)
7. [Medicare 2 Calculation Flow](#medicare-2-calculation-flow)
8. [FUTA Credit Reduction Flow](#futa-credit-reduction-flow)
9. [Canada Tax Flow](#canada-tax-flow)
10. [Data Flow Diagrams](#data-flow-diagrams)

---

## High-Level System Flow

```
┌────────────────────────────────────────────────────────────────────────┐
│                         CAPSPAY TAX SYSTEM                              │
└────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ Invoice Group Created
                                    ▼
        ┌───────────────────────────────────────────────────┐
        │          GTN (Gross-to-Net) Service               │
        │                                                    │
        │  1. Collect timecard data                         │
        │  2. Calculate gross wages                         │
        │  3. Aggregate by location                         │
        │  4. Load employee W4 info                         │
        │  5. Load deductions                               │
        │  6. Prepare GtnGrossData                          │
        └───────────────┬───────────────────────────────────┘
                        │
                        │ GtnGrossData
                        ▼
        ┌───────────────────────────────────────────────────┐
        │     Symmetry Tax Calculation Service              │
        │                                                    │
        │  calculateTaxes(ste, gtnGrossData)                │
        └───────────────┬───────────────────────────────────┘
                        │
                        │
        ┌───────────────┴──────────────┬────────────────────┐
        │                              │                     │
        ▼                              ▼                     ▼
┌──────────────┐            ┌──────────────┐      ┌──────────────┐
│   US Taxes   │            │ Canada Taxes │      │  FLI Taxes   │
│              │            │              │      │  (NY, NJ)    │
│ calculateTaxes()          │ PayCalc API  │      │              │
└──────┬───────┘            └──────┬───────┘      └──────┬───────┘
       │                           │                      │
       │                           │                      │
       └───────────────┬───────────┴──────────────────────┘
                       │
                       │ List<GtnCalculatedTaxData>
                       ▼
        ┌───────────────────────────────────────────────────┐
        │         Save to EOR_TAX Table                     │
        │                                                    │
        │  • Employee taxes (withholding)                   │
        │  • Employer taxes (FICA, FUTA, SUTA, etc.)       │
        └───────────────┬───────────────────────────────────┘
                        │
                        ▼
        ┌───────────────────────────────────────────────────┐
        │         Generate Paycheck / Invoice               │
        │                                                    │
        │  • Net pay = Gross - Taxes - Deductions           │
        │  • Employer cost = Gross + Employer Taxes         │
        └───────────────────────────────────────────────────┘
```

---

## Detailed Calculation Flow

```
START: calculateTaxes(ste, gtnData)
│
├─► STEP 1: Initialize & Validate
│   │
│   ├─ Clear STE calculations: ste.clearPayrollCalculations()
│   ├─ Initialize tracking variables
│   ├─ Parse pay date & period
│   └─ Log calculation start
│
├─► STEP 2: Set Payroll Run Parameters
│   │
│   └─ ste.setPayrollRunParameters(payDate, periodsPerYear, periodNum)
│
├─► STEP 3: Load Federal Configuration
│   │
│   ├─ Set federal wages (regular & supplemental)
│   ├─ Set W4 parameters (filing status, exemptions, additional WH)
│   ├─ Set FICA parameters
│   ├─ Set Medicare parameters
│   ├─ Set FUTA wages
│   └─ Handle FICA/MEDI exempt wages if applicable
│
├─► STEP 4: Configure Tax Jurisdictions
│   │
│   ├─ For each work location:
│   │   └─ ste.setTaxList(locationCode, isResident, muniCode, schoolCode)
│   │
│   ├─ Add resident location
│   └─ Set nexus for state and local resident locations
│
├─► STEP 5: Set Location Wages
│   │
│   ├─ For each location gross detail:
│   │   │
│   │   ├─ Track PA wages (special handling)
│   │   ├─ Track NJ wages (special handling)
│   │   ├─ Count non-withholding states
│   │   │
│   │   ├─ If non-resident CA worker:
│   │   │   └─ Set custom SDI exclusion wage types
│   │   │
│   │   ├─ Set regular wages OR supplemental wages
│   │   │
│   │   ├─ If has SDI non-taxable portion:
│   │   │   ├─ Set taxable portion with regular wage type
│   │   │   └─ Set non-taxable portion with custom SDI wage type
│   │   │
│   │   └─ State-specific setup:
│   │       ├─ NY: Set ECET parameters
│   │       ├─ WA: Set PFML parameters
│   │       ├─ PA: Set school district & EMST
│   │       ├─ MA: Set PFML parameters
│   │       └─ WV: Set occupational fee parameters
│   │
│   └─ Continue to next location
│
├─► STEP 6: Load State Configuration
│   │
│   ├─ For each state gross detail:
│   │   │
│   │   ├─ Determine non-resident certificate status
│   │   │
│   │   ├─ Set state parameters:
│   │   │   ├─ Resident status
│   │   │   ├─ Exemption status
│   │   │   ├─ Additional withholding
│   │   │   ├─ YTD wages
│   │   │   └─ Rounding method
│   │   │
│   │   ├─ Set calculation method (annualized/flat)
│   │   │
│   │   ├─ State-specific jurisdiction setup:
│   │   │   ├─ OR: Eugene CSPT, Metro SHS, Transit
│   │   │   ├─ KY: OLF taxes
│   │   │   ├─ WA: LTI
│   │   │   ├─ VT: CCC
│   │   │   ├─ ME/DE/MN: FLI
│   │   │   └─ OH: CSD (School District)
│   │   │
│   │   ├─ Load state miscellaneous parameters
│   │   │
│   │   └─ Load SUTA/SUI/SDI/FLI wages:
│   │       ├─ Set SUTA gross wages
│   │       ├─ Set unemployment parameters
│   │       ├─ Set SDI parameters
│   │       ├─ Set FLI parameters
│   │       ├─ Set SUI parameters
│   │       └─ Set ER_SDI (NJ/PR) if applicable
│   │
│   └─ If no work in resident state:
│       └─ Set resident state parameters with zero wages
│
├─► STEP 7: Load Local Taxes
│   │
│   ├─ For each location:
│   │   │
│   │   ├─ County taxes
│   │   ├─ Percent of Payroll (POP) taxes
│   │   ├─ Head taxes
│   │   ├─ Transit taxes
│   │   ├─ Surcharge taxes
│   │   └─ Special local taxes
│   │
│   └─ Set appropriate flags (hasPopTaxes, hasHeadTaxes)
│
├─► STEP 8: Load Pre-Tax Deductions
│   │
│   ├─ Collect deductions by benefit type:
│   │   ├─ 401K, 403B, 457
│   │   ├─ S125 (Cafeteria)
│   │   ├─ HSA, FSA
│   │   ├─ Simple IRA
│   │   └─ NQDC
│   │
│   ├─ Set custom benefit types (NQDC)
│   │
│   ├─ Set federal benefits
│   │
│   └─ Prorate deductions across states:
│       │
│       ├─ Calculate total taxable wages for deduction
│       ├─ Exclude DC wages
│       ├─ Exclude non-taxable state wages
│       │
│       └─ For each taxable state:
│           │
│           ├─ Skip if PA and retirement plan (401K/403B)
│           ├─ Calculate prorated amount
│           └─ Set state benefits
│
├─► STEP 9: Calculate Taxes
│   │
│   └─ ste.calculateTaxes()
│       │
│       └─ Symmetry Tax Engine performs:
│           ├─ Apply federal withholding tables
│           ├─ Apply state withholding rules
│           ├─ Apply local tax rules
│           ├─ Calculate employer taxes
│           ├─ Apply wage bases & limits
│           ├─ Handle multi-state credits
│           └─ Calculate graduated rates
│
├─► STEP 10: Retrieve Calculated Taxes
│   │
│   ├─ Get tax calculation list from STE
│   │
│   ├─ For each tax calculation:
│   │   │
│   │   ├─ Skip if POP/HEAD/ER_EHT (processed separately)
│   │   │
│   │   ├─ Skip if SUTA-based and using PAI/Resident SUI logic
│   │   │
│   │   ├─ Extract tax ID (remove -Res/-Non/-N/A suffix)
│   │   │
│   │   ├─ Truncate location code if too long
│   │   │
│   │   ├─ Validate against applicable tax list
│   │   │
│   │   ├─ Determine pay type (REGULAR/SUPPLEMENTAL)
│   │   │
│   │   ├─ Determine calculation method (P/F/H)
│   │   │
│   │   ├─ Track special scenarios:
│   │   │   ├─ FUTA eligibility
│   │   │   ├─ FUTA credit reduction states
│   │   │   ├─ Resident vs non-resident state taxes
│   │   │   └─ Non-withholding state wages
│   │   │
│   │   └─ Create GtnCalculatedTaxData object
│   │
│   └─ Return list of calculated taxes
│
├─► STEP 11: Special Calculations (if applicable)
│   │
│   ├─ A. Medicare 2 (if wages > $200K):
│   │   ├─ Clear STE calculations
│   │   ├─ Reload federal wages with exempt handling
│   │   ├─ Set Medicare parameters
│   │   ├─ Recalculate taxes
│   │   └─ Update Medicare & Medicare 2 amounts
│   │
│   ├─ B. POP & Head Taxes (if hasPopTaxes or hasHeadTaxes):
│   │   ├─ Calculate employer taxes
│   │   ├─ Retrieve POP/HEAD taxes
│   │   ├─ Recalculate wages for POP taxes
│   │   ├─ Handle NY MCTMT zones
│   │   ├─ Check EHT thresholds
│   │   └─ Add to calculated taxes
│   │
│   ├─ C. SUTA-Based Taxes (if PAI or force SUI):
│   │   ├─ Clear STE calculations
│   │   ├─ Set tax list for SUTA state
│   │   ├─ Set state parameters
│   │   ├─ Set SUTA/SUI/SDI/FLI wages
│   │   ├─ Load pre-tax deductions
│   │   ├─ Calculate taxes
│   │   └─ Retrieve resident SUTA taxes
│   │
│   ├─ D. FUTA Credit Reduction (if applicable):
│   │   ├─ For each SUTA tax in credit reduction state:
│   │   │   ├─ Calculate additional FUTA
│   │   │   ├─ Apply to subject wages up to FUTA limit
│   │   │   └─ Add FUTA-SUP tax
│   │   │
│   │   └─ Apply BCR adjustments if applicable
│   │
│   └─ E. Washington FLI Jurisdiction Calculation (if WA):
│       └─ Get jurisdiction calculations for WA PFML
│
└─► STEP 12: Return Results
    │
    └─ Return List<GtnCalculatedTaxData>

END
```

---

## Federal Tax Flow

```
┌──────────────────────────────────────────────────────────────┐
│               FEDERAL TAX CALCULATION FLOW                    │
└──────────────────────────────────────────────────────────────┘

INPUT: Federal Wages, W4 Info, YTD Data
│
├─► Set Federal Wages
│   │
│   ├─ Regular Wages
│   │   ├─ Gross amount
│   │   ├─ Hours worked
│   │   └─ YTD FIT wages
│   │
│   ├─ Supplemental Wages (if any)
│   │   ├─ Bonus/commission amount
│   │   └─ Same YTD
│   │
│   └─ FICA/MEDI Exempt Wages (if any)
│       ├─ Custom wage type: ExcludeFICAandMEDI
│       └─ Split YTD calculations
│
├─► Set W4 Parameters
│   │
│   ├─ Filing Status
│   │   ├─ Single
│   │   ├─ Married
│   │   ├─ Head of Household
│   │   └─ Married filing separately
│   │
│   ├─ Number of Exemptions/Allowances
│   │
│   ├─ Additional Withholding
│   │
│   ├─ Exempt from FIT (Y/N)
│   │
│   └─ Round Withholding (Y/N)
│
├─► Set FICA Parameters
│   │
│   ├─ Employee FICA
│   │   ├─ Rate: 6.2%
│   │   ├─ Wage base: $160,200 (2023)
│   │   ├─ YTD FICA wages
│   │   └─ Exempt status
│   │
│   └─ Employer FICA
│       ├─ Same rate & base
│       ├─ YTD ER FICA taxes
│       └─ Employer exempt status
│
├─► Set Medicare Parameters
│   │
│   ├─ Regular Medicare
│   │   ├─ Rate: 1.45% (no wage base)
│   │   ├─ YTD Medicare wages
│   │   └─ Exempt status
│   │
│   └─ Additional Medicare (handled separately)
│       ├─ Rate: 0.9%
│       ├─ Threshold: $200,000 YTD
│       └─ Employee only
│
├─► Set FUTA Parameters
│   │
│   ├─ FUTA Gross Wages
│   │   ├─ Federal wages
│   │   ├─ YTD ER FUTA calculated on
│   │   └─ Wage base: $7,000
│   │
│   ├─ FUTA Rate
│   │   ├─ Standard: 0.6% (after 5.4% credit)
│   │   └─ Credit reduction states: higher
│   │
│   └─ Exempt Status
│
└─► Calculate Federal Taxes
    │
    └─ STE Calculates:
        │
        ├─ Federal Income Tax (FIT)
        │   ├─ Apply withholding tables
        │   ├─ Apply W4 parameters
        │   ├─ Apply additional withholding
        │   └─ Round if specified
        │
        ├─ FICA (Social Security)
        │   ├─ Employee: 6.2% up to wage base
        │   ├─ Employer: 6.2% up to wage base
        │   └─ Stop at wage base
        │
        ├─ Medicare
        │   ├─ Employee: 1.45% no limit
        │   ├─ Employer: 1.45% no limit
        │   └─ Continue without limit
        │
        └─ FUTA (Employer)
            ├─ 0.6% up to $7,000
            └─ Credit reductions if applicable

OUTPUT: Federal Tax Amounts
```

---

## State Tax Flow

```
┌──────────────────────────────────────────────────────────────┐
│                STATE TAX CALCULATION FLOW                     │
└──────────────────────────────────────────────────────────────┘

INPUT: State Wages, State W4 Info, YTD Data
│
├─► For Each State Gross Detail
│   │
│   ├─ Determine State Code (e.g., "06" for CA)
│   │
│   ├─ Check if Resident State
│   │   ├─ Yes: Resident calculation
│   │   └─ No: Non-resident calculation
│   │
│   ├─ Check Non-Resident Certificate
│   │   └─ Affects withholding method
│   │
│   └─ Proceed to state setup
│
├─► Set State Parameters
│   │
│   ├─ State W4 Information
│   │   ├─ Filing status (may differ from federal)
│   │   ├─ Exemptions/allowances
│   │   ├─ Additional withholding
│   │   └─ Exempt status
│   │
│   ├─ Resident Status
│   │   └─ Affects credit calculations
│   │
│   ├─ YTD State Wages
│   │   └─ YTD SIT taxable wages
│   │
│   ├─ Rounding Method
│   │   └─ State-specific rounding rules
│   │
│   └─ Non-Resident Certificate
│       └─ Special withholding election
│
├─► Set Calculation Method
│   │
│   ├─ Regular Pay
│   │   └─ ANNUALIZED method
│   │
│   └─ Supplemental Pay
│       ├─ FLAT method (most states)
│       └─ State-specific rates
│
├─► State-Specific Configurations
│   │
│   ├─ OREGON (41)
│   │   ├─ Eugene CSPT (if Eugene)
│   │   ├─ Multnomah Preschool (if Multnomah)
│   │   ├─ Metro SHS (if Portland metro)
│   │   └─ Transit tax (statewide)
│   │
│   ├─ KENTUCKY (21)
│   │   ├─ Cumberland County OLF
│   │   └─ Fort Wright OLF
│   │
│   ├─ WASHINGTON (53)
│   │   ├─ LTI (Long-Term Care)
│   │   └─ PFML (Paid Family Medical Leave)
│   │
│   ├─ VERMONT (50)
│   │   ├─ CCC (Child Care Contribution)
│   │   └─ ER_CCC (Employer portion)
│   │
│   ├─ MAINE (23), DELAWARE (10), MINNESOTA (27)
│   │   ├─ FLI (Family Leave Insurance)
│   │   └─ ER_FLI (Employer portion)
│   │
│   └─ OHIO (39)
│       └─ CSD (Consolidated School District)
│
├─► Load State Miscellaneous Parameters
│   │
│   ├─ County codes
│   ├─ Local resident status
│   ├─ Special withholding elections
│   └─ State-specific parameters
│
├─► Load SUTA/SUI/SDI/FLI Wages
│   │
│   ├─ SUTA (State Unemployment Tax Authority)
│   │   ├─ Set SUTA gross wages
│   │   ├─ YTD SUTA wages
│   │   ├─ SUTA rate (varies by employer)
│   │   └─ Exempt status
│   │
│   ├─ SUI (State Unemployment Insurance)
│   │   ├─ YTD SUI taxes
│   │   └─ Employee portion (rare)
│   │
│   ├─ SDI (State Disability Insurance)
│   │   ├─ CA, HI, NJ, NY, RI, PR
│   │   ├─ YTD SDI taxes
│   │   ├─ Current period SDI
│   │   └─ Exempt status
│   │
│   ├─ FLI (Family Leave Insurance)
│   │   ├─ NJ, NY, WA, MA, etc.
│   │   ├─ YTD FLI taxes
│   │   └─ Exempt status
│   │
│   └─ ER_SDI (Employer SDI)
│       ├─ NJ specific: 0.5%
│       ├─ PR specific: varies
│       └─ YTD ER SDI taxes
│
├─► Handle Special State Rules
│   │
│   ├─ CALIFORNIA (2020+)
│   │   └─ SUTA only on work state (not resident)
│   │
│   ├─ PENNSYLVANIA
│   │   └─ No 401K/403B deductions allowed
│   │
│   └─ NEW JERSEY
│       └─ Special S125 handling
│
└─► Calculate State Taxes
    │
    └─ STE Calculates:
        │
        ├─ State Income Tax (SIT)
        │   ├─ Apply state withholding tables
        │   ├─ Apply state W4 parameters
        │   ├─ Apply additional withholding
        │   └─ Apply rounding
        │
        ├─ SDI (if applicable)
        │   ├─ Employee portion
        │   └─ Wage base limits
        │
        ├─ SUI (if applicable)
        │   └─ Employee portion (rare)
        │
        ├─ FLI (if applicable)
        │   ├─ Employee portion
        │   └─ Wage base limits
        │
        ├─ ER_SUTA (Employer)
        │   ├─ Apply employer rate
        │   └─ Wage base limits
        │
        └─ ER_SDI/ER_FLI (if applicable)
            ├─ Employer portions
            └─ Wage base limits

OUTPUT: State Tax Amounts
```

---

## Multi-State Tax Flow

```
┌──────────────────────────────────────────────────────────────┐
│             MULTI-STATE TAX CALCULATION FLOW                  │
└──────────────────────────────────────────────────────────────┘

SCENARIO: Employee lives in State A, works in State A and State B

INPUT:
  Resident State: A
  Work States: A, B
  Wages in A: $3,000
  Wages in B: $2,000
  Total: $5,000

┌─────────────────────────────────────────────────────────────┐
│ STEP 1: Calculate Taxes for Each Work State                 │
└─────────────────────────────────────────────────────────────┘
│
├─► State A (Resident & Work State)
│   │
│   ├─ Calculate State A SIT on $3,000
│   │   ├─ Mark as resident calculation
│   │   ├─ Apply resident withholding rules
│   │   └─ Set isCourtesyTax = 1
│   │
│   └─ Track: resStateTaxableWages = $3,000
│
└─► State B (Non-Resident Work State)
    │
    ├─ Calculate State B SIT on $2,000
    │   ├─ Mark as non-resident calculation
    │   ├─ Apply non-resident withholding rules
    │   └─ Set isCourtesyTax = 0
    │
    └─ Track: nonresStateTaxableWages = $2,000
            nonresStateTaxAmount = State B tax

┌─────────────────────────────────────────────────────────────┐
│ STEP 2: Apply Multi-State Credits                           │
└─────────────────────────────────────────────────────────────┘
│
├─► Determine Credit Type for State A
│   │
│   ├─ CREDIT_TYPE_ALL
│   │   └─ Full credit for all taxes paid to other states
│   │
│   ├─ CREDIT_TYPE_DIFFERENCE
│   │   └─ Credit for difference if State A tax > State B tax
│   │
│   └─ CREDIT_TYPE_NONE
│       └─ No credit (resident pays both states)
│
├─► Calculate Adjusted Resident Tax
│   │
│   ├─ If CREDIT_TYPE_ALL:
│   │   └─ State A tax = Calculated tax - State B tax
│   │       └─ (Cannot be negative)
│   │
│   ├─ If CREDIT_TYPE_DIFFERENCE:
│   │   └─ State A tax = MAX(0, State A tax - State B tax)
│   │
│   └─ If CREDIT_TYPE_NONE:
│       └─ State A tax = Calculated tax (no adjustment)
│
└─► Result
    │
    ├─ State A (Resident):
    │   └─ Tax: $X (after credit)
    │
    └─ State B (Non-Resident):
        └─ Tax: $Y (no change)

┌─────────────────────────────────────────────────────────────┐
│ SPECIAL CASES                                                │
└─────────────────────────────────────────────────────────────┘

├─► Reciprocity Agreements
│   │
│   │ Example: PA ↔ MD, VA, WV, OH, NJ, IN
│   │
│   ├─ Employee withholds ONLY in resident state
│   ├─ No withholding in work state
│   └─ Employee must file certificate with work state employer
│
├─► No Income Tax States
│   │
│   │ States: AK, FL, NV, SD, TN*, TX, WA, WY (*interest/dividends only)
│   │
│   ├─ No state withholding
│   ├─ Track wages for federal purposes
│   └─ May have other taxes (transit, etc.)
│
└─► Special Multi-State Rules
    │
    ├─ NEW YORK / NEW JERSEY
    │   ├─ No reciprocity
    │   ├─ Residents pay both states
    │   └─ NY gives credit for NJ tax
    │
    ├─ CALIFORNIA
    │   ├─ No reciprocity with any state
    │   ├─ Residents taxed on worldwide income
    │   └─ Credit for taxes paid to other states
    │
    └─ OREGON / WASHINGTON
        ├─ No income tax in WA
        ├─ OR residents working in WA pay OR tax
        └─ Must track WA transit taxes separately

OUTPUT: Adjusted Tax Amounts for All States
```

---

## Pre-Tax Deduction Flow

```
┌──────────────────────────────────────────────────────────────┐
│            PRE-TAX DEDUCTION PROCESSING FLOW                  │
└──────────────────────────────────────────────────────────────┘

INPUT: Deduction List, Gross Wages, State Information
│
├─► STEP 1: Collect Deductions
│   │
│   ├─ For each deduction in deduction list:
│   │   │
│   │   ├─ Check conditions:
│   │   │   ├─ Pay period matches current period
│   │   │   ├─ Deduction not skipped (isNotTaken = 0)
│   │   │   ├─ Amount > 0
│   │   │   └─ Is pre-tax (isPreTax = 1)
│   │   │
│   │   ├─ If all conditions met:
│   │   │   ├─ Add to preTaxDeductions map
│   │   │   ├─ Group by benefit type
│   │   │   └─ Check for catch-up contributions
│   │   │
│   │   └─ Continue to next deduction
│   │
│   └─ Result: Map<BenefitType, BigDecimal>
│
├─► STEP 2: Configure Benefit Types
│   │
│   ├─ For each benefit type:
│   │   │
│   │   ├─ NQDC (Non-Qualified Deferred Comp)
│   │   │   ├─ Custom setup: Exclude from FIT only
│   │   │   ├─ setCustomBenefitType("%FIT%")
│   │   │   ├─ setCustomBenefitType("%SIT%")
│   │   │   └─ setCustomBenefitType("%CITY%")
│   │   │
│   │   └─ Other types (401K, 403B, S125, etc.)
│   │       └─ Use standard benefit type configuration
│   │
│   └─ Continue
│
├─► STEP 3: Set Federal Benefits
│   │
│   ├─ ste.setV2Benefits(TAX_CODE_FEDERAL, ...)
│   │   │
│   │   ├─ Benefit Type (401K, 403B, S125, HSA, etc.)
│   │   ├─ Current period deduction amount
│   │   ├─ YTD deductions
│   │   ├─ Contribution limits
│   │   ├─ Catch-up flag
│   │   └─ Employer contributions (if any)
│   │
│   └─ Result: Federal taxable wages reduced
│
├─► STEP 4: Prorate Deductions Across States
│   │
│   ├─ Calculate total taxable wages for deduction:
│   │   │
│   │   ├─ Start with federal wages
│   │   ├─ Subtract DC wages (special rule)
│   │   └─ Subtract non-taxable state wages
│   │   │
│   │   └─ taxableWagesForDeduction
│   │
│   ├─ For each state with taxable wages:
│   │   │
│   │   ├─ Check state exclusions:
│   │   │   │
│   │   │   ├─ PENNSYLVANIA (42)
│   │   │   │   └─ Skip: 401K, 403B, Simple IRA, NQDC
│   │   │   │       (PA does NOT allow retirement plan deductions)
│   │   │   │
│   │   │   └─ Continue if not excluded
│   │   │
│   │   ├─ Calculate prorated amount:
│   │   │   │
│   │   │   └─ partialAmount = (stateWages × totalDeduction) ÷ taxableWagesForDeduction
│   │   │       └─ Round to 2 decimals
│   │   │
│   │   ├─ Set state benefits:
│   │   │   │
│   │   │   └─ ste.setV2Benefits(stateCode + "-000-0000", ...)
│   │   │       ├─ Same benefit type
│   │   │       ├─ Prorated deduction amount
│   │   │       └─ Other parameters
│   │   │
│   │   └─ Continue to next state
│   │
│   └─ Result: Deductions allocated to each state
│
└─► STEP 5: Effect on Taxes
    │
    └─ Tax Calculation considers deductions:
        │
        ├─ Federal Taxes
        │   ├─ FIT: Reduced by all pre-tax deductions
        │   ├─ FICA: Reduced by S125, HSA, FSA only
        │   ├─ Medicare: Reduced by S125, HSA, FSA only
        │   └─ FUTA: Reduced by S125, HSA, FSA only
        │
        ├─ State Taxes
        │   ├─ SIT: Reduced by prorated deductions
        │   ├─ Exceptions:
        │   │   ├─ PA: No 401K/403B/Simple IRA
        │   │   └─ NJ: Special S125 rules
        │   └─ SDI/SUI: Usually not affected
        │
        └─ Local Taxes
            └─ Usually reduced (follow state rules)

EXAMPLE:

Gross Wages: $5,000
401K Deduction: $500 (10%)
Health Insurance (S125): $200

Work States:
  - CA: $3,000 (60%)
  - OR: $2,000 (40%)

Proration:
  - Total taxable for deduction: $5,000
  - CA 401K: $500 × ($3,000 ÷ $5,000) = $300
  - OR 401K: $500 × ($2,000 ÷ $5,000) = $200
  - CA S125: $200 × ($3,000 ÷ $5,000) = $120
  - OR S125: $200 × ($2,000 ÷ $5,000) = $80

Result:
  - Federal taxable: $5,000 - $500 - $200 = $4,300
  - FICA taxable: $5,000 - $200 = $4,800
  - CA taxable: $3,000 - $300 - $120 = $2,580
  - OR taxable: $2,000 - $200 - $80 = $1,720

OUTPUT: Reduced Taxable Wages
```

---

## Medicare 2 Calculation Flow

```
┌──────────────────────────────────────────────────────────────┐
│        ADDITIONAL MEDICARE (MEDICARE 2) CALCULATION           │
└──────────────────────────────────────────────────────────────┘

THRESHOLD: $200,000 YTD Wages
RATE: 0.9% (Employee only, no employer portion)

INPUT: Current Wages, YTD Medicare Wages, YTD FIT Wages
│
├─► STEP 1: Check Eligibility
│   │
│   ├─ Calculate total wages:
│   │   └─ totalWages = YTD Medicare + Current Federal + Current Supplemental
│   │
│   ├─ Check conditions:
│   │   ├─ totalWages >= $200,000 AND
│   │   ├─ YTD Medicare > YTD FIT AND
│   │   ├─ Not billing calculation (EOR only)
│   │   └─ Not exempt from Medicare
│   │
│   └─ If eligible: Proceed
│       If not: Skip (regular Medicare only)
│
├─► STEP 2: Recalculate Medicare
│   │
│   ├─ Clear STE calculations
│   │   └─ ste.clearPayrollCalculations()
│   │
│   ├─ Reload federal wages
│   │   │
│   │   ├─ Handle FICA/MEDI exempt wages:
│   │   │   │
│   │   │   ├─ Regular wages:
│   │   │   │   ├─ Set custom wage type for exempt
│   │   │   │   └─ Set regular wages (taxable portion)
│   │   │   │
│   │   │   └─ Supplemental wages:
│   │   │       ├─ Set custom wage type for exempt
│   │   │       └─ Set supplemental wages (taxable portion)
│   │   │
│   │   └─ Set YTD Medicare wages
│   │
│   ├─ Set Medicare parameters
│   │   ├─ Not exempt
│   │   └─ YTD Medicare taxes
│   │
│   └─ Calculate taxes
│       └─ ste.calculateTaxes()
│
└─► STEP 3: Update Tax Amounts
    │
    ├─ For each calculated tax:
    │   │
    │   ├─ If tax ID = "00-000-0000-MEDI-000":
    │   │   └─ Update amount: ste.getEmployerMedicareCalc()
    │   │       └─ Regular Medicare (1.45%)
    │   │
    │   └─ If tax ID = "00-000-0000-MEDI2-000":
    │       └─ Update amount: ste.getAdditionalMedicareCalc()
    │           └─ Additional Medicare (0.9%)
    │
    └─ Result: Two separate Medicare taxes

CALCULATION EXAMPLE:

Employee:
  YTD Medicare Wages: $195,000
  Current Pay: $10,000
  Total: $205,000

Medicare Calculation:
  ├─ First $200,000:
  │   └─ $200,000 × 1.45% = $2,900
  │
  └─ Over $200,000:
      └─ $5,000 × 0.9% = $45

Current Period:
  ├─ First $5,000 (up to threshold):
  │   └─ $5,000 × 1.45% = $72.50 (MEDI-000)
  │
  └─ Last $5,000 (over threshold):
      └─ $5,000 × 0.9% = $45.00 (MEDI2-000)

Total Current Medicare: $72.50 + $45.00 = $117.50

Employer Medicare:
  └─ $10,000 × 1.45% = $145.00 (ER_MEDI-000)
      (No additional Medicare for employer)

OUTPUT: Regular Medicare + Additional Medicare
```

---

## FUTA Credit Reduction Flow

```
┌──────────────────────────────────────────────────────────────┐
│           FUTA CREDIT REDUCTION CALCULATION                   │
└──────────────────────────────────────────────────────────────┘

BACKGROUND:
  Standard FUTA: 6.0%
  Standard Credit: 5.4%
  Effective Rate: 0.6%
  
  Credit Reduction States: States with outstanding federal loans
  Additional Tax: 0.3% to 2.1% depending on years of reduction

INPUT: SUTA Taxes, FUTA Subject Wages, FCR Rates
│
├─► STEP 1: Check Eligibility
│   │
│   ├─ Conditions:
│   │   ├─ Has FUTA taxes (gtnData.hasFutaTaxes == 1)
│   │   ├─ Has credit reduction states
│   │   └─ Not excluded from billing FCR
│   │
│   └─ If eligible: Proceed
│
├─► STEP 2: Process Each SUTA Tax
│   │
│   ├─ Filter calculated taxes:
│   │   └─ Get all taxes ending with "-000-0000-ER_SUTA-000"
│   │
│   └─ For each SUTA tax:
│       │
│       ├─ Extract state code (first 2 characters)
│       │
│       ├─ Get FCR rate for state
│       │   └─ fcrRate = getRateFcr(gtnData, stateCode)
│       │
│       ├─ If fcrRate > 0: Apply credit reduction
│       │
│       └─ Continue to next SUTA tax
│
├─► STEP 3: Calculate Additional FUTA
│   │
│   ├─ SCENARIO A: Not at FUTA limit
│   │   │
│   │   ├─ Check:
│   │   │   └─ additionalSutaWages + currentSutaWages < futaSubjectWages
│   │   │
│   │   ├─ Calculate:
│   │   │   ├─ additionalFuta = currentSutaWages × fcrRate
│   │   │   └─ additionalSutaWages += currentSutaWages
│   │   │
│   │   └─ Add FUTA-SUP tax:
│   │       ├─ Tax ID: {StateCode}-000-0000-ER_FUTA-SUP
│   │       ├─ Gross wages: Same as SUTA
│   │       ├─ Subject wages: Same as SUTA
│   │       └─ Tax amount: additionalFuta
│   │
│   ├─ SCENARIO B: Partial (reaching FUTA limit)
│   │   │
│   │   ├─ Check:
│   │   │   └─ additionalSutaWages < futaSubjectWages
│   │   │   └─ BUT additionalSutaWages + currentSutaWages >= futaSubjectWages
│   │   │
│   │   ├─ Calculate:
│   │   │   ├─ remainingWages = futaSubjectWages - additionalSutaWages
│   │   │   ├─ additionalFuta = remainingWages × fcrRate
│   │   │   └─ additionalSutaWages = futaSubjectWages (maxed out)
│   │   │
│   │   └─ Add FUTA-SUP tax:
│   │       ├─ Subject wages: remainingWages only
│   │       └─ Tax amount: additionalFuta
│   │
│   └─ SCENARIO C: Already maxed out
│       │
│       ├─ Check:
│       │   └─ additionalSutaWages >= futaSubjectWages
│       │
│       └─ Add FUTA-SUP tax:
│           ├─ Subject wages: $0
│           └─ Tax amount: $0
│
├─► STEP 4: Apply BCR (Benefit Cost Ratio) Adjustments
│   │
│   ├─ Similar logic to FCR
│   ├─ Different rates (fcrBCR)
│   ├─ Tax ID: {StateCode}-000-0000-ER_FUTA-SUP-BCR
│   └─ Separate tracking: additionalBCRSutaWages
│
└─► STEP 5: Add to Tax List
    │
    └─ addTax(calculatedTaxes, taxData)

CALCULATION EXAMPLE:

Employee works in California (FCR state)
  FUTA subject wages: $7,000
  CA wages: $8,000 (but only $7,000 subject to FUTA)
  CA SUTA: Already calculated
  FCR rate: 0.3% (one year reduction)

Calculation:
  Base FUTA: $7,000 × 0.6% = $42.00 (already calculated)
  Additional FUTA (FCR): $7,000 × 0.3% = $21.00
  
Tax Records:
  1. 00-000-0000-ER_FUTA-000
     Amount: $42.00
     
  2. 06-000-0000-ER_FUTA-SUP
     Amount: $21.00
     Description: "FUTA Supplemental - CA"
  
Total FUTA: $42.00 + $21.00 = $63.00

CREDIT REDUCTION STATES (varies by year):
  - California
  - Connecticut
  - Illinois
  - New York
  - Virgin Islands
  
  (Check annually with DOL)

OUTPUT: Additional FUTA Tax Records
```

---

## Canada Tax Flow

```
┌──────────────────────────────────────────────────────────────┐
│              CANADA TAX CALCULATION FLOW                      │
└──────────────────────────────────────────────────────────────┘

SERVICE: PayCalcServiceImpl
METHOD: calculateCanadaTaxes(invoiceGroupId, userId)
API: Symmetry PayCalc API

INPUT: Invoice Group ID
│
├─► STEP 1: Load Canada Taxable Gross
│   │
│   ├─ Query: payCalcDAO.getCanadaTaxableGrossList(invGrpId)
│   │
│   ├─ Returns: List<PayCalcGrossWagesDTO>
│   │   ├─ Employee ID
│   │   ├─ Pay date
│   │   ├─ Pay frequency
│   │   ├─ Location code (province)
│   │   ├─ Tax type (federal + provincial)
│   │   ├─ Gross wages
│   │   ├─ Hours
│   │   ├─ MTD/QTD/YTD wages
│   │   └─ Country = "CA"
│   │
│   └─ If no data: Return true (no Canada employees)
│
├─► STEP 2: Get Currency Exchange Rate
│   │
│   ├─ Query: payCalcDAO.getCurrencyExchangeRate("USD", "CAD")
│   │
│   ├─ Returns: Exchange rate (e.g., 1.35 CAD per USD)
│   │
│   └─ Default to 1.0 if not found
│
├─► STEP 3: Load Jurisdiction Data
│   │
│   ├─ Federal Jurisdiction:
│   │   ├─ Tax ID: CA-000-0000-FIT-000
│   │   └─ Load parameters for federal tax
│   │
│   ├─ Provincial Jurisdiction:
│   │   ├─ Tax ID: CA-{PROV}-0000-PIT-000
│   │   └─ Load parameters for province
│   │
│   └─ If jurisdiction data missing:
│       ├─ Log error
│       ├─ Save invoice message
│       └─ Return false
│
├─► STEP 4: Build PayCalc Request
│   │
│   ├─ For each employee:
│   │   │
│   │   ├─ Encode employee ID (XOR obfuscation)
│   │   │
│   │   ├─ Set payroll run parameters:
│   │   │   ├─ Pay date
│   │   │   ├─ Pay periods per year
│   │   │   │   ├─ Weekly: 52
│   │   │   │   ├─ Bi-weekly: 26
│   │   │   │   ├─ Semi-monthly: 24
│   │   │   │   ├─ Monthly: 12
│   │   │   │   ├─ Quarterly: 4
│   │   │   │   ├─ Daily: 365
│   │   │   │   ├─ Annually: 1
│   │   │   │   └─ Semi-annually: 2
│   │   │   └─ Pay period number
│   │   │
│   │   ├─ Set wages:
│   │   │   │
│   │   │   ├─ Federal Wage:
│   │   │   │   ├─ Location: CA-000-0000 (federal)
│   │   │   │   ├─ Wage type: Regular
│   │   │   │   ├─ Hours: Total hours
│   │   │   │   ├─ Gross wages: Total × exchangeRate
│   │   │   │   ├─ MTD wages: MTD × exchangeRate
│   │   │   │   ├─ QTD wages: QTD × exchangeRate
│   │   │   │   ├─ YTD wages: YTD × exchangeRate
│   │   │   │   ├─ Calc method: ANNUALIZED
│   │   │   │   └─ Has nexus: false
│   │   │   │
│   │   │   └─ Provincial Wage:
│   │   │       ├─ Location: Province code
│   │   │       ├─ Same wage data
│   │   │       └─ Has nexus: false
│   │   │
│   │   ├─ Set tax jurisdiction parameters:
│   │   │   │
│   │   │   ├─ Federal Tax:
│   │   │   │   ├─ Tax ID: CA-000-0000-FIT-000
│   │   │   │   ├─ Location: CA-000-0000
│   │   │   │   ├─ Exempt: false
│   │   │   │   ├─ Resident: false
│   │   │   │   ├─ YTD WH: 0
│   │   │   │   ├─ Round result: No
│   │   │   │   ├─ Miscellaneous parameters:
│   │   │   │   │   └─ From jurisdiction_data table
│   │   │   │   └─ Override rate/base: 0
│   │   │   │
│   │   │   └─ Provincial Tax:
│   │   │       ├─ Tax ID: Province tax ID
│   │   │       ├─ Location: Province code
│   │   │       ├─ Same parameters
│   │   │       └─ Miscellaneous parameters:
│   │   │           └─ From jurisdiction_data table
│   │   │
│   │   └─ Add to PayCalc request list
│   │
│   └─ Create PayCalcRequestWrapper
│
├─► STEP 5: Call Symmetry PayCalc API
│   │
│   ├─ Endpoint: {STE_ENDPOINT_URL}/payCalc
│   │
│   ├─ Headers:
│   │   ├─ Authorization: {STE_API_KEY}
│   │   └─ Content-Type: application/json
│   │
│   ├─ Body: PayCalcRequestWrapper (JSON)
│   │
│   ├─ Method: POST
│   │
│   └─ Returns: PayCalc Response (JSON)
│
├─► STEP 6: Process PayCalc Response
│   │
│   ├─ Parse response: PayCalcResponseDto
│   │
│   ├─ For each PayCalc result:
│   │   │
│   │   ├─ Decode employee ID
│   │   │
│   │   ├─ For each tax calculation:
│   │   │   │
│   │   │   ├─ Extract tax data:
│   │   │   │   ├─ Tax amount
│   │   │   │   ├─ Subject wages
│   │   │   │   ├─ Gross wages
│   │   │   │   ├─ Tax rate
│   │   │   │   └─ Location code
│   │   │   │
│   │   │   ├─ Convert CAD to USD:
│   │   │   │   └─ Divide by exchange rate
│   │   │   │
│   │   │   ├─ Determine tax type:
│   │   │   │   ├─ Federal: CA-000-0000-FIT-000
│   │   │   │   └─ Provincial: Province tax ID
│   │   │   │
│   │   │   ├─ Get tax type ID from database
│   │   │   │
│   │   │   ├─ Get timecard header ID
│   │   │   │
│   │   │   ├─ Create EorTax object:
│   │   │   │   ├─ Amount: USD amount
│   │   │   │   ├─ Taxable amount: USD subject wages
│   │   │   │   ├─ Amount calculated on: USD gross wages
│   │   │   │   ├─ Tax rate: From response
│   │   │   │   ├─ Geo code: "00-000-0000"
│   │   │   │   ├─ Pay year month: From pay date
│   │   │   │   ├─ Country: "CA"
│   │   │   │   ├─ Tax type: Federal or Provincial
│   │   │   │   ├─ Tax type ID: From database
│   │   │   │   ├─ Timecard header ID: From gross data
│   │   │   │   ├─ State: Province code or empty
│   │   │   │   ├─ Is employee tax: 1
│   │   │   │   ├─ Is supplemental pay: 0
│   │   │   │   ├─ Is pending: 0
│   │   │   │   ├─ Deleted: 0
│   │   │   │   └─ Update user: userId
│   │   │   │
│   │   │   └─ Save: gtnCalculationDao.saveOrUpdateEorTaxes(eorTax)
│   │   │
│   │   └─ Continue to next tax
│   │
│   └─ Continue to next employee
│
├─► STEP 7: Reduce US Taxes
│   │
│   ├─ Call: reduceUSTaxBasedOnCanada(invGrpId, userId)
│   │
│   ├─ Purpose: Adjust US Federal and State taxes
│   │   └─ For Canada income earned
│   │
│   ├─ Logic:
│   │   ├─ Calculate total Canada income
│   │   ├─ Reduce US taxable wages
│   │   └─ Apply foreign tax credits
│   │
│   └─ Update EOR_TAX records
│
└─► STEP 8: Return Success
    │
    └─ Return true

CANADA TAX TYPES:

Federal:
  - CA-000-0000-FIT-000: Canada Federal Income Tax
  - CPP (Canada Pension Plan)
  - EI (Employment Insurance)

Provincial:
  - CA-AB-0000-PIT-000: Alberta
  - CA-BC-0000-PIT-000: British Columbia
  - CA-MB-0000-PIT-000: Manitoba
  - CA-NB-0000-PIT-000: New Brunswick
  - CA-NL-0000-PIT-000: Newfoundland & Labrador
  - CA-NS-0000-PIT-000: Nova Scotia
  - CA-ON-0000-PIT-000: Ontario
  - CA-PE-0000-PIT-000: Prince Edward Island
  - CA-QC-0000-PIT-000: Quebec
  - CA-SK-0000-PIT-000: Saskatchewan
  - CA-NT-0000-PIT-000: Northwest Territories
  - CA-NU-0000-PIT-000: Nunavut
  - CA-YT-0000-PIT-000: Yukon

EXAMPLE:

Employee in Ontario:
  Gross: $5,000 CAD
  Exchange rate: 1.35
  US equivalent: $3,703.70

PayCalc Request (in CAD):
  Federal wages: $5,000
  Ontario wages: $5,000

PayCalc Response (in CAD):
  Federal tax: $750
  Ontario tax: $250
  CPP: $200
  EI: $75

Convert to USD:
  Federal tax: $750 ÷ 1.35 = $555.56
  Ontario tax: $250 ÷ 1.35 = $185.19
  CPP: $200 ÷ 1.35 = $148.15
  EI: $75 ÷ 1.35 = $55.56

Save to EOR_TAX:
  - CA-000-0000-FIT-000: $555.56
  - CA-ON-0000-PIT-000: $185.19
  - (CPP and EI handled separately)

OUTPUT: Canada Tax Records in EOR_TAX (USD)
```

---

## Data Flow Diagrams

### Overall Data Flow
```
┌─────────────┐
│  Timecard   │
│   Submitted │
└──────┬──────┘
       │
       ▼
┌─────────────────────┐
│  GTN Service        │
│  • Load timecard    │
│  • Calculate gross  │
│  • Load W4          │
│  • Load deductions  │
└──────┬──────────────┘
       │
       │ GtnGrossData
       ▼
┌─────────────────────────────┐
│  Symmetry Tax Service       │
│  • Get STE from pool        │
│  • Configure parameters     │
│  • Load wages               │
│  • Load deductions          │
│  • Calculate taxes          │
│  • Retrieve results         │
└──────┬──────────────────────┘
       │
       │ List<GtnCalculatedTaxData>
       ▼
┌─────────────────────┐
│  EOR_TAX Table      │
│  • Save taxes       │
│  • Employee taxes   │
│  • Employer taxes   │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Invoice/Check      │
│  • Calculate net    │
│  • Generate docs    │
└─────────────────────┘
```

---

**Version:** 1.0  
**Last Updated:** April 13, 2026  
**Document Owner:** Payroll Development Team

