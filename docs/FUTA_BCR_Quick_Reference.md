# FUTA BCR Credit Reduction - Quick Reference Guide

## Method Signature
```java
void adjustForFUTABCRCreditReduction(
    GtnGrossData gtnData, 
    List<GtnCalculatedTaxData> calculatedTaxes
)
```

**Location:** `SymmetryTaxCalculationServiceImpl.java` (Lines 964-999)

---

## Purpose in One Sentence
Calculates and applies additional Federal Unemployment Tax Act (FUTA) Budget Control Resolution (BCR) supplemental taxes for states with outstanding federal unemployment insurance loans.

---

## When It's Called

### Entry Point (Line 520)
```java
if (gtnData.getHasFutaTaxes() == 1 
    && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) 
    && gtnData.getHasStateWithFutaCreditReduction() == 1) {
    
    adjustForFUTACreditReduction(gtnData, calculatedTaxes);
    adjustForFUTABCRCreditReduction(gtnData, calculatedTaxes);  // ← HERE
}
```

### Prerequisites
✅ Employee is FUTA-eligible  
✅ FUTA credit reduction applies (billing rules)  
✅ At least one state has BCR

---

## Algorithm in 5 Steps

1. **Filter** SUTA taxes from calculated tax list
2. **For each** SUTA tax:
   - Get BCR rate for the state
   - Check if BCR should be calculated
3. **Determine scenario** based on wage limits:
   - Below limit → Full calculation
   - Partial overage → Prorated calculation
   - Already maxed → $0 tracking record
4. **Calculate** BCR tax amount
5. **Add** tax record to collection

---

## Three Scenarios Explained

### Scenario 1: Below FUTA Limit
**Condition:** `(accumulatedBCRWages + currentWages) < futaLimit`

**Action:**
- Add full current wages to accumulator
- Calculate: `currentWages × BCR_Rate`
- Create tax record with full amount

**Example:**
```
Accumulated: $0
Current: $5,000
FUTA Limit: $7,000
BCR Rate: 0.003
→ Tax = $5,000 × 0.003 = $15.00
→ New Accumulated = $5,000
```

---

### Scenario 2: Partial Overage
**Condition:** `accumulatedBCRWages < futaLimit < (accumulatedBCRWages + currentWages)`

**Action:**
- Calculate remaining capacity: `futaLimit - accumulatedBCRWages`
- Calculate: `remainingCapacity × BCR_Rate`
- Set accumulator to FUTA limit

**Example:**
```
Accumulated: $6,000
Current: $3,000
FUTA Limit: $7,000
BCR Rate: 0.003
→ Remaining = $7,000 - $6,000 = $1,000
→ Tax = $1,000 × 0.003 = $3.00
→ New Accumulated = $7,000 (capped)
```

---

### Scenario 3: Already Maxed Out
**Condition:** `accumulatedBCRWages >= futaLimit`

**Action:**
- Create tax record with $0 amount
- For audit/tracking purposes only
- No actual tax calculated

**Example:**
```
Accumulated: $7,000+
Current: $2,000
FUTA Limit: $7,000
→ Tax = $0.00 (limit reached)
→ Record created for compliance
```

---

## Key Variables

| Variable | Type | Purpose |
|----------|------|---------|
| `additionalBCRSutaWages` | BigDecimal | Accumulated BCR SUTA wages (running total) |
| `futaSubjectWages` | BigDecimal | FUTA wage base limit (typically $7,000) |
| `additionalFuta` | BigDecimal | Calculated BCR tax amount |
| `fcrBCRList` | List | BCR rates by state |
| `taxGrossSubjectWages` | BigDecimal | Current SUTA tax subject wages |

---

## Tax ID Format

```
XX-000-0000-ER_FUTA-SUP-BCR
│  │   │    │       │   │
│  │   │    │       │   └─ BCR (Budget Control Resolution)
│  │   │    │       └───── SUP (Supplemental)
│  │   │    └───────────── ER_FUTA (Employer FUTA tax)
│  │   └────────────────── Local code (always 000-0000)
│  └────────────────────── County code (always 000)
└───────────────────────── State code (e.g., 06=CA, 36=NY)
```

**Examples:**
- California: `06-000-0000-ER_FUTA-SUP-BCR`
- New York: `36-000-0000-ER_FUTA-SUP-BCR`

---

## Calculation Formula

### Basic Formula
```
BCR Tax = Subject Wages × BCR Rate
```

### With Rounding
```java
BigDecimal bcrTax = subjectWages
    .multiply(bcrRate.setScale(6, RoundingMode.HALF_UP))
    .setScale(2, RoundingMode.HALF_UP);
```

