# FUTA BCR Credit Reduction Adjustment - Flow and Architecture Documentation

## Overview
The `adjustForFUTABCRCreditReduction` method is part of the Symmetry Tax Calculation Service that handles Federal Unemployment Tax Act (FUTA) Budget Control Resolution (BCR) Credit Reduction calculations for states that have outstanding federal unemployment insurance loans.

## Related JIRA Tickets

This feature was implemented and enhanced through the following JIRA tickets:

| Ticket | URL | Description |
|--------|-----|-------------|
| **CPY-18** | [View Ticket](https://castandcrew.atlassian.net/browse/CPY-18) | Initial FUTA BCR implementation |
| **CPY-618** | [View Ticket](https://castandcrew.atlassian.net/browse/CPY-618) | FUTA BCR enhancements and fixes |
| **CPY-3761** | [View Ticket](https://castandcrew.atlassian.net/browse/CPY-3761) | FUTA BCR calculation updates |
| **CPY-3936** | [View Ticket](https://castandcrew.atlassian.net/browse/CPY-3936) | FUTA BCR additional requirements |

**Note:** These tickets contain detailed business requirements, acceptance criteria, test cases, and implementation notes. Refer to them for complete historical context and decision-making rationale.

## Location
**File:** `SymmetryTaxCalculationServiceImpl.java`  
**Package:** `com.capspay.service.symmetry.impl`  
**Method:** `adjustForFUTABCRCreditReduction(GtnGrossData gtnData, List<GtnCalculatedTaxData> calculatedTaxes)`

## Purpose
This method calculates and applies additional FUTA taxes (ER_FUTA-SUP-BCR) for states with BCR credit reduction. When a state has outstanding unemployment insurance loans from the federal government, employers in that state must pay additional FUTA taxes.

---

## Architecture

### Component Diagram
```
┌─────────────────────────────────────────────────────────────────┐
│  Tax Calculation Service (SymmetryTaxCalculationServiceImpl)   │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  calculateTaxes()                                               │
│    │                                                             │
│    ├─► Calculate Standard Federal/State Taxes                   │
│    │                                                             │
│    ├─► loadSutaBasedTaxes()                                    │
│    │                                                             │
│    └─► Check FUTA Supplemental Taxes                           │
│         │                                                        │
│         ├─► adjustForFUTACreditReduction()                     │
│         │                                                        │
│         └─► adjustForFUTABCRCreditReduction()  ◄── Focus       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow Architecture

```
Input: GtnGrossData + List<GtnCalculatedTaxData>
   │
   ├─► Filter SUTA Taxes (ER_SUTA-000)
   │
   ├─► For Each State SUTA Tax:
   │    │
   │    ├─► Check Eligibility Conditions
   │    │    ├─ IsNoBillFutaCr flag
   │    │    ├─ IsBilling flag
   │    │    └─ BCR Rate > 0
   │    │
   │    ├─► Calculate BCR Tax Amount
   │    │    │
   │    │    ├─ Case 1: Wages Below FUTA Limit
   │    │    ├─ Case 2: Wages Partially Exceed Limit
   │    │    └─ Case 3: Wages Already Maxed Out
   │    │
   │    └─► Add BCR Tax to Collection
   │
   └─► Output: Updated calculatedTaxes List
```

---

## Detailed Flow

### Entry Point
The method is invoked from `calculateTaxes()` when specific conditions are met:

```java
// Line 517-520 in SymmetryTaxCalculationServiceImpl.java
if (gtnData.getHasFutaTaxes() == 1 
    && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) 
    && gtnData.getHasStateWithFutaCreditReduction() == 1) {
    
    adjustForFUTACreditReduction(gtnData, calculatedTaxes);
    adjustForFUTABCRCreditReduction(gtnData, calculatedTaxes);  // Our method
}
```

### Preconditions
1. **hasFutaTaxes = 1**: Employee is subject to FUTA taxes
2. **isNoBillFutaCr = 0 OR isBilling = 0**: FUTA credit reduction should be applied
3. **hasStateWithFutaCreditReduction = 1**: At least one state has FCR/BCR

---

## Step-by-Step Process Flow

### Step 1: Filter SUTA Taxes
```java
// Line 965
List<GtnCalculatedTaxData> calculateOtherStateSuta = calculatedTaxes.stream()
    .filter(tax -> tax.getTaxId().endsWith("-000-0000-ER_SUTA-000"))
    .collect(Collectors.toList());
```
**Purpose:** Extract all State Unemployment Tax Authority (SUTA) taxes from the calculated taxes list.
**Tax ID Pattern:** `XX-000-0000-ER_SUTA-000` where XX is the state code.

---

### Step 2: Process Each SUTA Tax (Lines 966-998)

For each SUTA tax found, the method executes the following logic:

#### 2.1 Eligibility Check (Lines 967-968)
```java
if ((gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0)
    && getRateFcrBCR(gtnData, calculatedTax.getTaxId().substring(0, 2)).compareTo(BigDecimal.ZERO) > 0)
```

**Conditions:**
- **Business Rule Check:** `isNoBillFutaCr == 0` OR `isBilling == 0`
- **Rate Check:** BCR rate for the state must be greater than zero

**Helper Method:** `getRateFcrBCR(GtnGrossData, String state)`
- Searches `gtnData.getFcrBCRList()` for matching state
- Returns the BCR rate for that state
- Returns `BigDecimal.ZERO` if state not found

---

#### 2.2 Prepare Tax Description (Line 970)
```java
String bcrTaxDesc = gtnData.getApplicableTaxList().get("00-000-0000-ER_FUTA-SUP-BCR") 
                    + " - " + calculatedTax.getTaxId().substring(0, 2);
```
**Format:** Base description + " - " + State Code  
**Example:** "FUTA BCR Supplemental - CA"

---

### Step 3: Three Calculation Scenarios

The method handles three distinct scenarios based on wage limits:

#### **Scenario 1: Current Wages + Accumulated Wages < FUTA Subject Wages** (Lines 971-978)

```java
if (gtnData.getAdditionalBCRSutaWages().add(calculatedTax.getTaxGrossSubjectWages())
    .compareTo(gtnData.getFutaSubjectWages()) < 0)
```

**Condition:** Total BCR SUTA wages haven't reached FUTA wage limit yet.

**Actions:**
1. **Accumulate Wages:**
   ```java
   gtnData.setAdditionalBCRSutaWages(
       gtnData.getAdditionalBCRSutaWages().add(calculatedTax.getTaxGrossSubjectWages())
   );
   ```

2. **Calculate BCR Tax:**
   ```java
   gtnData.setAdditionalFuta(
       calculatedTax.getTaxGrossSubjectWages()
       .multiply(getRateFcrBCR(gtnData, stateCode).setScale(6, RoundingMode.HALF_UP))
   );
   ```
   Formula: `BCR Tax = Subject Wages × BCR Rate`

3. **Add Tax Record:**
   - Tax ID: `XX-000-0000-ER_FUTA-SUP-BCR`
   - Tax Geo Code: `XX-000-0000`
   - Subject Wages: Full subject wages amount
   - Tax Amount: Calculated BCR tax
   - Calculation Method: PERCENTAGE_CALCULATION

---

#### **Scenario 2: Accumulated Wages < FUTA Limit BUT Adding Current Would Exceed** (Lines 980-988)

```java
else if (gtnData.getAdditionalBCRSutaWages().compareTo(gtnData.getFutaSubjectWages()) < 0)
```

**Condition:** Previous BCR wages are below limit, but adding current wages would exceed it.

**Actions:**
1. **Calculate Partial Tax:**
   ```java
   gtnData.setAdditionalFuta(
       (gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalBCRSutaWages()))
       .multiply(getRateFcrBCR(gtnData, stateCode).setScale(6, RoundingMode.HALF_UP))
   );
   ```
   Formula: `BCR Tax = (FUTA Limit - Accumulated BCR Wages) × BCR Rate`

2. **Calculate Prorated Subject Wages:**
   ```java
   taxSubjectWages = gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalBCRSutaWages())
   ```

3. **Set Wages to Maximum:**
   ```java
   gtnData.setAdditionalBCRSutaWages(gtnData.getFutaSubjectWages());
   ```

4. **Add Tax Record** with prorated values

---

#### **Scenario 3: Already Maxed Out** (Lines 989-996)

```java
else {
    // Already Maxed Out
}
```

**Condition:** BCR SUTA wages have already reached or exceeded FUTA limit.

**Actions:**
1. **Calculate Tax (for tracking):**
   ```java
   gtnData.setAdditionalFuta(
       gtnData.getFutaSubjectWages()
       .multiply(getRateFcrBCR(gtnData, stateCode).setScale(2, RoundingMode.HALF_UP))
   );
   ```

2. **Add Tax Record with Zero Amounts:**
   - Subject Wages: `BigDecimal.ZERO`
   - Tax Amount: `BigDecimal.ZERO`
   - Purpose: Tracking/audit trail that limit was reached

---

### Step 4: Add Tax to Collection

The `addTax()` helper method (Lines 1001-1022) creates a new `GtnCalculatedTaxData` object:

```java
private void addTax(List<GtnCalculatedTaxData> calculatedTaxes, 
                    String taxId, String taxGeoCode,
                    BigDecimal taxGrossWages, 
                    BigDecimal taxGrossSubjectWages, 
                    BigDecimal taxSubjectWages, 
                    BigDecimal taxAmount,
                    String description, 
                    String payType, 
                    BigDecimal percentage, 
                    String calcBy,
                    Long timecardHeaderId)
```

**Parameters Populated:**
- `taxId`: State-specific BCR tax identifier (e.g., "CA-000-0000-ER_FUTA-SUP-BCR")
- `taxGeoCode`: Geographic code (e.g., "CA-000-0000")
- `taxGrossWages`: Total gross wages
- `taxGrossSubjectWages`: Gross wages subject to tax
- `taxSubjectWages`: Actual wages used for calculation (may be limited)
- `taxAmount`: Calculated BCR tax amount
- `description`: Descriptive text for the tax
- `calcBy`: "PERCENTAGE_CALCULATION"
- `timecardHeaderId`: Reference to timecard

---

## Key Data Structures

### GtnGrossData
```java
public class GtnGrossData {
    // FUTA-related fields
    private int hasFutaTaxes;                          // Flag: Employee subject to FUTA
    private int isNoBillFutaCr;                        // Flag: Don't bill FUTA CR
    private int isBilling;                             // Flag: Billing calculation
    private int hasStateWithFutaCreditReduction;       // Flag: State has FCR/BCR
    
    // BCR-specific fields
    private BigDecimal additionalBCRSutaWages;         // Accumulated BCR SUTA wages
    private BigDecimal futaSubjectWages;               // FUTA wage limit
    private BigDecimal additionalFuta;                 // Calculated additional FUTA
    
    // Reference data
    private List<GtnFcrBCRData> fcrBCRList;           // BCR rates by state
    private Map<String, String> applicableTaxList;     // Tax descriptions
    private Long timecardHeaderId;                     // Timecard reference
}
```

### GtnFcrBCRData
```java
public class GtnFcrBCRData {
    private BigDecimal rateFcrBCR;    // BCR rate for the state
    private String state;              // State code (e.g., "CA", "NY")
}
```

### GtnCalculatedTaxData
```java
public class GtnCalculatedTaxData {
    private String taxId;                  // Tax identifier
    private String taxGeoCode;             // Geographic code
    private BigDecimal taxGrossWages;      // Total gross wages
    private BigDecimal taxGrossSubjectWages; // Subject wages
    private BigDecimal taxSubjectWages;    // Actual taxable wages
    private BigDecimal taxAmount;          // Calculated tax
    private String taxDescription;         // Description
    private String taxPayType;             // Payment type
    private BigDecimal taxPercentage;      // Tax percentage
    private String calcBy;                 // Calculation method
    private Long timecardHeaderId;         // Timecard reference
}
```

---

## Tax ID Naming Convention

### Pattern
```
XX-000-0000-ER_FUTA-SUP-BCR
│  │   │    │       │   │
│  │   │    │       │   └─ BCR (Budget Control Resolution)
│  │   │    │       └───── SUP (Supplemental)
│  │   │    └───────────── ER_FUTA (Employer FUTA)
│  │   └────────────────── Local/County code (000-0000)
│  └────────────────────── Always 000
└───────────────────────── State code (2 digits)
```

### Examples
- California: `06-000-0000-ER_FUTA-SUP-BCR`
- New York: `36-000-0000-ER_FUTA-SUP-BCR`
- Connecticut: `09-000-0000-ER_FUTA-SUP-BCR`

---

## Business Rules

### 1. **FUTA Wage Base Limit**
- Standard FUTA applies to first $7,000 of wages per employee per year
- BCR is calculated on same wage base
- Method tracks accumulated wages to not exceed limit

### 2. **Credit Reduction States**
- States with outstanding federal unemployment loans face credit reduction
- Employers must pay additional FUTA tax
- BCR rate varies by state and year

### 3. **Billing Rules**
- BCR can be excluded from client billing (`isNoBillFutaCr == 1`)
- Separate flag for billing vs EOR calculations (`isBilling`)

### 4. **Rounding Rules**
- BCR Rate: 6 decimal places (HALF_UP)
- Tax Amount: 2 decimal places (HALF_UP)
- Applied via `setScale()` method

### 5. **Calculation Method**
- Always uses PERCENTAGE_CALCULATION
- Formula: Wages × BCR Rate

---

## Integration Points

### Upstream Dependencies
1. **calculateTaxes()** - Main orchestrator
2. **loadSutaBasedTaxes()** - Provides SUTA taxes to process
3. **GtnGrossData** - Input data with employee/wage information

### Downstream Dependencies
1. **Tax Persistence** - Calculated taxes saved to database
2. **Payroll Processing** - BCR taxes included in payroll
3. **Reporting** - BCR taxes appear on tax reports

---

## Error Handling

### Current Implementation
- No explicit exception handling in this method
- Relies on upstream `calculateTaxes()` try-catch block
- Null safety through stream filter operations

### Potential Issues
1. **Null GtnGrossData fields** - Could cause NullPointerException
2. **Empty fcrBCRList** - Handled by returning ZERO rate
3. **Invalid state codes** - Handled gracefully (no match = no BCR)

---

## Performance Considerations

### Efficiency
- **Stream Operations:** Uses Java 8 streams for filtering (efficient)
- **Loop Complexity:** O(n) where n = number of SUTA taxes
- **Inner Loop:** O(m) where m = number of states in fcrBCRList

### Optimization Opportunities
1. **Cache BCR rates** in a HashMap for O(1) lookup vs O(m) iteration
2. **Pre-filter** SUTA taxes with BCR rates before processing
3. **Batch database operations** for API logging

---

## Testing Scenarios

### Test Case 1: Single State, Below FUTA Limit
```
Given: 
- Employee in CA with $5,000 subject wages
- CA BCR rate = 0.003 (0.3%)
- No prior BCR wages

Expected:
- additionalBCRSutaWages = $5,000
- additionalFuta = $15.00 ($5,000 × 0.003)
- Tax record created with full amount
```

### Test Case 2: Multiple States, Exceeds FUTA Limit
```
Given:
- Employee works in CA and NY
- CA: $6,000 subject wages, BCR rate = 0.003
- NY: $3,000 subject wages, BCR rate = 0.0045
- FUTA limit = $7,000

Expected:
- CA BCR: $6,000 × 0.003 = $18.00
- NY BCR: $1,000 × 0.0045 = $4.50 (prorated)
- Total BCR wages capped at $7,000
```

### Test Case 3: Already Maxed Out
```
Given:
- Prior BCR wages = $7,000
- Additional CA wages = $2,000
- CA BCR rate = 0.003

Expected:
- No additional BCR calculated
- Tax record created with $0 amounts
- Tracking/audit purposes only
```

### Test Case 4: No BCR States
```
Given:
- Employee in state without BCR
- getRateFcrBCR returns ZERO

Expected:
- Eligibility check fails
- No tax records created
- Method completes silently
```

### Test Case 5: Billing Exclusion
```
Given:
- isNoBillFutaCr = 1
- isBilling = 1

Expected:
- Eligibility check fails
- No BCR taxes calculated
```

---

## Related Methods

### adjustForFUTACreditReduction()
Similar method that handles standard FUTA Credit Reduction (not BCR):
- Lines 922-961
- Uses `getRateFcr()` instead of `getRateFcrBCR()`
- Creates `ER_FUTA-SUP` taxes instead of `ER_FUTA-SUP-BCR`
- Same three-scenario logic

### getRateFcrBCR()
Helper method to retrieve BCR rate:
```java
// Lines 4018-4026
public BigDecimal getRateFcrBCR(GtnGrossData gtnData, String state) {
    List<GtnFcrBCRData> fcrBCRList = gtnData.getFcrBCRList();
    for (GtnFcrBCRData gtnFcrBCRData : fcrBCRList) {
        if (state.equals(gtnFcrBCRData.getState())) {
            return gtnFcrBCRData.getRateFcrBCR();
        }
    }
    return BigDecimal.ZERO;
}
```

### addTax()
Generic helper to create tax records:
- Lines 1001-1022
- Populates `GtnCalculatedTaxData` object
- Includes API logging
- Adds to collection

---

## Sequence Diagram

```
┌─────────┐                ┌──────────────────┐         ┌───────────┐
│ Caller  │                │ adjustForFUTA... │         │ getRateFcr│
│         │                │ BCRCreditReduction│         │    BCR    │
└────┬────┘                └─────────┬────────┘         └─────┬─────┘
     │                               │                        │
     │ invoke(gtnData, taxes)        │                        │
     │──────────────────────────────>│                        │
     │                               │                        │
     │                               │ Filter SUTA taxes      │
     │                               │──────────┐             │
     │                               │          │             │
     │                               │<─────────┘             │
     │                               │                        │
     │                               │ For each SUTA:         │
     │                               │                        │
     │                               │ Get BCR Rate           │
     │                               │───────────────────────>│
     │                               │                        │
     │                               │ Return rate            │
     │                               │<───────────────────────│
     │                               │                        │
     │                               │ Check eligibility      │
     │                               │──────────┐             │
     │                               │          │             │
     │                               │<─────────┘             │
     │                               │                        │
     │                               │ Determine scenario     │
     │                               │──────────┐             │
     │                               │          │             │
     │                               │<─────────┘             │
     │                               │                        │
     │                               │ Calculate BCR tax      │
     │                               │──────────┐             │
     │                               │          │             │
     │                               │<─────────┘             │
     │                               │                        │
     │                               │ addTax()               │
     │                               │──────────┐             │
     │                               │          │             │
     │                               │<─────────┘             │
     │                               │                        │
     │ Updated taxes list            │                        │
     │<──────────────────────────────│                        │
     │                               │                        │
```

---

## Configuration and Setup

### Prerequisites
1. **State BCR Data**: `fcrBCRList` must be populated with current BCR rates
2. **Tax Descriptions**: `applicableTaxList` must contain base description for "00-000-0000-ER_FUTA-SUP-BCR"
3. **Employee Setup**: Employee must have proper state work locations configured
4. **FUTA Setup**: Employee must be FUTA-eligible (not exempt)

### Configuration Points
- BCR rates stored in database (likely state tax configuration table)
- Loaded into `GtnGrossData` before tax calculation begins
- Updated annually based on federal guidance

---

## Regulatory Compliance

### Federal Requirements
- **FUTA Section 3302**: Defines credit reduction mechanism
- **DOL Guidance**: Department of Labor publishes annual BCR rates
- **IRS Form 940**: Employer's Annual Federal Unemployment Tax Return includes BCR

### State Considerations
- States with outstanding Title XII loans subject to BCR
- Multi-year loan situations increase BCR rate
- Employers in these states pay additional 0.3% (or more) per year

---

## Maintenance Notes

### Annual Updates Required
1. **BCR Rate Table**: Update with new rates from DOL/IRS
2. **State List**: Add/remove states based on loan status
3. **Testing**: Verify calculations match federal tables

### Code Review Checklist
- [ ] BCR rates loaded correctly from database
- [ ] Wage accumulation logic handles edge cases
- [ ] Rounding follows federal guidelines
- [ ] Tax IDs follow naming convention
- [ ] Logging captures key decision points
- [ ] Performance acceptable for batch processing

---

## Logging and Debugging

### Current Logging
Limited to `addTax()` method via `commonDao.saveAPILog()`:
```java
commonDao.saveAPILog("saveEorTax", 
    "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages(),
    "taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + 
    " and taxData.taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(), 
    "");
```

### Recommended Additional Logging
1. Entry point with employee ID and timecard ID
2. BCR rate retrieved for each state
3. Scenario determination (1, 2, or 3)
4. Wage accumulation values
5. Exit point with total BCR taxes calculated

---

## Future Enhancements

### Potential Improvements
1. **Rate Caching**: HashMap for O(1) BCR rate lookup
2. **Validation**: Input validation for null/invalid data
3. **Audit Trail**: Enhanced logging for compliance
4. **Unit Tests**: Comprehensive test coverage for all scenarios
5. **Documentation**: Inline comments explaining business rules
6. **Error Handling**: Graceful handling of data issues
7. **Performance**: Batch processing optimization

### Refactoring Opportunities
1. Extract scenario logic into separate methods
2. Create BCR-specific DTO to encapsulate calculation details
3. Implement strategy pattern for different calculation scenarios
4. Add builder pattern for tax record creation

---

## Glossary

| Term | Definition |
|------|------------|
| **BCR** | Budget Control Resolution - Additional FUTA credit reduction |
| **FUTA** | Federal Unemployment Tax Act - Federal unemployment insurance tax |
| **SUTA** | State Unemployment Tax Authority - State unemployment insurance tax |
| **FCR** | FUTA Credit Reduction - Standard credit reduction |
| **ER** | Employer - Indicates employer-paid tax (vs employee-paid) |
| **SUP** | Supplemental - Additional tax beyond standard rate |
| **Subject Wages** | Wages subject to the tax (may be limited by wage base) |
| **Gross Wages** | Total wages before deductions |
| **YTD** | Year-to-date - Accumulated values for the year |
| **EOR** | Employer of Record - The legal employer |

---

## Contact and Support

### Code Ownership
- **Service**: SymmetryTaxCalculationService
- **Implementation**: SymmetryTaxCalculationServiceImpl
- **Package**: com.capspay.service.symmetry.impl

### Related Documentation
- FUTA Credit Reduction documentation
- State unemployment tax configuration
- Payroll tax calculation guide
- Symmetry Tax Engine integration guide

---

## Version History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-04-01 | System | Initial documentation created |

---

## Summary

The `adjustForFUTABCRCreditReduction` method is a critical component of the payroll tax calculation system that ensures compliance with federal FUTA BCR requirements. It:

1. **Identifies** states with BCR obligations
2. **Calculates** additional employer FUTA taxes based on BCR rates
3. **Tracks** wage accumulation to respect FUTA wage base limits
4. **Handles** three distinct scenarios based on wage thresholds
5. **Creates** proper tax records for payroll processing and reporting

The method demonstrates sophisticated business logic to handle complex federal tax regulations while maintaining data integrity and accuracy.
