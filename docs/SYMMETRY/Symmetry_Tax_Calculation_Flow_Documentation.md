# Symmetry Tax Calculation - Flow and Architecture Documentation

## Overview
The Symmetry Tax Engine (STE) is a third-party tax calculation service integrated into the CapsPay system to calculate federal, state, and local payroll taxes for employees across the United States and Canada. The system handles complex multi-state tax scenarios, pre-tax deductions, FICA/Medicare calculations, SUTA/SUI/SDI/FLI taxes, and various specialized local taxes.

## Location
**Main Service Files:**
- **Interface:** `com.capspay.service.symmetry.SymmetryTaxCalculationService.java`
- **Implementation:** `com.capspay.service.symmetry.impl.SymmetryTaxCalculationServiceImpl.java` (4045 lines)
- **Canada Tax Service:** `com.capspay.service.symmetry.impl.PayCalcServiceImpl.java` (497 lines)
- **Address Verification:** `com.capspay.service.symmetry.SymmetryAddressVerificationService.java`

**Key Package:** `com.capspay.service.symmetry`

## Purpose
The Symmetry Tax Calculation Service provides:
1. **Multi-Jurisdiction Tax Calculation** - Handles employees working in multiple states/localities
2. **Federal Tax Computation** - FIT, FICA, Medicare, Medicare 2, FUTA
3. **State Tax Computation** - SIT, SUTA, SUI, SDI, FLI for all 50 states + DC + Puerto Rico
4. **Local Tax Computation** - City, county, school district, transit, and special taxes
5. **Pre-Tax Deduction Processing** - 401K, 403B, S125, HSA, FSA deductions
6. **Canada Tax Calculation** - Federal and provincial taxes for Canadian employees
7. **Credit Adjustments** - FUTA credit reductions, state tax credits

---

## High-Level Architecture

### Component Diagram
```
┌───────────────────────────────────────────────────────────────────┐
│                    CapsPay Tax Calculation System                  │
├───────────────────────────────────────────────────────────────────┤
│                                                                    │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │         GTN (Gross-to-Net) Calculation Service              │ │
│  │  • Collects gross wages from timecard                       │ │
│  │  • Aggregates wages by location                             │ │
│  │  • Determines applicable tax jurisdictions                  │ │
│  │  • Prepares wage/deduction data                             │ │
│  └────────────────────┬────────────────────────────────────────┘ │
│                       │                                            │
│                       ▼                                            │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │     SymmetryTaxCalculationService (Main Entry Point)        │ │
│  │                                                              │ │
│  │  Public Methods:                                             │ │
│  │  • calculateTaxes(STEPayrollCalculator, GtnGrossData)       │ │
│  │  • calculateFLITaxes(STEPayrollCalculator, GtnGrossData)    │ │
│  └────────────────────┬────────────────────────────────────────┘ │
│                       │                                            │
│                       ▼                                            │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │         Symmetry Tax Engine (STE) - Third Party             │ │
│  │  Package: com.symmetry.ste.*                                │ │
│  │                                                              │ │
│  │  • STEPayrollCalculator (main calculation engine)           │ │
│  │  • STEObjectPool (manages STE instances)                    │ │
│  │  • Tax calculation algorithms                               │ │
│  │  • Jurisdiction rules engine                                │ │
│  └────────────────────┬────────────────────────────────────────┘ │
│                       │                                            │
│                       ▼                                            │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │              Tax Results Retrieval & Processing              │ │
│  │                                                              │ │
│  │  • retrieveTaxes()                                           │ │
│  │  • retrievePopAndHeadTaxes()                                 │ │
│  │  • retrieveEmployeeResSutaTaxes()                            │ │
│  │  • retrieveFLITaxes()                                        │ │
│  └────────────────────┬────────────────────────────────────────┘ │
│                       │                                            │
│                       ▼                                            │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │         Tax Adjustments & Post-Processing                    │ │
│  │                                                              │ │
│  │  • FUTA Credit Reduction                                     │ │
│  │  • FUTA BCR Credit Reduction                                 │ │
│  │  • Medicare 2 (Additional Medicare) Calculation              │ │
│  │  • State tax credits                                         │ │
│  └────────────────────┬────────────────────────────────────────┘ │
│                       │                                            │
│                       ▼                                            │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │             Save to Database (EOR_TAX Table)                 │ │
│  │                                                              │ │
│  │  Returns: List<GtnCalculatedTaxData>                         │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                    │
└───────────────────────────────────────────────────────────────────┘
```

---

## Overall Data Flow

### Main Tax Calculation Flow
```
┌─────────────────────────────┐
│    Invoice Group Created    │
│  (Timecard submitted for    │
│   payroll processing)       │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│   GTN Service Initiated     │
│                             │
│  • Load timecard data       │
│  • Calculate gross wages    │
│  • Aggregate by location    │
│  • Load employee W4 info    │
│  • Load deductions          │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Determine Tax Jurisdictions│
│                             │
│  • Work locations           │
│  • Resident location        │
│  • Nexus determination      │
│  • Tax type applicability   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│ Prepare GtnGrossData Object │
│                             │
│  Contains:                  │
│  • Federal wages & YTDs     │
│  • State wages by location  │
│  • Deduction details        │
│  • Employee W4 parameters   │
│  • Exemption flags          │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│   Get STE Calculator from   │
│       STEObjectPool         │
│                             │
│  ste = steObjectPool.get()  │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│ Call calculateTaxes() method│
│                             │
│  calculateTaxes(ste,        │
│     gtnGrossData)           │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────────────────────────────────────────┐
│              SYMMETRY TAX ENGINE PROCESSING                      │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 1: Clear Previous Calculations                       │ │
│  │  ste.clearPayrollCalculations()                            │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 2: Set Payroll Run Parameters                        │ │
│  │  • Pay date                                                 │ │
│  │  • Pay frequency (periods per year)                         │ │
│  │  • Pay period number                                        │ │
│  │  ste.setPayrollRunParameters(date, periods, periodNum)     │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 3: Load Federal Wages & Parameters                   │ │
│  │  loadFederalWagesAndParms()                                │ │
│  │  • Federal wages (regular & supplemental)                  │ │
│  │  • YTD wages & taxes                                        │ │
│  │  • W4 filing status & exemptions                            │ │
│  │  • Additional withholding                                   │ │
│  │  • FICA, Medicare, FUTA parameters                          │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 4: Set Tax List for All Jurisdictions                │ │
│  │  For each work location:                                    │ │
│  │    ste.setTaxList(locationCode, isResident,                │ │
│  │      municipalityCode, schoolDistrictCode)                 │ │
│  │  Also set resident location                                 │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 5: Set Wages for Each Location                       │ │
│  │  For each location:                                         │
│  │    ste.setWages(locationCode, wageType, hours,             │ │
│  │      wages, mtd, qtd, ytd)                                 │ │
│  │  • Handle regular vs supplemental                          │ │
│  │  • Handle SDI exempt wages (CA specific)                   │ │
│  │  • Handle FICA/MEDI exempt wages                            │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 6: Load State Wages & Parameters                     │ │
│  │  loadStateWagesAndParms()                                  │ │
│  │  For each state:                                            │ │
│  │    • State parameters (resident, exempt, rounding)          │ │
│  │    • State W4 information                                   │ │
│  │    • Additional state withholding                           │ │
│  │    • YTD state wages & taxes                                │ │
│  │    • Calculation method (annualized/flat)                   │ │
│  │    • SUTA/SUI/SDI/FLI wages                                 │ │
│  │    • State-specific parameters (PA, NY, OR, etc.)          │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 7: Load Local Taxes                                  │ │
│  │  loadLocalTaxes()                                          │ │
│  │  • City taxes                                               │ │
│  │  • County taxes                                             │ │
│  │  • School district taxes (PA, OH)                          │ │
│  │  • Transit taxes (OR)                                       │ │
│  │  • Special local taxes (NY MCTMT, etc.)                    │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 8: Load Pre-Tax Deductions                           │ │
│  │  loadPreTaxDeductions()                                    │ │
│  │  • 401K, 403B, 457                                          │ │
│  │  • S125 (cafeteria plans)                                   │ │
│  │  • HSA, FSA                                                 │ │
│  │  • Simple IRA, NQDC                                         │ │
│  │  • Prorate across states based on wages                     │ │
│  │  • State-specific exclusions (PA, NJ)                      │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 9: Calculate Taxes                                   │ │
│  │  ste.calculateTaxes()                                      │ │
│  │                                                             │ │
│  │  STE Engine performs:                                       │ │
│  │  • Apply all tax rules & rates                             │ │
│  │  • Calculate withholding amounts                            │ │
│  │  • Apply wage bases & limits                               │ │
│  │  • Calculate employer taxes                                 │ │
│  │  • Handle multi-state credits                              │ │
│  └────────────────────────────────────────────────────────────┘ │
│           │                                                       │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  STEP 10: Retrieve Calculated Taxes                        │ │
│  │  retrieveTaxes()                                           │ │
│  │  • Get tax calculation list from STE                        │ │
│  │  • Filter applicable taxes                                  │ │
│  │  • Map to GtnCalculatedTaxData                             │ │
│  │  • Apply business logic adjustments                         │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
└──────────┬───────────────────────────────────────────────────────┘
           │
           ▼
┌─────────────────────────────┐
│   Special Calculations      │
│                             │
│  If applicable:             │
│  • Medicare 2 (over $200K)  │
│  • POP & Head taxes         │
│  • SUTA-based taxes (PAI)   │
│  • FLI taxes (NY, NJ, etc.) │
│  • FUTA credit reductions   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Return Tax Results         │
│                             │
│  List<GtnCalculatedTaxData> │
│                             │
│  Each contains:             │
│  • Tax ID                   │
│  • Geo code                 │
│  • Gross wages              │
│  • Subject wages            │
│  • Tax amount               │
│  • Description              │
│  • Calculation method       │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│   Save to EOR_TAX Table     │
│   (via GTN Service)         │
└─────────────────────────────┘
```

