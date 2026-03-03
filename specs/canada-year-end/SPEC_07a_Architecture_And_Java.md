← [Back to Master TOC](SPEC_00_MASTER.md)

## 7. Detailed Implementation — Current vs. Expected

This section maps the calculation logic to actual code: file paths, line numbers, table/column names, stored procedures, Java classes, and entity mappings. It describes how the system **currently works** and flags where it **diverges from expected behavior**.

### 7.1 System Architecture Overview

There are two distinct systems involved:

**(A) Real-Time Tax Calculation (Java/Spring/Symmetry)** — Runs during invoice processing. Calculates Canada federal and provincial taxes via the Symmetry Tax Engine (STE) PayCalc API and persists results to `Ps_Eor_Tax`. This is the **upstream** system that produces the tax data consumed by the year-end extract.

**(B) Year-End Data Extract (SQL Script)** — Runs at year-end to read the persisted tax data from `Ps_Eor_Tax` and generate fixed-width `.dat` files for CRA (T4, T4A) and Revenu Quebec (RL-1) submission.

```
Invoice Processing (Java)                    Year-End Filing (SQL)
┌──────────────────────────┐                ┌──────────────────────────┐
│ PreInvoiceAuditService   │                │ CPY-2685_Canada_Data_    │
│   ↓                      │                │ Extracts.sql             │
│ PayCalcServiceImpl       │                │   ↓                      │
│   .calculateCanadaTaxes()│                │ Reads Ps_Eor_Tax         │
│   ↓                      │                │   ↓                      │
│ STE PayCalc API call     │   persists     │ Prorates FIT by province │
│   ↓                      │ ──────────►    │   ↓                      │
│ processPayCalcResponse() │  Ps_Eor_Tax    │ Zeros QC PIT for T4/T4A  │
│   ↓                      │                │   ↓                      │
│ Ps_Eor_Tax (INSERT)      │                │ Generates .dat files     │
│   ↓                      │                │   (T4 / T4A / RL-1)     │
│ reduceUSTaxBasedOnCanada │                └──────────────────────────┘
└──────────────────────────┘
```

---

### 7.2 Real-Time Tax Calculation Pipeline (Java)

#### 7.2.1 Entry Point

**Caller:** `PreInvoiceAuditServiceImpl` invokes `PayCalcService.calculateCanadaTaxes(invGrpId, userId)` during invoice processing.

**Service Interface:**
- **File:** `CapsPay/src/main/java/com/capspay/service/symmetry/PayCalcService.java`
- **Methods:**
  - `Boolean calculateCanadaTaxes(Long invGrpId, Integer userId)` — Main orchestrator
  - `String generatePayCalc(PayCalcRequestWrapper, Integer, Long)` — Sends request to STE API
  - `Boolean processPayCalcResponse(PayCalcResponseDto, List<PayCalcGrossWagesDTO>, Integer, BigDecimal, Long)` — Persists response
  - `void reduceUSTaxBasedOnCanada(Long invGrpId, Integer userId)` — Applies foreign tax credit

#### 7.2.2 calculateCanadaTaxes() — Step by Step

**File:** `CapsPay/src/main/java/com/capspay/service/symmetry/impl/PayCalcServiceImpl.java`
**Lines:** 79-350

| Step | Line(s) | Action | Details |
|------|---------|--------|---------|
| 1 | 85 | Get gross taxable wages | `payCalcDAO.getCanadaTaxableGrossList(invGrpId)` → calls SP `usp_get_canada_tax_wages` |
| 2 | 102 | Get exchange rate | `payCalcDAO.getCurrencyExchangeRate("USD", "CAD")` → queries `Currency_Exchange_Rates` |
| 3 | 93 | Get federal jurisdiction | `taxIdListDAO.getJurisdictionData(GtnConstants.CANADA_FEDERAL_TAX_ID)` → queries `Canada_Jurisdiction_Data` |
| 4 | 106-311 | Build PayCalc request | For each gross row: creates `PayCalcRequestDto.PayCalc` per employee with federal + provincial wage entries and jurisdiction params |
| 5 | 184,198,273-280 | USD→CAD conversion | `grossRow.getGrossWages().multiply(exchangeRate)` — taxable wages sent to STE in CAD |
| 6 | 316 | Call STE API | `payCalcService.generatePayCalc(wrapper, userId, invGrpId)` → POST to `STE_ENDPOINT_URL/payCalc` |
| 7 | 324 | Process response | `payCalcService.processPayCalcResponse(responseDto, grossList, userId, exchangeRate, invGrpId)` |

**Note on multi-province employees (lines 261-311):** When the same `employeeId` appears in consecutive gross rows (different provinces), the code appends taxable wages and jurisdiction params to the existing `PayCalc` object rather than creating a new one. The federal wage entry (`wages[0]`) accumulates totals across all provinces.

#### 7.2.3 processPayCalcResponse() — Persisting to Ps_Eor_Tax

