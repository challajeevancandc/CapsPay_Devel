# Symmetry Tax Calculation - Quick Reference Guide

## Quick Start

### Basic Tax Calculation
```java
// 1. Get STE calculator
STEPayrollCalculator ste = steObjectPool.get();

// 2. Prepare gross data
GtnGrossData gtnData = prepareGrossData(invoiceGroupId);

// 3. Calculate taxes
List<GtnCalculatedTaxData> taxes = symmetryTaxCalculationService.calculateTaxes(ste, gtnData);

// 4. Save taxes
gtnCalculationDao.saveOrUpdateEorTaxes(taxes);
```

---

## Common Tax IDs

### Federal
| Tax ID | Description | Rate | Who Pays |
|--------|-------------|------|----------|
| 00-000-0000-FIT-000 | Federal Income Tax | Variable | Employee |
| 00-000-0000-FICA-000 | Social Security | 6.2% | Both |
| 00-000-0000-MEDI-000 | Medicare | 1.45% | Both |
| 00-000-0000-MEDI2-000 | Additional Medicare | 0.9% | Employee |
| 00-000-0000-ER_FUTA-000 | Federal Unemployment | 0.6% | Employer |

### State (Examples)
| Tax ID | Description | State | Who Pays |
|--------|-------------|-------|----------|
| 06-000-0000-SIT-000 | State Income Tax | CA | Employee |
| 06-000-0000-SDI-000 | Disability Insurance | CA | Employee |
| 06-000-0000-ER_SUTA-000 | Unemployment Tax | CA | Employer |
| 36-000-0000-SIT-000 | State Income Tax | NY | Employee |
| 36-000-0000-FLI-000 | Family Leave | NY | Employee |
| 34-000-0000-SUI-000 | Unemployment Insurance | NJ | Employee |

---

## Pay Frequency Codes

| Code | Description | Periods/Year |
|------|-------------|--------------|
| W | Weekly | 52 |
| B | Bi-weekly | 26 |
| S | Semi-monthly | 24 |
| M | Monthly | 12 |
| Q | Quarterly | 4 |
| A | Annually | 1 |
| D | Daily | 365 |

---

## Filing Status Codes

### Federal
| Code | Description |
|------|-------------|
| S | Single |
| M | Married |
| H | Head of Household |
| MJ | Married filing jointly |
| MS | Married filing separately |

---

## Location Code Format

**Pattern:** `{StateCode}-{CountyCode}-{MuniCode}`

**Examples:**
- `06-037-0000` - California, Los Angeles County
- `36-061-0000` - New York, New York County (Manhattan)
- `42-101-0000` - Pennsylvania, Philadelphia County
- `41-051-1136645` - Oregon, Multnomah County, Portland

**State Codes:** 2-digit FIPS codes
**County Codes:** 3-digit FIPS codes
**Muni Codes:** 7-digit FIPS codes or custom

---

## Key Methods

### Main Calculation Methods
```java
// US Tax Calculation
List<GtnCalculatedTaxData> calculateTaxes(
    STEPayrollCalculator ste, 
    GtnGrossData gtnData
)

// FLI Tax Calculation (NY, NJ specific)
List<GtnCalculatedTaxData> calculateFLITaxes(
    STEPayrollCalculator ste,
    GtnGrossData gtnData
)

// Canada Tax Calculation
Boolean calculateCanadaTaxes(
    Long invoiceGroupId, 
    Integer userId
)
```

### Helper Methods
```java
// Load federal wages and parameters
void loadFederalWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData)

// Load state wages and parameters
void loadStateWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData)

// Load local taxes
void loadLocalTaxes(STEPayrollCalculator ste, GtnGrossData gtnData)

// Load pre-tax deductions
void loadPreTaxDeductions(STEPayrollCalculator ste, GtnGrossData gtnData)

// Retrieve calculated taxes
List<GtnCalculatedTaxData> retrieveTaxes(STEPayrollCalculator ste, GtnGrossData gtnData)
```