---

## Detailed Step-by-Step Flow

### Step 1: Entry Point - calculateTaxes()

**Method Signature:**
```java
public List<GtnCalculatedTaxData> calculateTaxes(
    STEPayrollCalculator ste, 
    GtnGrossData gtnData
) throws STEException
```

**Purpose:** Main entry point for US tax calculation

**Parameters:**
- `ste`: Symmetry Tax Engine calculator instance (from object pool)
- `gtnData`: Aggregated gross data with employee, wage, and deduction information

**Returns:** List of calculated taxes for all jurisdictions

**Key Variables Initialized:**
```java
Integer eorEmpId = gtnData.getEorEmployeeId();
Long invoiceGroupId = gtnData.getInvoiceGroupId();
List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<>();
Date convertedPayDate = DateUtil.parseDate(gtnData.getPayDate());
int period = payPeriodNumber; // Derived from work period
```

**Lines:** 85-534

---

### Step 2: Clear Previous Calculations

```java
ste.clearPayrollCalculations(); // Clear employee level fields
```

**Purpose:** Reset STE calculator state for new calculation

**Also Initializes:**
```java
gtnData.setIsNoWorkInResidentState(1);
gtnData.setIsNoWorkInResidentLocality(1);
gtnData.setTotalPaWages(BigDecimal.ZERO);
gtnData.setTotalNjWages(BigDecimal.ZERO);
gtnData.setCaSDIExemptWages(BigDecimal.ZERO);
```

**Lines:** 97-108

---

### Step 3: Set Payroll Run Parameters

```java
ste.setPayrollRunParameters(
    convertedPayDate,                           // Pay date
    getAnnualPeriods(gtnData.getPayFrequncey()), // Periods per year
    period                                       // Period number
);
```

**Pay Frequency Mapping:**
| Frequency | Periods/Year |
|-----------|--------------|
| Weekly | 52 |
| Bi-weekly | 26 |
| Semi-monthly | 24 |
| Monthly | 12 |
| Quarterly | 4 |
| Annually | 1 |

**Lines:** 137

---

### Step 4: Load Federal Wages & Parameters

**Method:** `loadFederalWagesAndParms(ste, gtnData)`

**Sub-Steps:**

#### 4.1: Set Federal Wages
```java
// Regular wages
ste.setWages(TAX_CODE_FEDERAL, WageType.REGULAR,
    getHours(gtnData.getFedHours()),
    getMoney(gtnData.getFedWages()),
    Money.zero(),  // MTD
    Money.zero(),  // QTD
    getMoney(gtnData.getYtdFitWages())
);

// Supplemental wages (if applicable)
ste.setWages(TAX_CODE_FEDERAL, WageType.SUPPLEMENTAL,
    new Hours(0.00),
    getMoney(gtnData.getFedSupplementalWages()),
    Money.zero(), Money.zero(),
    getMoney(gtnData.getYtdFitWages())
);
```

#### 4.2: Set Federal Parameters
```java
ste.setFederalParameters(
    gtnData.getIsExemptFwt() == 1 || gtnData.getIsExemptW4Fwt() == 1, // Exempt
    gtnData.getFilingStatus(), // FederalFilingStatus enum
    gtnData.getNumberExemptions(), // Number of exemptions
    gtnData.getIsRoundFwt() == 1, // Round withholding
    getMoney(gtnData.getAdditionalWh()), // Additional withholding
    getMoney(gtnData.getYtdFitTaxes()), // YTD FIT taxes
    Money.zero() // Most recent withholding
);
```

#### 4.3: Handle FICA/Medicare Exempt Wages
If there are non-taxable FICA/MEDI wages:
```java
WageType fica = ste.setCustomWageType(
    new WageType("ExcludeFICAandMEDI", 100), 
    "00-000-0000-FICA-000"
);
ste.setWages(TAX_CODE_FEDERAL, fica, hours, wages, mtd, qtd, ytd);

// Same for MEDI, ER_FICA, ER_MEDI
```

#### 4.4: Set FICA Parameters
```java
ste.setFICAParameters(
    gtnData.getIsExemptFica() == 1, // Employee exempt
    gtnData.getIsExemptFicaEmployer() == 1, // Employer exempt
    getMoney(gtnData.getYtdFicaTaxes()), // YTD FICA
    getMoney(gtnData.getYtdErFicaTaxes()), // YTD ER FICA
    false // Auto adjust
);
```

#### 4.5: Set Medicare Parameters
```java
ste.setMedicareParameters(
    gtnData.getIsExemptMedi() == 1, // Exempt
    getMoney(gtnData.getYtdMediTaxes()) // YTD Medicare
);
```

#### 4.6: Set FUTA Wages
```java
ste.setWages(TAX_CODE_FEDERAL, WageType.FUTA_GROSS_WAGES,
    getHours(gtnData.getFedHours()),
    getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())),
    Money.zero(), Money.zero(),
    getMoney(gtnData.getYtdErFutaCalculatedOn())
);

ste.setUnemployment(TAX_CODE_FEDERAL,
    new Rate(gtnData.getFutaRate()), // FUTA rate
    false // Not exempt
);
```

**Lines:** 1862-2046

---

### Step 5: Set Tax List for All Jurisdictions

**Purpose:** Tell STE which tax jurisdictions to calculate

```java
List<GtnGrossDataDetail> locationGrossDetails = gtnData.getLocationGrossDetails();

// For each work location
for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
    ste.setTaxList(
        locationGrossDetail.getLocationCode(),      // e.g., "06-037-0000"
        gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()),
        locationGrossDetail.getMunicipalityCode(),  // City code
        locationGrossDetail.getSchoolDistrictCode() // School district
    );
}

// Also add resident location
ste.setTaxList(
    gtnData.getResLocationCode(), 
    true,  // Is resident
    gtnData.getResMunicipalityCode(),
    gtnData.getResSchoolDistrictCode()
);
```

**Lines:** 143-168

---

### Step 6: Set Nexus

**Purpose:** Establish employer's nexus (tax presence) in jurisdictions

```java
// State resident location
ste.setNexus(gtnData.getResStateCode(), true);

// Local resident location  
ste.setNexus(gtnData.getResLocationCode(), true);
```

**Lines:** 172-175

---

### Step 7: Set Wages for Each Location

**Purpose:** Allocate wages to specific work locations

```java
for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
    String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);
    boolean isResState = locationStateCode.equals(gtnData.getResStateCode());
    
    // Pennsylvania wages tracking
    if ("42".equals(locationStateCode)) {
        gtnData.setTotalPaWages(
            gtnData.getTotalPaWages().add(locationGrossDetail.getWages())
        );
    }
    // New Jersey wages tracking
    else if ("34".equals(locationStateCode)) {
        gtnData.setTotalNjWages(
            gtnData.getTotalNjWages().add(locationGrossDetail.getWages())
        );
    }
    
    // Count non-withholding states
    if (!GtnServiceHelper.stateHasSwt(locationStateCode)) {
        gtnData.setNumberOfNonWhStates(gtnData.getNumberOfNonWhStates() + 1);
        gtnData.setTotalNonTaxableStateWages(
            gtnData.getTotalNonTaxableStateWages().add(locationGrossDetail.getWages())
        );
    }
}
```

#### 7.1: Handle SDI Exempt Wages (California Non-Residents)

```java
// Non-resident CA wages need special SDI handling
if (!gtnData.getResStateCode().equals("06")) {
    WageType excludeSDI = new WageType("Exclude SDI", 110);
    WageType excludeSDIBonus = new WageType("Exclude SDI Bonus", 111);
    
    String[] excludeSDITaxIDs = {
        "06-000-0000-SDI-000", 
        "%-ER_SUTA-%", 
        "%-ER_FUTA-%",
        "34-000-0000-SUI-000", 
        "34-000-0000-FLI-000", 
        "34-000-0000-SDI-000", 
        "34-000-0000-ER_SDI-001"
    };
    
    // For CA work locations of non-residents
    if (locationStateCode.equals("06")) {
        ste.setCustomWageType(excludeSDI, excludeSDITaxIDs);
    }
}
```

#### 7.2: Set Regular Wages
```java
if (locationGrossDetail.getIsSupplementalPay() == 0) {
    ste.setWages(
        locationGrossDetail.getLocationCode(),
        WageType.REGULAR,
        getHours(locationGrossDetail.getHours()),
        getMoney(locationGrossDetail.getWages()),
        Money.zero(),  // MTD
        Money.zero(),  // QTD
        Money.zero()   // YTD
    );
}
```

#### 7.3: Set Supplemental Wages
```java
else {
    gtnData.setIsSupplementalPay(1);
    ste.setWages(
        locationGrossDetail.getLocationCode(),
        WageType.SUPPLEMENTAL,
        getHours(locationGrossDetail.getHours()),
        getMoney(locationGrossDetail.getWages()),
        Money.zero(), Money.zero(), Money.zero()
    );
}
```