**Precision:**
- BCR Rate: 6 decimal places
- Tax Amount: 2 decimal places
- Rounding: HALF_UP

---

## Helper Methods Used

### getRateFcrBCR()
```java
public BigDecimal getRateFcrBCR(GtnGrossData gtnData, String state)
```
**Purpose:** Retrieve BCR rate for a specific state  
**Returns:** BCR rate as BigDecimal, or ZERO if state not found

### addTax()
```java
private void addTax(List<GtnCalculatedTaxData> calculatedTaxes, 
                    String taxId, String taxGeoCode, ...)
```
**Purpose:** Create and add tax record to collection  
**Side Effect:** Logs to API_Log table

---

## Data Flow Summary

```
INPUT
  ├─ GtnGrossData (employee/wage data)
  └─ List<GtnCalculatedTaxData> (existing taxes)
        │
        ▼
  FILTER SUTA Taxes
        │
        ▼
  FOR EACH STATE
        ├─ Get BCR Rate
        ├─ Check Eligibility
        ├─ Determine Scenario
        ├─ Calculate Tax
        └─ Create Record
        │
        ▼
OUTPUT
  └─ Updated List<GtnCalculatedTaxData> (with BCR taxes)
```

---

## Business Rules Checklist

- [ ] BCR only applies to states with federal UI loans
- [ ] BCR calculated on same wage base as FUTA ($7,000)
- [ ] Wage accumulation tracks per employee per year
- [ ] BCR can be excluded from client billing
- [ ] Rate varies by state and year
- [ ] Always employer-paid (not employee deduction)
- [ ] Calculated after standard FUTA taxes

---

## Common Pitfalls

### ❌ Incorrect State Code Extraction
```java
// WRONG
String stateCode = calculatedTax.getTaxId().split("-")[0];

// CORRECT
String stateCode = calculatedTax.getTaxId().substring(0, 2);
```

### ❌ Ignoring Wage Limit
```java
// WRONG: Always apply full wages
taxAmount = wages.multiply(rate);

// CORRECT: Check against limit first
if (accumulated.add(wages).compareTo(limit) < 0) {
    taxAmount = wages.multiply(rate);
}
```

### ❌ Wrong Rounding
```java
// WRONG: Default rounding
rate.setScale(6)

// CORRECT: Explicit rounding mode
rate.setScale(6, RoundingMode.HALF_UP)
```

---

## Testing Quick Reference

### Test Data Setup
```java
GtnGrossData testData = new GtnGrossData();
testData.setFutaSubjectWages(new BigDecimal("7000.00"));
testData.setAdditionalBCRSutaWages(BigDecimal.ZERO);
testData.setIsNoBillFutaCr(0);
testData.setIsBilling(0);

GtnFcrBCRData ca = new GtnFcrBCRData();
ca.setState("06");
ca.setRateFcrBCR(new BigDecimal("0.003"));

List<GtnFcrBCRData> rates = new ArrayList<>();
rates.add(ca);
testData.setFcrBCRList(rates);
```

### Assertions
```java
// Verify tax created
assertEquals(1, bcrTaxes.size());

// Verify tax ID format
assertTrue(bcrTax.getTaxId().endsWith("-ER_FUTA-SUP-BCR"));

// Verify calculation
BigDecimal expected = wages.multiply(new BigDecimal("0.003"))
    .setScale(2, RoundingMode.HALF_UP);
assertEquals(expected, bcrTax.getTaxAmount());

// Verify wage accumulation
assertEquals(expectedWages, gtnData.getAdditionalBCRSutaWages());
```

---

## Debugging Checklist

When BCR taxes are missing or incorrect:

1. **Check Preconditions**
   - [ ] `hasFutaTaxes == 1`?
   - [ ] `hasStateWithFutaCreditReduction == 1`?
   - [ ] Billing flags correct?

2. **Check BCR Rate Data**
   - [ ] `fcrBCRList` populated?
   - [ ] State code matches?
   - [ ] Rate > 0?

3. **Check SUTA Taxes**
   - [ ] SUTA taxes calculated?
   - [ ] Tax ID ends with `ER_SUTA-000`?
   - [ ] Subject wages > 0?

4. **Check Wage Limits**
   - [ ] `futaSubjectWages` set correctly?
   - [ ] `additionalBCRSutaWages` initialized?
   - [ ] Not already maxed out?

5. **Check Calculation**
   - [ ] Correct scenario applied?
   - [ ] Rounding correct?
   - [ ] Tax amount reasonable?