**File:** `PayCalcServiceImpl.java`, lines 396-474

| Step | Line(s) | Action | Details |
|------|---------|--------|---------|
| 1 | 406 | Get federal Tax_Type_Id | `payCalcDAO.getFedaralTaxTypeId()` → returns `13319` for `80-000-0000-FIT-000` |
| 2 | 413-451 | For each employee + tax calculation | Creates `EorTax` entity and saves |
| 3 | 422 | Amount back to USD | `taxCalculation.getTaxAmount().divide(exchangeRate)` — STE returns CAD, stored as USD |
| 4 | 430-440 | Federal vs Provincial | If `locationCode == CANADA_FEDERAL_LOC_CODE`: Tax_Type = FIT, State = "". Else: Tax_Type = provincial, State = province code |
| 5 | 450 | Persist | `gtnCalculationDao.saveOrUpdateEorTaxes(eorTax)` → INSERT into `Ps_Eor_Tax` |

**Key insight:** Taxes are stored in USD in `Ps_Eor_Tax` (converted back from CAD). The year-end script then re-converts to CAD using the annual exchange rate parameter.

#### 7.2.4 reduceUSTaxBasedOnCanada() — Foreign Tax Credit

**File:** `PayCalcServiceImpl.java`, line 484-494 → calls SP
**SP:** `CapsPay.usp_gtn_reduce_us_taxes_based_on_canada_taxes`
**SP File:** `CapsPayDB/Stored Procedures/CapsPay.usp_gtn_reduce_us_taxes_based_on_canada_taxes.sql`

| Step | SP Lines | Action |
|------|----------|--------|
| 1 | 13-33 | Validate CA taxes exist for invoice group |
| 2 | 130-143 | Reduce US FIT: `US_FIT = IIF(US_FIT > CA_FIT, US_FIT - CA_FIT, 0)` |
| 3 | 145-150 | Sum Canada PIT: `SUM(Amount) WHERE Country='CA' AND Tax_Type LIKE '%-PIT-%'` |
| 4 | 190-204 | Case 1 (single US SIT): `US_SIT = IIF(US_SIT - CA_PIT < 0, 0, US_SIT - CA_PIT)` |
| 5 | 205-242 | Case 2 (multiple US SITs): Iterates through SITs, reducing each by remaining CA_PIT |

**Matching logic:**
- US FIT (`00-000-0000-FIT-000`) reduced by CA FIT (`80-000-0000-FIT-000`)
- US SIT (`%-SIT-%`) reduced by total CA PIT (`%-PIT-%` where Country='CA')
- Excludes negative adjustments (`Is_Negative_Adjustment = 1`)

#### 7.2.5 Stored Procedures Called from Java

**MyBatis Map:** `payCalcSqlMap.xml` at `CapsPay/src/main/resources/mybatis/payCalcSqlMap.xml`

| MyBatis ID | SP / Query | Purpose | Returns |
|------------|-----------|---------|---------|
| `getCanadaTaxableGrossList` | `CapsPay.usp_get_canada_tax_wages` | Current-period Canada taxable wages | `List<PayCalcGrossWagesDTO>` |
| `getCanadaMonthlyGrossList` | `CapsPay.usp_get_canada_tax_wages_month_list` | MTD taxable wages | `List<PayCalcGrossWagesDTO>` |
| `getCanadaQuarterlyGrossList` | `CapsPay.usp_get_canada_tax_wages_quarter_list` | QTD taxable wages | `List<PayCalcGrossWagesDTO>` |
| `getCanadaYearlyGrossList` | `CapsPay.usp_get_canada_tax_wages_ytd_list` | YTD taxable wages | `List<PayCalcGrossWagesDTO>` |
| `getCurrencyExchangeRate` | Direct SQL on `Currency_Exchange_Rates` | USD→CAD rate | `CurrencyExchangeRateDTO` |
| `getFedaralTaxTypeId` | Direct SQL on `Pr_Tax_Type` | Tax_Type_Id for FIT | `Integer` (13319) |
| `reduceUSTaxBasedOnCanada` | `CapsPay.usp_gtn_reduce_us_taxes_based_on_canada_taxes` | US tax reduction | UPDATE |

**SP `usp_get_canada_tax_wages`** (File: `CapsPayDB/Stored Procedures/CapsPay.usp_get_canada_tax_wages.sql`):
- Three INSERT blocks collecting from: `Tc_Timecard_Gross` (lines 43-103), `Tc_Expense` (lines 105-166), `Tc_Other_Pay` (lines 168-229)
- Joins to `Canada_Tax_Item` for location codes and `Pr_Tax_Type` for tax type matching
- Filters: `Country='CA'`, `Is_Taxable=1`, `Is_Cfwt_Exempt=0`, `Employee_Type_Id != 2`
- Final SELECT aggregates by employee, location, wage type, tax type (lines 231-257)

---