#### 7.4: Handle SDI Non-Taxable Portions
```java
if (locationGrossDetail.getNonTaxableSDIValue().compareTo(BigDecimal.ZERO) > 0) {
    // Set taxable portion
    ste.setWages(locationCode, WageType.REGULAR,
        hours, 
        getMoney(wages.subtract(nonTaxableSDI)),
        mtd, qtd, ytd
    );
    
    // Set non-taxable SDI portion with custom wage type
    WageType sdi = ste.setCustomWageType(
        new WageType("ExcludeSDI", 101), 
        "%-000-0000-SDI-000"
    );
    ste.setWages(locationCode, sdi, hours,
        getMoney(nonTaxableSDI), mtd, qtd, ytd
    );
}
```

#### 7.5: State-Specific Setup

**New York - ECET:**
```java
if (locationStateCode.equals("36")) {
    ste.setECET(locationCode,
        Money.zero(),  // Base
        new Rate(0.00), // Rate
        getMoney(wages), // Wages
        gtnData.getIsExemptLocal() == 1 // Exempt
    );
}
```

**Washington - PFML:**
```java
if (locationStateCode.equals("53")) {
    ste.setWashingtonPFML(
        98,  // Number of employees
        new Rate(0), // Employer elected percentage
        Money.zero(), // Employer elected amount
        Money.zero(), // YTD WH
        Money.zero(), // Wages YTD
        false, // Auto adjust
        false  // Exempt
    );
    ste.getWashingtonPFML();
}
```

**Pennsylvania - School District & EMST:**
```java
if (locationStateCode.equals("42")) {
    ste.setSchoolDistrictParameters(locationCode,
        municipalityCode,
        schoolDistrictCode,
        false, // Not credit
        isResLocal // Is resident local
    );
    
    if (!isResLocal) {
        ste.setEMST(locationCode, municipalityCode,
            schoolDistrictCode,
            false, // Not credit
            false, // Not resident
            CalcMethod.EMST_SPREAD,
            Money.zero(), // Override
            false  // Auto adjust
        );
    }
}
```

**Massachusetts - PFML:**
```java
if (locationStateCode.equals("25")) {
    ste.setMassachusettsPFML(
        1000, // EE count medical
        1000, // EE count family
        new Rate(0), // ER medical rate
        new Rate(0), // ER family rate
        Money.zero(), // YTD medical
        Money.zero(), // YTD family
        false, // ER pays all
        false  // Exempt
    );
    ste.getMassachusettsPFML();
}
```

**West Virginia - Occupational Fee:**
```java
if (locationStateCode.equals("54")) {
    ste.setWVOccupationalParameters(locationCode,
        gtnData.getIsExemptLocal() == 1,
        locationStateCode.equals(gtnData.getResStateCode()),
        0,  // Override amount
        Money.zero() // YTD
    );
}
```

**Lines:** 198-358

---

### Step 8: Load State Wages & Parameters

**Method:** `loadStateWagesAndParms(ste, gtnData)`

**Purpose:** Set state-specific tax parameters and wages

```java
for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateGrossDetails()) {
    String stateCode = stateGrossDto.getStateCode();
    
    // Determine non-resident certificate status
    boolean nonResCertificate = false;
    if (!gtnData.getResStateCode().equals(stateCode) && 
        hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
        nonResCertificate = true;
    }
    
    // Set state parameters
    ste.setStateParameters(
        stateCode + DEFAULT_TAX_CODE,  // e.g., "06-000-0000"
        stateCode.equals(gtnData.getResLocationCode().substring(0, 2)), // Resident
        gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateCode), // Exempt
        StateRounding.DEFAULTROUNDING, // Rounding
        getStateAdditinalWh(gtnData, stateCode), // Additional WH
        getYtdStateTaxable(gtnData, stateCode + TAX_CODE_SIT), // YTD wages
        Money.zero(), // Most recent WH
        nonResCertificate // Has certificate
    );
    
    // Set calculation method
    if (stateGrossDto.getIsSupplemental() == 0) {
        ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE,
            CalcMethod.ANNUALIZED, // Regular
            CalcMethod.NONE // Supplemental
        );
    } else {
        ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE,
            CalcMethod.ANNUALIZED, // Regular
            CalcMethod.FLAT // Supplemental
        );
    }
}
```

#### 8.1: State-Specific Jurisdiction Data

**Oregon - Eugene CSPT & Metro SHS:**
```java
if (stateCode.equals("41") && 
    stateGeoCode.contains("1120527") && year >= 2021) {
    // Eugene Community Safety Payroll Tax
    ste.setJurisdictionData("41-000-1120527-CSPT-000",
        stateCode + DEFAULT_TAX_CODE,
        isExempt, isResident,
        Money.zero(), mtd, qtd, ytd,
        additionalWH,
        JurisdictionRounding.DEFAULT,
        false, nonResCertificate,
        new Rate(0), Money.zero(),
        new Rate(0), Money.zero()
    );
}

if (stateCode.equals("41") && 
    stateGeoCode.contains("1136645") && year >= 2021) {
    // Multnomah County Preschool Tax
    ste.setJurisdictionData("41-051-0000-SST-002", ...);
    
    // Metro SHS Tax
    ste.setJurisdictionData("41-000-0000-SST-001", ...);
}
```

**Kentucky - OLF:**
```java
if (stateCode.equals("21")) {
    // Cumberland County OLF
    ste.setJurisdictionData("21-057-0000-OLF-000", ...);
    
    // Fort Wright OLF
    ste.setJurisdictionData("21-000-492358-OLF-000", ...);
}
```

**Washington - LTI:**
```java
if (stateCode.equals("53") && 
    gtnData.getApplicableTaxList().containsKey("53-000-0000-LTI-000")) {
    ste.setJurisdictionData("53-000-0000-LTI-000", ...);
}
```

**Vermont - CCC:**
```java
if (stateCode.equals("50")) {
    ste.setJurisdictionData("50-000-0000-CCC-000", ...);      // EE
    ste.setJurisdictionData("50-000-0000-ER_CCC-000", ...);   // ER
}
```

**Maine, Delaware, Minnesota - FLI:**
```java
if (stateCode.equals("23")) {
    ste.setJurisdictionData("23-000-0000-FLI-000", ...);      // EE
    ste.setJurisdictionData("23-000-0000-ER_FLI-000", ...);   // ER
}

if (stateCode.equals("10")) {
    ste.setJurisdictionData("10-000-0000-FLI-000", ...);
    ste.setJurisdictionData("10-000-0000-ER_FLI-000", ...);
}

if (stateCode.equals("27")) {
    ste.setJurisdictionData("27-000-0000-FLI-000", ...);
    ste.setJurisdictionData("27-000-0000-ER_FLI-000", ...);
}
```

#### 8.2: Load State Miscellaneous Parameters

```java
loadStateMiscellaneousParams(ste, gtnData, stateCode);
```

**Common Parameters by State:**
- **State W4 Filing Status**
- **State exemptions/allowances**
- **Special withholding elections**
- **Local resident status**
- **County codes**

#### 8.3: Load SUTA/SUI/SDI/FLI Wages

```java
loadSutaTaxesWages(ste, gtnData, stateGrossDto, isSupplement, isRegular);
```

**SUTA Wages:**
```java
GtnGrossYtdData ytdSutaGross = gtnData.getYtdStateTaxGross()
    .get(stateCode + "-000-0000-ER_SUTA-000");
BigDecimal ytdSutaGross = ytdSutaGross != null ? 
    ytdSutaGross.getCalculatedOn() : BigDecimal.ZERO;

ste.setWages(stateCode + DEFAULT_TAX_CODE, 
    WageType.SUTA_GROSS_WAGES,
    hours, wages, mtd, qtd, getMoney(ytdSutaGross)
);

ste.setUnemployment(stateCode + DEFAULT_TAX_CODE,
    new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)),
    gtnData.getIsExemptSuta() == 1
);
```

**SDI Wages:**
```java
GtnGrossYtdData ytdSdiGross = gtnData.getYtdStateTaxGross()
    .get(stateCode + "-000-0000-SDI-000");
BigDecimal ytdSdiTaxes = ytdSdiGross != null ? 
    ytdSdiGross.getTaxes() : BigDecimal.ZERO;

ste.setSDI(stateCode + DEFAULT_TAX_CODE,
    new Money(ytdSdiTaxes),  // YTD taxes
    new Money(cpSdiTaxes),   // Current period
    null, null,
    gtnData.getIsExemptSdi() == 1
);
```

**FLI Wages:**
```java
ste.setFLI(stateCode + DEFAULT_TAX_CODE,
    new Money(ytdFliTaxes),
    null, null,
    gtnData.getIsExemptSdi() == 1
);
```

**SUI:**
```java
ste.setSUI(stateCode + DEFAULT_TAX_CODE,
    getMoney(ytdSuiTaxes),
    null, null, false
);
```

**NJ/PR ER_SDI:**
```java
if (stateCode.equals("34")) {
    ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
        SDITaxType.NEW_JERSEY_SDI,
        new Rate(0.005),
        Money.zero(),
        getMoney(ytdErSdiTaxes),
        gtnData.getIsExemptSdi() == 1
    );
}

if (stateCode.equals("72")) {
    ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
        SDITaxType.PUERTO_RICO_SDI,
        new Rate(0.00),
        Money.zero(),
        getMoney(ytdErSdiTaxes),
        gtnData.getIsExemptSdi() == 1
    );
}
```