---

## Performance Metrics

### Complexity
- **Time Complexity:** O(n × m)
  - n = number of SUTA taxes
  - m = number of states in fcrBCRList
- **Space Complexity:** O(k)
  - k = number of BCR taxes created

### Optimization Opportunities
1. Cache BCR rates in HashMap (O(1) lookup vs O(m))
2. Filter SUTA taxes with BCR rates upfront
3. Batch API logging calls

---

## Integration Points

### Upstream
- `calculateTaxes()` - Main orchestrator
- `loadSutaBasedTaxes()` - Provides SUTA taxes

### Downstream
- Tax persistence layer
- Payroll processing
- Tax reporting
- Form 940 preparation

---

## Related Methods

| Method | Purpose | Similarity |
|--------|---------|------------|
| `adjustForFUTACreditReduction()` | Standard FCR calculation | Same logic, different tax type |
| `getRateFcr()` | Get FCR rate | Same pattern as `getRateFcrBCR()` |
| `getRateFcrBCR()` | Get BCR rate | Helper for this method |
| `addTax()` | Create tax record | Used by all tax adjustments |

---

## Regulatory References

- **FUTA:** Federal Unemployment Tax Act (26 U.S. Code Chapter 23)
- **Section 3302:** FUTA Credits
- **DOL Guidance:** Annual credit reduction notices
- **IRS Form 940:** Schedule A includes BCR

---

## Annual Maintenance

### Required Updates (Typically in November/December)
1. ✅ Update BCR rate table with IRS-published rates
2. ✅ Add/remove states based on loan status
3. ✅ Update FUTA wage base limit (if changed)
4. ✅ Test calculations against IRS examples
5. ✅ Verify reporting formats still correct

---

## Code Location Reference

```
File: SymmetryTaxCalculationServiceImpl.java
Package: com.capspay.service.symmetry.impl

Line 964-999:   adjustForFUTABCRCreditReduction()
Line 4018-4026: getRateFcrBCR()
Line 1001-1022: addTax()
Line 517-521:   Calling context
```

---

## Contact for Questions

- **Tax Calculation Logic:** Review with Payroll Tax Team
- **Symmetry Integration:** Symmetry Tax Engine documentation
- **Regulatory Compliance:** Consult with Tax Compliance Officer
- **Code Issues:** Open ticket in issue tracking system

---

## Quick Troubleshooting Guide

| Symptom | Likely Cause | Solution |
|---------|--------------|----------|
| No BCR taxes created | Eligibility check fails | Verify preconditions and flags |
| Wrong tax amount | Incorrect rate or rounding | Check fcrBCRList and precision |
| Duplicate BCR taxes | Multiple SUTA for same state | Check SUTA filtering logic |
| Always $0 BCR | Already maxed out | Check wage accumulation |
| NullPointerException | Missing data | Validate GtnGrossData setup |
| Wrong state code | Tax ID parsing error | Verify substring(0, 2) logic |

---

## Example: California Employee

```java
// Setup
Employee: John Doe (EOR_Employee_Id: 12345)
State: California (Code: 06)
FUTA Wage Limit: $7,000
CA BCR Rate: 0.003 (0.3%)

// Payroll 1 (January)
Gross Wages: $5,000
SUTA Subject Wages: $5,000
BCR Tax = $5,000 × 0.003 = $15.00
Accumulated BCR Wages = $5,000

// Payroll 2 (February)
Gross Wages: $4,000
SUTA Subject Wages: $4,000
Remaining Capacity = $7,000 - $5,000 = $2,000
BCR Tax = $2,000 × 0.003 = $6.00
Accumulated BCR Wages = $7,000 (capped)

// Payroll 3 (March)
Gross Wages: $3,000
SUTA Subject Wages: $3,000
Already Maxed Out
BCR Tax = $0.00 (tracking only)
Accumulated BCR Wages = $7,000 (no change)

// Total YTD BCR Tax: $21.00
```

---

## State Codes Reference

Common states with historical BCR (for reference):

| State | Code | Historical BCR? |
|-------|------|-----------------|
| California | 06 | Yes (various years) |
| New York | 36 | Yes (various years) |
| Connecticut | 09 | Yes (various years) |
| Virgin Islands | 78 | Yes (various years) |

**Note:** BCR states change annually based on federal loan status.

---

## Version Control

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-04-01 | Initial quick reference guide |

---

**Last Updated:** April 1, 2026  
**Document Owner:** Development Team  
**Review Frequency:** Annually (or when tax law changes)

