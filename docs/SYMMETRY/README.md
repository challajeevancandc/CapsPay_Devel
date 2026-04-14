# Symmetry Tax Calculation - Documentation Index

## Overview
This directory contains comprehensive documentation for the Symmetry Tax Engine integration in the CapsPay system. The Symmetry Tax Engine (STE) is a third-party service that calculates federal, state, and local payroll taxes for US and Canadian employees.

---

## Documentation Files

### 1. **Symmetry_Tax_Calculation_Flow_Documentation.md**
**Main comprehensive documentation**

**Contents:**
- System architecture overview
- Detailed step-by-step calculation flow
- Federal tax processing
- State tax processing
- Local tax processing
- Multi-state tax scenarios
- Pre-tax deduction handling
- Medicare 2 calculation
- FUTA credit reduction
- Canada tax calculation
- Key data structures
- State-specific configurations
- Error handling & logging
- Integration points
- Testing scenarios
- Troubleshooting guide

**Use this for:**
- Understanding the complete system
- Detailed technical implementation
- Troubleshooting tax calculation issues
- New developer onboarding

**Size:** ~27,000 lines of detailed documentation

---

### 2. **Symmetry_Quick_Reference.md**
**Quick lookup guide**

**Contents:**
- Quick start code samples
- Common tax IDs reference
- Pay frequency codes
- Filing status codes
- Location code format
- Key methods summary
- Pre-tax deduction types
- State special rules
- Common calculation scenarios
- Debugging checklist
- SQL queries
- API endpoints
- Configuration properties
- Error codes
- Performance tips

**Use this for:**
- Quick lookups during development
- Common tax ID references
- State-specific rule checks
- Quick debugging
- Code examples

**Size:** ~500 lines, focused reference

---

### 3. **Symmetry_Visual_Flow_Diagrams.md**
**Visual flow diagrams**

**Contents:**
- High-level system flow
- Detailed calculation flow
- Federal tax flow
- State tax flow
- Multi-state tax flow
- Pre-tax deduction flow
- Medicare 2 calculation flow
- FUTA credit reduction flow
- Canada tax flow
- Data flow diagrams

**Use this for:**
- Visual understanding of flows
- Presentations
- Architecture reviews
- Process documentation
- Training materials

**Size:** ~1,500 lines of ASCII diagrams

---

## Quick Navigation

### By Task

| Task | Document | Section |
|------|----------|---------|
| Understand overall system | Flow Documentation | Overview, Architecture |
| Implement new feature | Flow Documentation | Detailed Step-by-Step Flow |
| Debug tax calculation | Quick Reference | Debugging Checklist |
| Understand state rules | Quick Reference | State Special Rules |
| Visual presentation | Visual Diagrams | All sections |
| Federal tax changes | Flow Documentation | Federal Tax Flow |
| Multi-state scenario | Flow Documentation | Multi-State Tax Flow |
| Pre-tax deductions | Flow Documentation | Pre-Tax Deduction Flow |
| Canada taxes | Flow Documentation | Canada Tax Calculation |
| Testing | Flow Documentation | Testing Scenarios |

### By Tax Type

| Tax Type | Document | Section |
|----------|----------|---------|
| FIT (Federal Income) | Flow Documentation | Step 3, Federal Tax Flow |
| FICA (Social Security) | Flow Documentation | Step 3, Federal Tax Flow |
| Medicare | Flow Documentation | Step 3, Federal Tax Flow |
| Medicare 2 (Additional) | Flow Documentation | Step 14, Medicare 2 Flow |
| FUTA (Federal Unemployment) | Flow Documentation | Step 3, Federal Tax Flow |
| FUTA Credit Reduction | Flow Documentation | Step 16, FUTA CR Flow |
| SIT (State Income Tax) | Flow Documentation | Step 6, State Tax Flow |
| SUTA/SUI | Flow Documentation | Step 6, State Tax Flow |
| SDI (State Disability) | Flow Documentation | Step 6, State Tax Flow |
| FLI (Family Leave) | Flow Documentation | Step 6, State Tax Flow |
| Local Taxes | Flow Documentation | Step 7, Local Tax Flow |
| Canada Federal | Flow Documentation | Canada Tax Flow |
| Canada Provincial | Flow Documentation | Canada Tax Flow |

### By State

| State | Document | Section |
|-------|----------|---------|
| California (06) | Quick Reference | State Special Rules |
| Pennsylvania (42) | Quick Reference | State Special Rules |
| New York (36) | Quick Reference | State Special Rules |
| New Jersey (34) | Quick Reference | State Special Rules |
| Ohio (39) | Quick Reference | State Special Rules |
| Oregon (41) | Quick Reference | State Special Rules |
| Washington (53) | Quick Reference | State Special Rules |
| All States | Flow Documentation | State-Specific Configurations |

---

## Code Examples