#### 8.4: Oregon Transit Tax

```java
boolean isResState = stateCode.equals(gtnData.getResStateCode());
if (stateCode.equals("41") || gtnData.getResStateCode().equals("41")) {
    ste.setStateTransitParameters(
        stateCode + DEFAULT_TAX_CODE,
        new Rate(0.00), // Override rate
        isResState,
        true,  // Include
        gtnData.getIsExemptLocal() == 1
    );
}
```

#### 8.5: Handle No Work in Resident State

```java
if (gtnData.getIsNoWorkInResidentState() == 1) {
    String resStateCode = gtnData.getResLocationCode().substring(0, 2);
    
    ste.setStateParameters(resStateCode + DEFAULT_TAX_CODE,
        true,  // Is resident
        gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, resStateCode),
        StateRounding.DEFAULTROUNDING,
        getStateAdditinalWh(gtnData, resStateCode),
        Money.zero(), // YTD
        Money.zero(), // Most recent WH
        hasStateNonResCertificate(gtnData, resStateCode)
    );
    
    ste.setCalculationMethod(resStateCode + DEFAULT_TAX_CODE,
        CalcMethod.ANNUALIZED, CalcMethod.NONE
    );
    
    loadStateMiscellaneousParams(ste, gtnData, resStateCode);
}
```

#### 8.6: Ohio CSD (Consolidated School District) Tax

```java
String residentGeoCode = gtnData.getResLocationCode();
if ("39".equals(residentGeoCode.substring(0, 2))) {
    String schoolDistCode = gtnData.getResSchoolDistrictCode();
    
    if (!EMPTY_STRING.equals(CommonUtil.nullCheck(schoolDistCode))) {
        ste.setJurisdictionData("39-000-0000-SCHL-" + schoolDistCode,
            residentGeoCode,
            isExempt, true, // Resident
            Money.zero(), mtd, qtd, ytd,
            additionalWH,
            JurisdictionRounding.DEFAULT,
            false, false,
            new Rate(0), Money.zero(),
            new Rate(0), Money.zero()
        );
    }
}
```

**Lines:** 2049-3170

---

### Step 9: Load Local Taxes

**Method:** `loadLocalTaxes(ste, gtnData)`

**Purpose:** Set up local tax jurisdictions (city, county, school district, special)

#### 9.1: County Taxes

```java
for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
    if (locationGrossDetail.getCountyCode() != null) {
        CountyTax countyTax = ste.setCountyTax(
            locationGrossDetail.getLocationCode(),
            new Money(0), // Override amount
            new Rate(0),  // Override rate
            Money.zero(), // YTD
            gtnData.getIsExemptLocal() == 1,
            locationGrossDetail.getLocationCode()
                .equals(gtnData.getResLocationCode())
        );
    }
}
```

#### 9.2: Percent of Payroll (POP) Taxes

```java
// Find locations with POP taxes
for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
    String countyCode = locationGrossDetail.getCountyCode();
    String featureCode = locationGrossDetail.getMunicipalityCode();
    
    // Check if location has POP tax
    if (hasPercentOfPayrollTax(locationCode)) {
        PercentOfPayrollTax popTax = ste.setPercentOfPayrollTax(
            locationCode,
            locationCode.equals(gtnData.getResLocationCode()),
            new Rate(0), // Override rate
            Money.zero(), // YTD
            gtnData.getIsExemptLocal() == 1
        );
        
        gtnData.setHasPopTaxes(1);
    }
}
```

#### 9.3: Head Taxes (Employer)

```java
// Employer head taxes (fixed amount per employee)
for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
    if (hasHeadTax(locationCode)) {
        // Will be calculated in employer tax calculation
        gtnData.setHasHeadTaxes(1);
    }
}
```

#### 9.4: Transit Taxes

**Oregon:**
```java
if (stateCode.equals("41")) {
    ste.setStateTransit(locationCode,
        TransitTaxType.TriMet,
        new Rate(0.00),
        Money.zero(),
        gtnData.getIsExemptLocal() == 1
    );
}
```

#### 9.5: Surcharge Taxes

**New York Surcharge:**
```java
if (stateCode.equals("36")) {
    ste.setSurchargeTax(locationCode,
        SurchargeTaxType.NEW_YORK_SURCHARGE,
        new Rate(0.00),
        Money.zero(),
        false
    );
}
```

**Lines:** 3171-3450

---

### Step 10: Load Pre-Tax Deductions

**Method:** `loadPreTaxDeductions(ste, gtnData)`

**Purpose:** Configure pre-tax deductions that reduce taxable wages

#### 10.1: Collect Deductions by Type

```java
Map<BenefitType, BigDecimal> preTaxDeductions = new HashMap<>();
Boolean isCatchUp = false;

for (GtnDeductionDto deductionDto : gtnData.getDeductionList()) {
    if (deductionDto.getPayPeriod().equals(EMPTY_STRING + gtnData.getWorkPeriod()) &&
        deductionDto.getIsNotTaken() == 0 && 
        deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) != 0 && 
        deductionDto.getIsPreTax() == 1) {
        
        BigDecimal flat = BigDecimal.ZERO;
        flat = flat.add(deductionDto.getCalculatedDeduction());
        
        preTaxDeductions.put(deductionDto.getDeductionType(), flat);
        gtnData.setIsPreTaxDeductionApplied(1);
        
        if ("401K CATCH-UP".equalsIgnoreCase(deductionDto.getDescription())) {
            isCatchUp = true;
        }
    }
}
```

#### 10.2: Configure Custom Benefit Types

```java
// NQDC (Non-Qualified Deferred Compensation) - special handling
if ("NQDC".equalsIgnoreCase(deductionType.toString())) {
    ste.setCustomBenefitType(deductionType, "%FIT%");
    ste.setCustomBenefitType(deductionType, "%SIT%");
    ste.setCustomBenefitType(deductionType, "%CITY%");
}
```

#### 10.3: Set Federal Benefits

```java
ste.setV2Benefits(
    TAX_CODE_FEDERAL,         // Tax code
    deductionType,            // BenefitType (401K, 403B, S125, etc.)
    true,                     // Allow supplemental election
    true,                     // Prorate using state wages
    new Money(totalAmount),   // Current deduction
    Money.zero(),             // YTD
    Money.zero(),             // Limit
    Money.zero(),             // Percent
    isCatchUp,                // Is catch-up contribution
    Money.zero(),             // Employer contribution
    Money.zero(),             // Employer contribution YTD
    Money.zero(),             // Employer contribution percent
    Money.zero()              // Catch-up override
);
```

#### 10.4: Prorate Deductions Across States

```java
// Calculate total taxable wages for deduction
BigDecimal taxableWagesForDeduction = gtnData.getFedWages()
    .add(gtnData.getFedSupplementalWages())
    .subtract(dcStateWages)  // Exclude DC (special rule)
    .subtract(gtnData.getTotalNonTaxableStateWages());

for (GtnStateGrossDataDetails stateGrossDetail : gtnData.getStateGrossDetails()) {
    // Only prorate to taxable states
    if (GtnServiceHelper.stateHasSwt(stateGrossDetail.getStateCode())) {
        
        // PA & NJ don't allow 401K/403B deductions
        if ((deductionType.equals(BenefitType._401K) || 
             deductionType.equals(BenefitType._403B) ||
             deductionType.equals(BenefitType._SimpleIRA) ||
             "NQDC".equalsIgnoreCase(deductionType.toString())) &&
            "42".equals(stateGrossDetail.getStateCode())) {
            continue; // Skip Pennsylvania
        }
        
        // Calculate prorated amount
        BigDecimal partialDeductionAmount = 
            taxableWagesForDeduction.compareTo(BigDecimal.ZERO) > 0
                ? stateGrossDetail.getStateWages()
                    .multiply(totalDeduction)
                    .divide(taxableWagesForDeduction, 2, RoundingMode.HALF_UP)
                    .setScale(2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;
        
        // Set state benefits
        ste.setV2Benefits(
            stateGrossDetail.getStateCode() + DEFAULT_TAX_CODE,
            deductionType,
            true, true,
            new Money(partialDeductionAmount),
            Money.zero(), Money.zero(), Money.zero(),
            false,
            Money.zero(), Money.zero(), Money.zero(), Money.zero()
        );
    }
}
```

**Benefit Types:**
| Type | Description | Tax Treatment |
|------|-------------|---------------|
| _401K | 401(k) Retirement | Pre-tax for FIT/SIT/Local (except PA) |
| _403B | 403(b) Retirement | Pre-tax for FIT/SIT/Local (except PA) |
| _457 | 457 Retirement | Pre-tax for FIT/SIT/Local |
| _125 | Section 125 Cafeteria | Pre-tax for all (except NJ for some) |
| _SimpleIRA | Simple IRA | Pre-tax for FIT/SIT/Local |
| HSA | Health Savings Account | Pre-tax for all |
| FSA | Flexible Spending Account | Pre-tax for all |
| NQDC | Non-Qualified Deferred Comp | Pre-tax FIT only (custom) |

**Lines:** 1024-1201

---

### Step 11: Calculate Taxes

```java
ste.calculateTaxes();
```