---

## Pre-Tax Deduction Types

### Benefit Types
| Type | Description | Federal | FICA/Med | State | Notes |
|------|-------------|---------|----------|-------|-------|
| _401K | 401(k) Plan | ✓ | ✗ | ✓* | *Not PA |
| _403B | 403(b) Plan | ✓ | ✗ | ✓* | *Not PA |
| _457 | 457 Plan | ✓ | ✗ | ✓ | |
| _125 | Section 125 | ✓ | ✗ | ✓* | *Special NJ rules |
| HSA | Health Savings | ✓ | ✓ | ✓ | |
| FSA | Flex Spending | ✓ | ✗ | ✓ | |
| _SimpleIRA | Simple IRA | ✓ | ✗ | ✓* | *Not PA |
| NQDC | Non-Qualified DC | ✓ | ✗ | ✗ | FIT only |

---

## State Special Rules

### California (06)
- **SDI:** Required for most employees
- **Non-Resident SDI:** Special wage type exclusions
- **Supplemental:** Flat 10.23% rate option
- **2020+ Rule:** SUTA calculated on work state only (not resident)

### Pennsylvania (42)
- **No 401K Deduction:** State doesn't allow retirement plan deductions
- **School District:** Both resident and work locations
- **EMST:** Emergency Medical Services Tax in some districts
- **Local EIT:** Over 3,000 taxing authorities

### New York (36)
- **NYC Tax:** Separate from state
- **Yonkers Tax:** Additional local tax
- **MCTMT:** Employer tax for MTA region
- **FLI:** Family Leave Insurance required

### New Jersey (34)
- **Three Insurances:** SUI, SDI, FLI all apply
- **No Reciprocity:** With any other state
- **S125 Handling:** Special rules for cafeteria plans

### Ohio (39)
- **School District:** CSD tax based on residence
- **600+ Municipalities:** Each with own tax rate
- **JEDD/JEDZ:** Joint development districts

### Oregon (41)
- **No Sales Tax:** But has statewide transit tax
- **TriMet:** Portland metro area transit tax
- **Metro SHS:** Supportive Housing Services tax
- **Eugene CSPT:** Community Safety Payroll Tax

### Washington (53)
- **No Income Tax:** State or local
- **PFML:** Paid Family Medical Leave
- **LTI:** Long-Term Care (WA Cares)

---

## Common Calculation Scenarios

### Scenario 1: Simple Single-State Employee
```
Employee lives in CA, works in CA
Regular pay: $5,000
No deductions

Taxes:
- FIT (based on W4)
- FICA: $310 (6.2%)
- Medicare: $72.50 (1.45%)
- CA SIT (based on W4)
- CA SDI: ~$50 (1%)
- ER_FICA: $310
- ER_Medicare: $72.50
- ER_FUTA: $30 (0.6% up to $7K)
- ER_SUTA: Varies by rate
```

### Scenario 2: Multi-State Employee
```
Employee lives in NY, works in NY ($3K) and NJ ($2K)
Total: $5,000

Taxes:
- Federal on $5,000
- NY SIT on $3,000
- NJ SIT on $2,000
- NY gets credit for NJ tax paid
```

### Scenario 3: High Earner (Medicare 2)
```
Employee YTD: $195,000
Current pay: $10,000
Total: $205,000

Medicare:
- Regular Medicare (1.45%) on first $5,000
- Additional Medicare (0.9%) on last $5,000
```

### Scenario 4: Pre-Tax Deductions
```
Gross: $5,000
401K: $500 (10%)
Health Insurance (S125): $200

Federal Taxable: $4,300
FICA Taxable: $4,800 (401K not exempt from FICA)
State Taxable: $4,300 (except PA: $4,500)
```

---

## Debugging Checklist