### Basic Tax Calculation
```java
// See Quick Reference - Quick Start section
STEPayrollCalculator ste = steObjectPool.get();
GtnGrossData gtnData = prepareGrossData(invoiceGroupId);
List<GtnCalculatedTaxData> taxes = symmetryTaxCalculationService.calculateTaxes(ste, gtnData);
```

### Multi-State Employee
```java
// See Flow Documentation - Multi-State Tax Flow
// See Visual Diagrams - Multi-State Tax Flow
```

### Pre-Tax Deductions
```java
// See Flow Documentation - Step 8
// See Visual Diagrams - Pre-Tax Deduction Flow
```

### Canada Taxes
```java
// See Flow Documentation - Canada Tax Calculation
// See Visual Diagrams - Canada Tax Flow
```

---

## Key Concepts

### Tax Codes
- **Federal:** 00-000-0000-{TYPE}-000
- **State:** {STATE}-000-0000-{TYPE}-000
- **Local:** {STATE}-{COUNTY}-{MUNI}-{TYPE}-{SUB}

**Examples:**
- `00-000-0000-FIT-000` - Federal Income Tax
- `06-000-0000-SIT-000` - California State Income Tax
- `36-061-0000-CITY-000` - New York City Tax
- `42-101-1234567-SCHL-000` - PA School District Tax

See: **Quick Reference - Common Tax IDs**

### Location Codes
**Format:** `{StateCode}-{CountyCode}-{MuniCode}`

**Examples:**
- `06-037-0000` - California, Los Angeles County
- `36-061-0000` - New York County (Manhattan)
- `42-101-0000` - Philadelphia County

See: **Quick Reference - Location Code Format**

### Wage Types
- **REGULAR** - Normal hourly/salary wages
- **SUPPLEMENTAL** - Bonuses, commissions
- **SUTA_GROSS_WAGES** - For unemployment calculations
- **FUTA_GROSS_WAGES** - For federal unemployment
- **Custom** - For special exclusions (SDI, FICA exempt, etc.)

See: **Flow Documentation - Step 5**

---

## Common Scenarios

### Scenario 1: Single-State Employee
**Employee:** Lives and works in California  
**Documentation:** Flow Documentation - Testing Scenarios - Test Case 1  
**Visual:** Visual Diagrams - Federal Tax Flow, State Tax Flow

### Scenario 2: Multi-State Employee
**Employee:** Lives in NY, works in NY and NJ  
**Documentation:** Flow Documentation - Multi-State Tax Flow  
**Visual:** Visual Diagrams - Multi-State Tax Flow

### Scenario 3: High Earner (Medicare 2)
**Employee:** Earns over $200K  
**Documentation:** Flow Documentation - Step 14  
**Visual:** Visual Diagrams - Medicare 2 Calculation Flow

### Scenario 4: Pre-Tax Deductions
**Employee:** Has 401K, health insurance  
**Documentation:** Flow Documentation - Step 8  
**Visual:** Visual Diagrams - Pre-Tax Deduction Flow

### Scenario 5: FUTA Credit Reduction
**Employee:** Works in credit reduction state  
**Documentation:** Flow Documentation - Step 16  
**Visual:** Visual Diagrams - FUTA Credit Reduction Flow

### Scenario 6: Canada Employee
**Employee:** Works in Ontario, Canada  
**Documentation:** Flow Documentation - Canada Tax Calculation  
**Visual:** Visual Diagrams - Canada Tax Flow

---

## Troubleshooting

### Tax Not Calculating
1. Check: **Quick Reference - Debugging Checklist - Tax Not Calculating**
2. Review: **Flow Documentation - Common Issues - Issue 1**
3. Verify: System logs, STE object pool status

### Wrong Tax Amount
1. Check: **Quick Reference - Debugging Checklist - Wrong Tax Amount**
2. Review: **Flow Documentation - Common Issues - Issue 2**
3. Verify: W4 information, YTD values, exemptions

### Pre-Tax Deductions Not Working
1. Check: **Quick Reference - Debugging Checklist - Pre-Tax Not Working**
2. Review: **Flow Documentation - Common Issues - Issue 4**
3. Verify: Deduction configuration, state exclusions

### Multi-State Issues
1. Check: **Quick Reference - Debugging Checklist - Multi-State Issues**
2. Review: **Flow Documentation - Common Issues - Issue 3**
3. Verify: Tax list, resident location, reciprocity

---

## Architecture Diagrams

### High-Level Architecture
```
GTN Service → Symmetry Tax Service → STE Engine → Tax Results → EOR_TAX Table
```
**See:** Visual Diagrams - High-Level System Flow

### Detailed Flow
```
12 Steps from initialization to result storage
```
**See:** Visual Diagrams - Detailed Calculation Flow

### Federal Tax Architecture
```
Wages → W4 Parameters → FICA/Medicare/FUTA → Calculation → Results
```
**See:** Visual Diagrams - Federal Tax Flow

### State Tax Architecture
```
State Wages → State W4 → SUTA/SDI/FLI → Calculation → Results
```
**See:** Visual Diagrams - State Tax Flow

---

## Data Structures