**What STE Does:**
1. Applies all federal tax rules (withholding tables, percentages)
2. Applies all state tax rules with multi-state credits
3. Applies all local tax rules
4. Calculates employer taxes (FICA, Medicare, FUTA, SUTA, etc.)
5. Applies wage bases and limits
6. Handles rounding per jurisdiction rules
7. Calculates graduated rates
8. Applies reciprocity agreements
9. Credits for taxes paid to other states

**Line:** 407

---

### Step 12: Retrieve Calculated Taxes

**Method:** `retrieveTaxes(ste, gtnData)`

**Purpose:** Extract calculated tax data from STE and convert to CapsPay format

```java
List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<>();
ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();

for (TaxCalculation taxCalculation : symmetryTaxList) {
    // Skip POP/HEAD taxes (processed separately)
    if (taxCalculation.getUniqueTaxID().contains("ER_EHT-") ||
        taxCalculation.getUniqueTaxID().contains("HEAD_TAX") ||
        taxCalculation.getUniqueTaxID().contains("ER_POP-") ||
        taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")) {
        continue;
    }
    
    // Skip SUTA taxes if using PAI/Resident SUI logic
    if (((gtnData.getSutaStateCode() != null && 
          !gtnData.getSutaStateCode().equals("00")) || 
         gtnData.getIsForceSuiOnRes() == 1 || 
         gtnData.getIsSuiResState() == 1) &&
        (taxCalculation.getUniqueTaxID().contains("SUTA") ||
         taxCalculation.getUniqueTaxID().contains("SUI-") ||
         taxCalculation.getUniqueTaxID().contains("ER_SDI") ||
         taxCalculation.getUniqueTaxID().contains("SDI-") ||
         taxCalculation.getUniqueTaxID().contains("FLI-"))) {
        continue;
    }
    
    // Extract tax ID (remove -Res/-Non/-N/A suffixes)
    String taxId = taxCalculation.getUniqueTaxID();
    int pos = taxId.indexOf("-Res");
    if (pos <= 0) pos = taxId.indexOf("-Non");
    if (pos <= 0) pos = taxId.indexOf("-N/A");
    if (pos > 0) taxId = taxId.substring(0, pos);
    
    // Truncate location code if needed
    if (taxCalculation.getLocationCode().length() > 11) {
        int pos2 = taxCalculation.getLocationCode().substring(7).indexOf(HYPHEN);
        if (pos2 > 0) {
            taxCalculation.setLocationCode(
                taxCalculation.getLocationCode().substring(0, 7 + pos2)
            );
        } else if (taxCalculation.getLocationCode().length() > 19) {
            taxCalculation.setLocationCode(
                taxCalculation.getLocationCode().substring(0, 19)
            );
        }
    }
    
    // Check if tax is allowed by CapsPay
    boolean isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);
    if (!isValidTax) continue;
    
    String taxDescription = gtnData.getApplicableTaxList().get(taxId);
    String payType = EMPTY_STRING;
    String calcBy = PERCENTAGE_CALCULATION;
    
    // Determine pay type
    if (taxId.endsWith("-000-0000-FIT-000") || 
        taxId.endsWith("-000-0000-SIT-000")) {
        payType = taxCalculation.getPaytype().toString(); // REGULAR or SUPPLEMENTAL
    }
    
    // Determine calculation method
    if (taxId.contains("ER_EHT")) {
        calcBy = FLAT_CALCULATION;
    } else if (taxId.contains("ER_HCSO")) {
        calcBy = HOURLY_CALCULATION;
    }
    
    // Track FUTA eligibility
    if (taxId.equals("00-000-0000-ER_FUTA-000")) {
        gtnData.setHasFutaTaxes(1);
        gtnData.setFutaSubjectWages(
            gtnData.getFutaSubjectWages().add(
                taxCalculation.getSubjectWages().toBigDecimal()
            )
        );
    }
    
    // Track FUTA credit reduction states
    if (taxId.endsWith("-000-0000-ER_SUTA-000") && 
        (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && 
        GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2))
            .compareTo(BigDecimal.ZERO) > 0) {
        gtnData.setHasStateWithFutaCreditReduction(1);
    }
    
    // Track state taxes for resident calculation
    if (taxId.endsWith("-000-0000-SIT-000")) {
        if (!GtnServiceHelper.stateHasSwt(taxId.substring(0, 2))) {
            // Non-withholding state
            taxData.setIsCourtesyTax(0);
        }
        
        if (gtnData.getResLocationCode().substring(0, 2).equals(taxId.substring(0, 2))) {
            // Resident state
            resStateTaxableWages = resStateTaxableWages.add(
                taxCalculation.getGrossSubjectWages().toBigDecimal()
            );
            taxData.setIsCourtesyTax(1);
        } else {
            // Non-resident state
            nonresStateTaxableWages = nonresStateTaxableWages.add(
                taxCalculation.getGrossSubjectWages().toBigDecimal()
            );
            nonresStateTaxAmount = nonresStateTaxAmount.add(
                taxCalculation.getTaxAmt().toBigDecimal()
            );
            taxData.setIsCourtesyTax(0);
        }
    }
    
    // Create tax data object
    GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
    taxData.setTaxId(taxId);
    taxData.setTaxGeoCode(taxCalculation.getLocationCode());
    taxData.setTaxGrossWages(taxCalculation.getGrossWages().toBigDecimal());
    taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal());
    taxData.setTaxSubjectWages(taxCalculation.getSubjectWages().toBigDecimal());
    taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
    taxData.setTaxDescription(taxDescription);
    taxData.setTaxPayType(payType);
    taxData.setTaxPercentage(BigDecimal.ZERO);
    taxData.setCalcBy(calcBy);
    taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());
    
    calculatedTaxes.add(taxData);
}

return calculatedTaxes;
```

**Lines:** 1478-1724

---

### Step 13: Calculate POP & Head Taxes (if applicable)

**Method:** `retrievePopAndHeadTaxes(ste, gtnData)`

**When:** If `gtnData.getHasPopTaxes() == 1` or `gtnData.getHasHeadTaxes() == 1`

```java
ste.calculateEmployerTaxes();
List<GtnCalculatedTaxData> popHeadTaxes = retrievePopAndHeadTaxes(ste, gtnData);
calculatedTaxes.addAll(popHeadTaxes);
```

**POP Tax Processing:**
```java
if (taxId.contains("ER_POP-") || 
    taxId.contains("PERCENT_PAYROLL_TAX")) {
    
    // Recalculate wages based on actual location wages
    BigDecimal actualTaxableWages = GtnServiceHelper.findWages(
        stateCode, countyCode, featureCode, 
        gtnData.getLocationGrossDetails(), 0
    );
    
    // Recalculate tax amount
    BigDecimal taxAmount = taxCalculation.getTaxAmt().toBigDecimal();
    if (taxAmount.compareTo(BigDecimal.ZERO) != 0) {
        taxAmount = (taxAmount.multiply(actualTaxableWages))
            .divide(taxCalculation.getSubjectWages().toBigDecimal(), 
                    2, RoundingMode.HALF_UP);
    }
    
    // Handle NY MCTMT zones
    if (taxId.equals("36-000-0000-ER_POP-008") || 
        taxId.equals("36-000-0000-ER_POP-008-Zone_2")) {
        ArrayList<JurisdictionCalculation> steCalcs = ste.getJurisdictionCalculations();
        for (JurisdictionCalculation steCalc : steCalcs) {
            ArrayList<JurisdictionSubAcct> subaccounts = steCalc.getSubAcctDetails();
            for (JurisdictionSubAcct subAccount : subaccounts) {
                String description = subAccount.getDescription();
                BigDecimal subTaxAmount = subAccount.getTaxAmt().toBigDecimal();
                
                if (taxAmount.compareTo(subTaxAmount) == 0 && description != null) {
                    if (description.startsWith("Zone 1")) {
                        taxDescription += " - Zone 1";
                    } else if (description.startsWith("Zone 2")) {
                        taxDescription += " - Zone 2";
                        taxId += "-Zone_2";
                    }
                }
            }
        }
    }
}
```

**EHT (Employer Health Tax) Processing:**
```java
if (taxId.contains("ER_EHT")) {
    MtdLocalTaxLimitData cityTaxData = gtnData.getMtdLocalTaxes().get(taxId);
    
    if (cityTaxData != null) {
        GtnGrossYtdData mtdGrossDto = GtnServiceHelper.getMtdTaxDto(
            gtnData, stateCode + localTaxCode
        );
        
        // Check if wages exceed threshold
        if ((actualTaxableWages.add(mtdGrossDto.getTaxable()))
            .compareTo(cityTaxData.getTaxLimit()) < 0) {
            // Below threshold - cancel OPT tax
            taxAmount = BigDecimal.ZERO;
        } else {
            // Insert equivalent city tax
            GtnCalculatedTaxData cityTax = new GtnCalculatedTaxData();
            cityTax.setTaxId(cityTaxData.getCityTaxType());
            cityTax.setTaxAmount(cityTaxData.getCityTaxAmount());
            // ... set other fields
            calculatedTaxes.add(cityTax);
        }
    }
}
```

**Lines:** 432-437, 1293-1476

---

### Step 14: Calculate Medicare 2 (Additional Medicare)

**When:** Employee's total wages exceed $200,000