### Tax Not Calculating
- [ ] Check STE object pool status
- [ ] Verify location code format
- [ ] Confirm tax ID in applicable tax list
- [ ] Check pay date and work period
- [ ] Verify YTD values

### Wrong Tax Amount
- [ ] Check W4 information
- [ ] Verify YTD wages/taxes
- [ ] Confirm exemption flags
- [ ] Check pre-tax deduction configuration
- [ ] Review state-specific parameters

### Pre-Tax Not Working
- [ ] Verify deduction is pre-tax (flag = 1)
- [ ] Check pay period matches
- [ ] Confirm benefit type mapping
- [ ] Check state exclusions (PA, NJ)
- [ ] Review proration logic

### Multi-State Issues
- [ ] Verify all work locations in tax list
- [ ] Confirm resident location
- [ ] Check reciprocity agreements
- [ ] Review credit calculation logic
- [ ] Verify state wage allocation

---

## SQL Queries

### Get Employee Taxes
```sql
SELECT 
    et.tax_type,
    et.state,
    et.geo_code,
    et.amount,
    et.taxable_amount,
    et.amount_calculated_on
FROM eor_tax et
WHERE et.timecard_header_id = ?
ORDER BY et.tax_type;
```

### Get Tax Log
```sql
SELECT *
FROM symmetry_tax_log
WHERE timecard_header_id = ?
ORDER BY create_datetime DESC;
```

### Get Jurisdiction Data
```sql
SELECT *
FROM jurisdiction_data
WHERE tax_type = ?;
```

---

## API Endpoints

### Canada Tax Calculation
```
POST /steCanada/payCalc
Headers:
  Authorization: {STE_API_KEY}
  Content-Type: application/json
  
Body: PayCalcRequestWrapper
Response: PayCalcResponseDto
```

---

## Configuration Properties

### login.properties
```properties
# Symmetry Tax Engine Endpoint
STE_ENDPOINT_URL=https://api.symmetry.com/api/v1/

# Symmetry API Key
STE_API_KEY=your_api_key_here

# Object Pool Size
STE_POOL_SIZE=10
STE_POOL_MAX_IDLE=5
```

---

## Error Codes

| Code | Description | Resolution |
|------|-------------|------------|
| 1001 | Invalid location code | Check format: XX-XXX-XXXXXXX |
| 1002 | Tax type not found | Add to applicable_tax_types |
| 1003 | Missing W4 information | Update employee W4 |
| 1004 | Invalid pay date | Check date format: yyyy-MM-dd |
| 1005 | STE calculation error | Check STE logs |
| 2001 | Canada jurisdiction missing | Load jurisdiction_data |
| 2002 | Currency exchange rate missing | Update currency_exchange_rate |

---

## Performance Tips

1. **Use Object Pool** - Don't create new STE instances
2. **Batch Processing** - Process multiple employees together
3. **Cache Tax Lists** - Reuse applicable tax lists
4. **Minimize Logging** - Log only when needed
5. **Optimize Queries** - Use indexed fields

---

## Testing Commands

### Run Tax Calculation Test
```sql
-- Test single employee
EXEC sp_calculate_employee_taxes @timecard_header_id = 12345;

-- Test invoice group
EXEC sp_calculate_invoice_group_taxes @invoice_group_id = 67890;
```

### Verify Tax Totals
```sql
SELECT 
    SUM(amount) as total_taxes,
    SUM(CASE WHEN is_employee_tax = 1 THEN amount ELSE 0 END) as employee_taxes,
    SUM(CASE WHEN is_employee_tax = 0 THEN amount ELSE 0 END) as employer_taxes
FROM eor_tax
WHERE timecard_header_id = ?;
```

---

## Contact & Support

**Development Team:** Payroll Engineering  
**Email:** payroll-dev@capspay.com  
**Slack Channel:** #payroll-tax-engine  
**Documentation:** https://wiki.capspay.com/symmetry

---

**Version:** 1.0  
**Last Updated:** April 13, 2026