### Key Classes
| Class | Purpose | Documentation |
|-------|---------|---------------|
| GtnGrossData | Main input data | Flow Documentation - Key Data Structures |
| GtnCalculatedTaxData | Tax results | Flow Documentation - Key Data Structures |
| GtnGrossDataDetail | Location wages | Flow Documentation - Key Data Structures |
| GtnStateGrossDataDetails | State wages | Flow Documentation - Key Data Structures |

### Database Tables
| Table | Purpose | Query Examples |
|-------|---------|----------------|
| EOR_TAX | Calculated taxes | Quick Reference - SQL Queries |
| SYMMETRY_TAX_LOG | Tax calculation logs | Quick Reference - SQL Queries |
| JURISDICTION_DATA | Canada tax parameters | Quick Reference - SQL Queries |
| APPLICABLE_TAX_TYPES | Valid tax types | Flow Documentation |

---

## API Reference

### Main Service
**Interface:** `SymmetryTaxCalculationService.java`  
**Implementation:** `SymmetryTaxCalculationServiceImpl.java`

**Key Methods:**
```java
List<GtnCalculatedTaxData> calculateTaxes(STEPayrollCalculator ste, GtnGrossData gtnData)
List<GtnCalculatedTaxData> calculateFLITaxes(STEPayrollCalculator ste, GtnGrossData gtnData)
```

**See:** Quick Reference - Key Methods

### Canada Service
**Service:** `PayCalcServiceImpl.java`

**Key Method:**
```java
Boolean calculateCanadaTaxes(Long invoiceGroupId, Integer userId)
```

**API Endpoint:** `/steCanada/payCalc`  
**See:** Quick Reference - API Endpoints

---

## Configuration

### Required Properties
```properties
# Symmetry Tax Engine Endpoint
STE_ENDPOINT_URL=https://api.symmetry.com/api/v1/

# Symmetry API Key
STE_API_KEY=your_api_key_here

# Object Pool Configuration
STE_POOL_SIZE=10
STE_POOL_MAX_IDLE=5
```

**See:** Quick Reference - Configuration Properties

---

## Testing

### Unit Tests
- Location: `src/test/java/com/capspay/service/symmetry/`
- Coverage: Federal, State, Multi-State, Deductions

### Integration Tests
- Full invoice group tax calculation
- Multi-employee scenarios
- Canada tax calculation

### Test Scenarios
**See:** Flow Documentation - Testing Scenarios

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | April 13, 2026 | Initial comprehensive documentation |

---

## Support & Contact

**Development Team:** Payroll Engineering  
**Email:** payroll-dev@capspay.com  
**Slack Channel:** #payroll-tax-engine  
**Wiki:** https://wiki.capspay.com/symmetry

---

## Related Documentation

### Internal Documents
- `OT_Long_Day_Rule_Flow_Documentation.md` - Long day rule calculations
- `GTN_Calculation_Flow.md` - Gross-to-Net calculations
- `Employee_W4_Management.md` - W4 form management

### External Resources
- Symmetry Tax Engine Documentation
- IRS Publication 15 (Circular E)
- State tax department websites

---

## Quick Links

### Most Common Tasks
1. **Calculate taxes for employee:**  
   → Quick Reference - Quick Start

2. **Understand multi-state:**  
   → Visual Diagrams - Multi-State Tax Flow

3. **Add new state:**  
   → Flow Documentation - State-Specific Configurations

4. **Debug tax issue:**  
   → Quick Reference - Debugging Checklist

5. **Implement pre-tax deduction:**  
   → Visual Diagrams - Pre-Tax Deduction Flow

---

## Appendices

### Appendix A: State FIPS Codes
**See:** Quick Reference - Location Code Format

### Appendix B: Tax Rate Tables
**See:** Flow Documentation - Tax Codes & Identifiers

### Appendix C: Benefit Types
**See:** Quick Reference - Pre-Tax Deduction Types

### Appendix D: Error Codes
**See:** Quick Reference - Error Codes

---

## Glossary

| Term | Definition |
|------|------------|
| **STE** | Symmetry Tax Engine - Third-party tax calculation service |
| **GTN** | Gross-to-Net - Process of calculating net pay from gross |
| **EOR** | Employer of Record - CapsPay entity employing workers |
| **PAI** | Production Accountant Invoice - Client-side payroll |
| **SUTA** | State Unemployment Tax Act |
| **FUTA** | Federal Unemployment Tax Act |
| **SDI** | State Disability Insurance |
| **FLI** | Family Leave Insurance |
| **FCR** | FUTA Credit Reduction |
| **BCR** | Benefit Cost Ratio (FUTA) |
| **MCTMT** | Metropolitan Commuter Transportation Mobility Tax (NY) |
| **ECET** | Employer Compensation Expense Tax (NY) |
| **PFML** | Paid Family and Medical Leave |
| **LTI** | Long-Term Care Insurance (WA) |

---

**Last Updated:** April 13, 2026  
**Maintained By:** Payroll Development Team  
**Next Review:** July 2026