```java
BigDecimal totalWages = gtnData.getYtdMediWages()
    .add(gtnData.getFedWages())
    .add(gtnData.getFedSupplementalWages());

if (gtnData.getIsExemptMedi() == 0 && 
    totalWages.compareTo(new BigDecimal(200000)) >= 0 &&
    gtnData.getYtdMediWages().compareTo(gtnData.getYtdFitWages()) > 0 && 
    gtnData.getIsBilling() == 0) {
    
    // Clear and recalculate Medicare
    ste.clearPayrollCalculations();
    
    // Reload federal wages with FICA/MEDI exempt handling
    if (gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null ||
        gtnData.getNonTaxableFicaAndMediGrossValue() != null) {
        // Set custom wage types for exempt wages
        // ...
    }
    
    loadLocalFedFicaMediWages(ste, gtnData, gtnData.getYtdMediWages(), false);
    ste.setMedicareParameters(false, getMoney(gtnData.getYtdMediTaxes()));
    
    ste.calculateTaxes();
    
    // Update Medicare and Medicare 2 amounts
    for (GtnCalculatedTaxData calculatedTax : calculatedTaxes) {
        if (TAX_CODE_MEDICARE.equals(calculatedTax.getTaxId())) {
            calculatedTax.setTaxAmount(
                ste.getEmployerMedicareCalc().toBigDecimal()
                   .setScale(2, RoundingMode.HALF_UP)
            );
        }
        
        if (TAX_CODE_MEDICARE2.equals(calculatedTax.getTaxId())) {
            calculatedTax.setTaxAmount(
                ste.getAdditionalMedicareCalc().toBigDecimal()
                   .setScale(2, RoundingMode.HALF_UP)
            );
        }
    }
}
```

**Medicare 2 Rate:** 0.9% on wages over $200,000 (employee only, no employer portion)

**Lines:** 442-507

---

### Step 15: Calculate SUTA-Based Taxes (PAI/Resident SUI)

**When:** Employee has SUTA state specified OR force SUI on resident state

```java
if ((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && 
     !gtnData.getSutaStateCode().equals("00")) ||
    gtnData.getIsSuiResState() == 1 || 
    gtnData.getIsForceSuiOnRes() == 1) {
    
    List<GtnCalculatedTaxData> sutaTaxes = loadSutaBasedTaxes(ste, gtnData);
    calculatedTaxes.addAll(sutaTaxes);
}
```

**Method:** `loadSutaBasedTaxes(ste, gtnData)`

```java
ste.clearPayrollCalculations();

String stateCode = gtnData.getResStateCode();
if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && 
    !gtnData.getSutaStateCode().equals("00")) {
    stateCode = GtnServiceHelper.getStateCodeByState(gtnData.getSutaStateCode());
}

// Set tax list for SUTA state
ste.setTaxList(stateCode + DEFAULT_TAX_CODE, true, null, null);

// State-specific setup
if (stateCode.equals("53")) {
    ste.setWashingtonPFML(98, new Rate(0), Money.zero(), 
                          Money.zero(), Money.zero(), false, false);
    ste.getWashingtonPFML();
}

if (stateCode.equals("25")) {
    ste.setMassachusettsPFML(1000, 1000, new Rate(0), new Rate(0),
                             Money.zero(), Money.zero(), false, false);
    ste.getMassachusettsPFML();
}

// Set state parameters
ste.setStateParameters(stateCode + DEFAULT_TAX_CODE,
    stateCode.equals(gtnData.getResLocationCode().substring(0, 2)),
    gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateCode),
    StateRounding.DEFAULTROUNDING,
    getStateAdditinalWh(gtnData, stateCode),
    getYtdStateTaxable(gtnData, stateCode + TAX_CODE_SIT),
    Money.zero(),
    nonResCertificate
);

// Set calculation method
if (gtnData.getIsSupplementalPay() == 0) {
    ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE, 
                             CalcMethod.ANNUALIZED, CalcMethod.NONE);
} else {
    ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE, 
                             CalcMethod.ANNUALIZED, CalcMethod.FLAT);
}

// Load state miscellaneous parameters
loadStateMiscellaneousParams(ste, gtnData, stateCode);

// Set wages (excluding SDI non-taxable)
BigDecimal sdiNonTaxWages = gtnData.getNonTaxableSDIGrossSupplementalValue()
    .add(gtnData.getNonTaxableSDIGrossValue());

ste.setWages(stateCode + DEFAULT_TAX_CODE, 
    gtnData.getIsSupplementalPay() == 0 ? WageType.REGULAR : WageType.SUPPLEMENTAL,
    getHours(gtnData.getFedHours()),
    getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())
             .subtract(sdiNonTaxWages)),
    Money.zero(), Money.zero(), Money.zero()
);

// Set SUTA wages
GtnGrossYtdData ytdSutaGross = gtnData.getYtdStateTaxGross()
    .get(stateCode + "-000-0000-ER_SUTA-000");
BigDecimal ytdSutaWages = ytdSutaGross != null ? ytdSutaGross.getCalculatedOn() : BigDecimal.ZERO;

ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES,
    getHours(gtnData.getFedHours()),
    getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())
             .subtract(sdiNonTaxWages)),
    Money.zero(), Money.zero(), getMoney(ytdSutaWages)
);

ste.setUnemployment(stateCode + DEFAULT_TAX_CODE,
    new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)),
    gtnData.getIsExemptSuta() == 1
);

// Set FLI
ste.setFLI(stateCode + DEFAULT_TAX_CODE,
    new Money(ytdFliTaxes),
    null, null,
    gtnData.getIsExemptSdi() == 1
);

// Set SDI
ste.setSDI(stateCode + DEFAULT_TAX_CODE,
    new Money(ytdSdiTaxes),
    new Money(cpSdiTaxes),
    null, null,
    gtnData.getIsExemptSdi() == 1
);

// Set SUI
ste.setSUI(stateCode + DEFAULT_TAX_CODE,
    getMoney(ytdSuiTaxes),
    null, null, false
);

// NJ/PR ER_SDI
if (stateCode.equals("34")) {
    ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
        SDITaxType.NEW_JERSEY_SDI,
        new Rate(0.005),
        Money.zero(), getMoney(ytdErSdiTaxes),
        gtnData.getIsExemptSdi() == 1
    );
}

// Load pre-tax deductions
if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
    loadPreTaxDeductions(ste, gtnData);
}

// Calculate taxes
ste.calculateTaxes();

// Retrieve taxes
return retrieveEmployeeResSutaTaxes(ste, gtnData);
```

**Lines:** 509-514, 749-919

---

### Step 16: FUTA Credit Reduction

**When:** `gtnData.getHasFutaTaxes() == 1` AND `gtnData.getHasStateWithFutaCreditReduction() == 1`

**Method:** `adjustForFUTACreditReduction(gtnData, calculatedTaxes)`

**Purpose:** Apply additional FUTA tax for states with FUTA credit reduction

```java
List<GtnCalculatedTaxData> sutaTaxes = calculatedTaxes.stream()
    .filter(tax -> tax.getTaxId().endsWith("-000-0000-ER_SUTA-000"))
    .collect(Collectors.toList());

sutaTaxes.forEach(sutaTax -> {
    String stateCode = sutaTax.getTaxId().substring(0, 2);
    BigDecimal fcrRate = getRateFcr(gtnData, stateCode);
    
    if ((gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) &&
        fcrRate.compareTo(BigDecimal.ZERO) > 0) {
        
        String taxDesc = gtnData.getApplicableTaxList().get("00-000-0000-ER_FUTA-SUP") 
            + " - " + stateCode;
        
        if (gtnData.getAdditionalSutaWages().add(sutaTax.getTaxGrossSubjectWages())
            .compareTo(gtnData.getFutaSubjectWages()) < 0) {
            
            // Not at FUTA limit yet
            gtnData.setAdditionalSutaWages(
                gtnData.getAdditionalSutaWages().add(sutaTax.getTaxGrossSubjectWages())
            );
            
            gtnData.setAdditionalFuta(
                sutaTax.getTaxGrossSubjectWages()
                    .multiply(fcrRate.setScale(6, RoundingMode.HALF_UP))
            );
            
            addTax(calculatedTaxes, 
                stateCode + "-000-0000-ER_FUTA-SUP",
                TAX_CODE_FEDERAL,
                sutaTax.getTaxGrossWages(),
                sutaTax.getTaxGrossSubjectWages(),
                sutaTax.getTaxSubjectWages(),
                gtnData.getAdditionalFuta(),
                taxDesc, EMPTY_STRING, BigDecimal.ZERO, 
                PERCENTAGE_CALCULATION,
                gtnData.getTimecardHeaderId()
            );
            
        } else if (gtnData.getAdditionalSutaWages()
                   .compareTo(gtnData.getFutaSubjectWages()) < 0) {
            
            // Partial - only up to FUTA limit
            gtnData.setAdditionalFuta(
                gtnData.getFutaSubjectWages()
                    .subtract(gtnData.getAdditionalSutaWages())
                    .multiply(fcrRate.setScale(6, RoundingMode.HALF_UP))
            );
            
            addTax(calculatedTaxes,
                stateCode + "-000-0000-ER_FUTA-SUP",
                TAX_CODE_FEDERAL,
                sutaTax.getTaxGrossWages(),
                sutaTax.getTaxGrossSubjectWages(),
                gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalSutaWages()),
                gtnData.getAdditionalFuta(),
                taxDesc, EMPTY_STRING, BigDecimal.ZERO,
                PERCENTAGE_CALCULATION,
                gtnData.getTimecardHeaderId()
            );
            
            gtnData.setAdditionalSutaWages(gtnData.getFutaSubjectWages());
            
        } else {
            // Already maxed out - no additional FUTA
            addTax(calculatedTaxes,
                stateCode + "-000-0000-ER_FUTA-SUP",
                TAX_CODE_FEDERAL,
                sutaTax.getTaxGrossWages(),
                sutaTax.getTaxGrossSubjectWages(),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                taxDesc, EMPTY_STRING, BigDecimal.ZERO,
                PERCENTAGE_CALCULATION,
                gtnData.getTimecardHeaderId()
            );
        }
    }
});
```

**FUTA Credit Reduction States (varies by year):**
- California
- Connecticut
- Illinois
- New York
- Virgin Islands
- Others as determined by DOL

**Standard FUTA Rate:** 6.0%  
**Standard FUTA Credit:** 5.4%  
**Effective FUTA Rate:** 0.6%  
**Credit Reduction:** Additional 0.3% to 2.1% depending on state and year

**Lines:** 517-521, 922-961

---

### Step 17: FUTA BCR (Benefit Cost Ratio) Credit Reduction

**Similar to FUTA Credit Reduction but for BCR adjustments**

**Method:** `adjustForFUTABCRCreditReduction(gtnData, calculatedTaxes)`

**Lines:** 963-999

---

## Canada Tax Calculation Flow

**Service:** `PayCalcServiceImpl.java`  
**Method:** `calculateCanadaTaxes(Long invGrpId, Integer userId)`

### Canada Tax Flow Summary

```
┌─────────────────────────────┐
│  Load Canada Taxable Gross  │
│  payCalcDAO.                │
│  getCanadaTaxableGrossList()│
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Get Currency Exchange Rate │
│  USD to CAD                 │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Build PayCalc Request      │
│  For each employee:         │
│  • Payroll run parameters   │
│  • Federal wages (Canada)   │
│  • Provincial wages         │
│  • Tax jurisdiction parms   │
│  • Miscellaneous parameters │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Call Symmetry PayCalc API  │
│  POST to STE_ENDPOINT_URL   │
│  /payCalc                   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Receive PayCalc Response   │
│  Contains calculated taxes  │
│  for federal & provincial   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Process Response           │
│  processPayCalcResponse()   │
│  • Convert CAD to USD       │
│  • Map to EorTax objects    │
│  • Save to EOR_TAX table    │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  Reduce US Taxes            │
│  reduceUSTaxBasedOnCanada() │
│  • Adjust US Fed tax        │
│  • Adjust US State tax      │
└─────────────────────────────┘
```

### Canada Tax Calculation Details

**Federal Tax Code:** `CA-000-0000-FIT-000`  
**Provincial Tax Codes:** `CA-<PROV>-0000-PIT-000`

**Provinces:**
- AB - Alberta
- BC - British Columbia
- MB - Manitoba
- NB - New Brunswick
- NL - Newfoundland & Labrador
- NS - Nova Scotia
- ON - Ontario
- PE - Prince Edward Island
- QC - Quebec
- SK - Saskatchewan
- NT - Northwest Territories
- NU - Nunavut
- YT - Yukon

**Lines:** 79-495

---

## Key Data Structures

### GtnGrossData
Main data object containing all employee, wage, and tax information

```java
public class GtnGrossData {
    // Employee Information
    private Integer eorEmployeeId;
    private Long invoiceGroupId;
    private Long timecardHeaderId;
    private String firstName;
    private String lastName;
    private Integer eorId;
    
    // Federal Wages
    private BigDecimal fedWages;               // Regular wages
    private BigDecimal fedSupplementalWages;   // Bonus/supplemental
    private BigDecimal fedHours;
    private BigDecimal ytdFitWages;
    private BigDecimal ytdFitTaxes;
    private BigDecimal ytdFicaWages;
    private BigDecimal ytdFicaTaxes;
    private BigDecimal ytdMediWages;
    private BigDecimal ytdMediTaxes;
    
    // Federal W4 Information
    private FederalFilingStatus filingStatus;
    private Integer numberExemptions;
    private BigDecimal additionalWh;
    private Integer isExemptFwt;
    private Integer isExemptW4Fwt;
    private Integer isExemptFica;
    private Integer isExemptMedi;
    private Integer isExemptFuta;
    private Integer isExemptSuta;
    private Integer isExemptSdi;
    private Integer isRoundFwt;
    
    // Location Information
    private String resLocationCode;            // e.g., "06-037-0000"
    private String resStateCode;               // e.g., "06"
    private String resMunicipalityCode;
    private String resSchoolDistrictCode;
    private List<GtnGrossDataDetail> locationGrossDetails;
    
    // State Wage Details
    private List<GtnStateGrossDataDetails> stateGrossDetails;
    private List<GtnStateGrossDataDetails> stateSuppGrossDetails;
    
    // Deductions
    private List<GtnDeductionDto> deductionList;
    
    // Tax Calculation Flags
    private Integer isSupplementalPay;
    private Integer isBilling;                 // 0=EOR, 1=Billing
    private Integer isPreTaxDeductionApplied;
    private Integer isNoWorkInResidentState;
    private Integer isNoWorkInResidentLocality;
    
    // SUTA/SUI Configuration
    private String sutaStateCode;
    private Integer isSuiResState;
    private Integer isForceSuiOnRes;
    
    // Special Tax Flags
    private Integer hasPopTaxes;
    private Integer hasHeadTaxes;
    private Integer hasFutaTaxes;
    private Integer hasStateWithFutaCreditReduction;
    
    // Pay Period Info
    private String payDate;
    private String payFrequency;
    private Integer workPeriod;
    
    // Results
    private List<GtnCalculatedTaxData> calculatedTaxList;
    private Map<String, String> applicableTaxList;
    private Map<String, GtnGrossYtdData> ytdStateTaxGross;
    
    // Tracking Variables
    private BigDecimal totalPaWages;
    private BigDecimal totalNjWages;
    private BigDecimal caSDIExemptWages;
    private BigDecimal futaSubjectWages;
    private BigDecimal additionalSutaWages;
    private BigDecimal additionalFuta;
    
    // ... getters and setters
}
```

### GtnCalculatedTaxData
Tax calculation result object

```java
public class GtnCalculatedTaxData {
    private String taxId;                      // e.g., "06-000-0000-SIT-000"
    private String taxGeoCode;                 // e.g., "06-037-0000"
    private BigDecimal taxGrossWages;          // Total gross wages
    private BigDecimal taxGrossSubjectWages;   // Taxable wages
    private BigDecimal taxSubjectWages;        // Subject wages (after deductions)
    private BigDecimal taxAmount;              // Calculated tax
    private String taxDescription;             // e.g., "California SIT"
    private String taxPayType;                 // REGULAR or SUPPLEMENTAL
    private BigDecimal taxPercentage;          // Tax percentage
    private String calcBy;                     // P=Percentage, F=Flat, H=Hourly
    private Long timecardHeaderId;
    private Integer isCourtesyTax;            // 0=Work state, 1=Resident state
    
    // ... getters and setters
}
```

### GtnGrossDataDetail
Wages by work location

```java
public class GtnGrossDataDetail {
    private String locationCode;               // e.g., "06-037-0000"
    private String countyCode;
    private String municipalityCode;
    private String schoolDistrictCode;
    private BigDecimal wages;
    private BigDecimal hours;
    private Integer isSupplementalPay;
    private BigDecimal nonTaxableSDIValue;
    private BigDecimal nonTaxableSDISuppValue;
    
    // ... getters and setters
}
```

### GtnStateGrossDataDetails
Wages by state

```java
public class GtnStateGrossDataDetails {
    private String stateCode;                  // e.g., "06"
    private String stateGeoCode;               // e.g., "06-037-0000"
    private BigDecimal stateWages;
    private BigDecimal stateHours;
    private BigDecimal ytdStateWages;
    private Integer isSupplemental;
    
    // ... getters and setters
}
```

---

## Tax Codes & Identifiers

### Tax ID Format
**Pattern:** `{StateCode}-{CountyCode}-{MuniCode}-{TaxType}-{SubType}`

**Examples:**
- `00-000-0000-FIT-000` - Federal Income Tax
- `00-000-0000-FICA-000` - Federal FICA (Social Security)
- `00-000-0000-MEDI-000` - Federal Medicare
- `00-000-0000-MEDI2-000` - Additional Medicare (0.9%)
- `00-000-0000-ER_FUTA-000` - Employer FUTA
- `06-000-0000-SIT-000` - California State Income Tax
- `06-000-0000-SDI-000` - California SDI (State Disability Insurance)
- `06-000-0000-ER_SUTA-000` - California Employer SUTA
- `36-061-0000-CITY-000` - New York City Income Tax
- `42-003-1234567-SCHL-000` - Pennsylvania School District Tax
- `39-000-0000-SCHL-12345` - Ohio Consolidated School District

### Common Tax Types
| Type | Description | Taxable To |
|------|-------------|------------|
| FIT | Federal Income Tax | Employee |
| FICA | Federal FICA | Employee & Employer |
| MEDI | Federal Medicare | Employee & Employer |
| MEDI2 | Additional Medicare | Employee only |
| ER_FUTA | Federal Unemployment | Employer only |
| SIT | State Income Tax | Employee |
| SDI | State Disability Insurance | Employee |
| SUI | State Unemployment Insurance | Employee (rare) |
| ER_SUTA | State Unemployment Tax | Employer |
| FLI | Family Leave Insurance | Employee |
| ER_FLI | Family Leave Insurance | Employer |
| CITY | City/Local Income Tax | Employee |
| SCHL | School District Tax | Employee |
| COUNTY | County Tax | Employee |
| ER_POP | Percent of Payroll | Employer |
| HEAD_TAX | Head Tax | Employer |
| TRANSIT | Transit Tax | Employee |

---

## State-Specific Configurations

### California (06)
- **SDI:** Employee SDI, ER ETT
- **Special:** Non-resident SDI handling, supplemental wage methods
- **Exemptions:** Certain wages exempt from SDI

### Pennsylvania (42)
- **School District Tax:** Required for residents and non-residents
- **EMST:** Emergency Medical Services Tax
- **Local EIT:** Earned Income Tax (city/municipality)
- **Deduction Rules:** 401K/403B NOT deductible for state

### New York (36)
- **NYC Tax:** New York City resident and non-resident
- **Yonkers Tax:** Yonkers resident and non-resident
- **MCTMT:** Metropolitan Commuter Transportation Mobility Tax (employer)
- **FLI:** Family Leave Insurance
- **ECET:** Employer Compensation Expense Tax

### New Jersey (34)
- **SUI/SDI/FLI:** All three taxes apply
- **WF/SWF:** Workforce Development/Supplemental Workforce Fund (employer)
- **Family Leave:** Mandatory family leave insurance
- **Deduction Rules:** S125 special handling

### Ohio (39)
- **School District:** Consolidated School District (CSD) tax
- **City Tax:** Over 600 municipalities with local income tax
- **JEDD/JEDZ:** Joint Economic Development Districts/Zones

### Oregon (41)
- **Transit Tax:** TriMet, Lane Transit (employee and employer)
- **Metro SHS:** Supportive Housing Services (Portland metro)
- **Statewide Transit:** Statewide transit tax
- **Eugene CSPT:** Community Safety Payroll Tax

### Washington (53)
- **No State Income Tax**
- **PFML:** Paid Family & Medical Leave
- **LTI:** Long-Term Care Insurance (WA Cares Fund)
- **Unemployment:** State unemployment only

### Massachusetts (25)
- **PFML:** Paid Family & Medical Leave (employee and employer portions)

---

## Error Handling & Logging

### API Logging
```java
commonDao.saveAPILog(
    methodName,      // "calculateTaxes"
    step,            // "EORTax" or "BillingTax"
    message,         // Detailed message
    updateUser + ""  // User ID
);
```

### Tax Calculation Logging
```java
// Before calculation - log input data
ObjectMapper mapper = new ObjectMapper();
String taxDataJson = mapper.writeValueAsString(stateGrossDetails);
commonDao.saveTaxLog("taxDataToSymmetry: " + taxDataJson, 
    eorEmpId, invoiceGroupId, timecardHeaderId);

// After calculation - log STE response
String symmetryTaxJson = CommonUtil.buildTaxJson(symmetryTaxList);
commonDao.saveTaxLog("taxesFromSymmetry: " + symmetryTaxJson,
    eorEmpId, invoiceGroupId, timecardHeaderId);

// After modifications - log final results
String modifiedTaxJson = mapper.writeValueAsString(calculatedTaxes);
commonDao.saveTaxLog("modifiedSymmetryTaxes: " + modifiedTaxJson,
    eorEmpId, invoiceGroupId, timecardHeaderId);
```

### Exception Handling
```java
try {
    // Tax calculation logic
} catch (Exception e) {
    commonDao.saveAPILog(methodName, step, 
        "Exception occurred for Emp :" + eorEmpId + 
        " and invoiceGroup :" + invoiceGroupId + "-" + 
        ExceptionUtils.getStackTrace(e), 
        updateUser + "");
    throw e;
}
```

---

## Integration Points

### Upstream
1. **GTN Service** - Prepares gross data, calls Symmetry service
2. **Timecard Service** - Provides hours worked, gross wages
3. **Employee Service** - Provides W4, exemptions, addresses
4. **Deduction Service** - Provides pre-tax deductions

### Downstream
1. **EOR_TAX Table** - Stores calculated taxes
2. **Invoice Service** - Creates invoices with tax amounts
3. **Check Service** - Generates paychecks with tax withholdings
4. **Reporting** - Tax reports, quarterly filings, W-2s

---

## Performance Considerations

### Object Pooling
```java
@Autowired
STEObjectPool steObjectPool;

// Get STE instance from pool
STEPayrollCalculator ste = steObjectPool.get();

// Use STE instance
calculateTaxes(ste, gtnData);

// Return to pool (in finally block)
// steObjectPool.checkIn(ste);
```

### Calculation Optimization
- Clear calculations only when needed
- Batch employees in same invoice group
- Reuse state parameters for multiple employees
- Cache jurisdiction rules

---

## Testing Scenarios

### Test Case 1: Single State Employee
```
Employee: CA resident, works only in CA
Expected: CA FIT, CA SIT, CA SDI, CA ER_SUTA, Federal taxes
```

### Test Case 2: Multi-State Employee
```
Employee: NY resident, works in NY and NJ
Expected: 
- Federal taxes on total wages
- NY SIT on NY wages
- NJ SIT on NJ wages
- NY resident credit for NJ taxes paid
```

### Test Case 3: Pre-Tax Deductions
```
Employee: $100K salary, $5K 401K contribution
Expected:
- Federal taxable: $95K
- State taxable: $95K (except PA)
- FICA/Medicare: $95K
```

### Test Case 4: Medicare 2
```
Employee: YTD wages $190K, current pay $15K
Expected:
- Regular Medicare on first $10K
- Additional Medicare (0.9%) on last $5K
```

### Test Case 5: FUTA Credit Reduction
```
Employee: Works in credit reduction state (e.g., CA)
Expected:
- Regular FUTA (0.6%)
- Additional FUTA (0.3% for 1 year reduction)
```

### Test Case 6: Canada Employee
```
Employee: Works in Ontario, Canada
Expected:
- Canada Federal Tax
- Ontario Provincial Tax
- CPP (Canada Pension Plan)
- EI (Employment Insurance)
```

---

## Common Issues & Troubleshooting

### Issue 1: Taxes Not Calculating
**Check:**
- [ ] STE object pool has available instances
- [ ] GtnGrossData is properly populated
- [ ] Applicable tax list contains expected tax IDs
- [ ] Location codes are valid (state-county-city format)
- [ ] Pay date and work period are set

### Issue 2: Wrong Tax Amount
**Check:**
- [ ] YTD wages and taxes are correct
- [ ] W4 information is current
- [ ] Pre-tax deductions are properly configured
- [ ] Exemption flags are correct
- [ ] State-specific parameters are set

### Issue 3: Multi-State Credit Not Applied
**Check:**
- [ ] Resident state is correctly identified
- [ ] Work states are in tax list
- [ ] State has reciprocity agreement
- [ ] Credit type (all/difference/none) is configured

### Issue 4: Pre-Tax Deductions Not Reducing Taxes
**Check:**
- [ ] Deduction is marked as pre-tax
- [ ] Deduction is for current pay period
- [ ] Benefit type is correctly mapped
- [ ] State-specific exclusions (PA, NJ) are applied

### Issue 5: SUTA/SUI on Wrong State
**Check:**
- [ ] SUTA state configuration
- [ ] Force SUI on resident flag
- [ ] EOR vs PAI logic
- [ ] California special rules (2020+)

---

## Regulatory Compliance

### Federal
- **IRS Publication 15** - Employer's Tax Guide
- **IRS Publication 15-T** - Withholding tables
- **FUTA regulations** - 26 USC 3301-3311
- **FICA/Medicare** - 26 USC 3101-3128

### State
- Each state has own regulations
- Multi-state taxation rules
- Reciprocity agreements
- Non-resident certificates

### Local
- City/county ordinances
- School district rules
- Special district taxes

---

## Future Enhancements

### Planned
1. **Real-time tax calculation** - Calculate taxes on timecard entry
2. **What-if scenarios** - Preview tax impact of wage/deduction changes
3. **Automated W4 updates** - Update from IRS changes
4. **Enhanced multi-state** - Better credit calculations
5. **International expansion** - Support for more countries

### Under Consideration
1. **Machine learning** - Predict tax amounts
2. **Blockchain integration** - Immutable tax records
3. **API enhancements** - REST API for external systems

---

## Summary

The Symmetry Tax Calculation Service is a comprehensive payroll tax engine that:

1. **Integrates with third-party STE** for accurate, up-to-date tax calculations
2. **Handles complex scenarios** including multi-state, multi-local, pre-tax deductions
3. **Supports US and Canada** with state/provincial specific rules
4. **Maintains compliance** with federal, state, and local regulations
5. **Provides detailed logging** for auditing and troubleshooting
6. **Optimizes performance** through object pooling and efficient processing
7. **Enables accurate payroll** processing for diverse employee situations

The system processes approximately 85-95% of tax calculations automatically, with manual review needed only for complex edge cases.

---

**Version:** 1.0  
**Last Updated:** April 13, 2026  
**Document Owner:** Payroll Development Team
**Related Documents:**
- OT_Long_Day_Rule_Flow_Documentation.md
- GTN_Calculation_Flow.md
- Employee_W4_Management.md

