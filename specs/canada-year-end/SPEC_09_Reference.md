← [Back to Master TOC](SPEC_00_MASTER.md)

## 9. Summary: What Goes Where

### 9.1 Income (Taxable Wages) Mapping

| Scenario | T4 Box 14 | T4A Box 048 | RL-1 Box A |
|----------|-----------|-------------|------------|
| Employee in ON | ON taxable wages | N/A | N/A |
| Employee in QC | QC taxable wages | N/A | QC taxable wages |
| Employee in ON+QC | ON taxable wages (T4 #1), QC taxable wages (T4 #2) | N/A | QC taxable wages |
| Corporation in ON | N/A | All taxable wages combined | N/A |
| Corporation in ON+QC | N/A | All taxable wages combined | N/A |

### 9.2 Tax (Income Tax Deducted) Mapping

| Scenario | T4 Box 22 | T4A Box 022 | RL-1 Box E |
|----------|-----------|-------------|------------|
| Employee in ON | Fed tax (prorated) + ON PIT | N/A | N/A |
| Employee in QC | Fed tax (prorated) ONLY | N/A | QC PIT only |
| Employee in ON+QC | T4#1: Fed(prorated)+ON PIT; T4#2: Fed(prorated) only | N/A | QC PIT only |
| Corporation in ON | N/A | Fed tax + ON PIT | N/A |
| Corporation in ON+QC | N/A | Fed tax + all PIT except QC | N/A |

### 9.3 Number of Slips Per Person/Entity

| Type | T4 Slips | T4A Slips | RL-1 Slips |
|------|----------|-----------|------------|
| Individual, 1 province (non-QC) | 1 | 0 | 0 |
| Individual, 1 province (QC) | 1 | 0 | 1 |
| Individual, 3 provinces (incl QC) | 3 | 0 | 1 |
| Individual, 3 provinces (no QC) | 3 | 0 | 0 |
| Corporation, any provinces | 0 | 1 | 0 |

---

## 10. Verification Against Felicia's CRA Confirmation

| Felicia's Statement | CRA Rule | Script Implementation | Status |
|---------------------|----------|----------------------|--------|
| "Report income earned in each province separately (Box 14)" | RC4120: "fill out separate T4 slips for each province" | Groups by Work_State, outputs per province | CONFIRMED |
| "For each province: federal tax + provincial tax, except Quebec (no provincial)" | RC4120: "federal, provincial (except Quebec)" | QC PIT (13330) zeroed for T4; prorated FIT + PIT for others | CONFIRMED |
| "Report federal and provincial tax per POE on T4, aligned to POE (Box 22)" | RC4120: Box 22 per province slip | incomeTax field per province row | CONFIRMED |
| "T4A - 1 form per corporation, combine all provinces" | CRA T4A guide: no multi-province split | **BUG: outputs per-employee per-province** | **ISSUE-1** |
| "RL-1 for Quebec: province taxable wage/taxes" | Revenu Quebec: Box A = taxable wages, Box E = QC tax | QC-only filter, QC PIT included | CONFIRMED |

### Note on T4A Implementation
**BUG CONFIRMED (see ISSUE-1 in Section 13):** The current script generates T4A data grouped by `Eor_Employee_Id` and `State` (province), producing multiple rows per corporation. It should combine all provinces and all employees into a single slip per `Eor_Loan_Out_Corp_Id`. See Section 13, Issue #1 for detailed proposed fix, and Section 7.4 for implementation gap analysis.

---

## 11. Data Flow Summary

```
Source Data:
  Tc_Timecard_Gross (taxable wages by Work_State)
  Tc_Expense (taxable expenses by Work_State)
  Tc_Other_Pay (other taxable pay by Work_State)
  Ps_Eor_Tax (calculated taxes: FIT, PIT per province)
       |
       v
  Currency Conversion (USD * Exchange_Rate = CAD)
       |
       v
  Proration (FIT distributed across provinces by wage proportion)
       |
       v
  Quebec PIT Handling:
    - T4/T4A: QC PIT zeroed to 0
    - RL-1: QC PIT preserved
       |
       v
  Aggregation:
    - T4: Per employee, per province
    - T4A: Per corporation (all provinces combined)
    - RL-1: Per employee, QC only
       |
       v
  Output: Fixed-width .dat file for CRA/Revenu Quebec submission
```

---

## 12. Key Tax Type IDs in System

| Tax_Type_Id | Code | Description | Province |
|-------------|------|-------------|----------|
| 13319 | 80-000-0000-FIT-000 | Canada Federal Income Tax | Federal |
| 13320 | 81-000-0000-PIT-000 | Alberta PIT | AB |
| 13321 | 82-000-0000-PIT-000 | British Columbia PIT | BC |
| 13322 | 83-000-0000-PIT-000 | Manitoba PIT | MB |
| 13323 | 84-000-0000-PIT-000 | New Brunswick PIT | NB |
| 13324 | 85-000-0000-PIT-000 | Newfoundland PIT | NL |
| 13325 | 86-000-0000-PIT-000 | Northwest Territories PIT | NT |
| 13326 | 87-000-0000-PIT-000 | Nova Scotia PIT | NS |
| 13327 | 88-000-0000-PIT-000 | Nunavut PIT | NU |
| 13328 | 89-000-0000-PIT-000 | Ontario PIT | ON |
| 13329 | 90-000-0000-PIT-000 | Prince Edward Island PIT | PE |
| 13330 | 91-000-0000-PIT-000 | Quebec PIT | QC |
| 13331 | 92-000-0000-PIT-000 | Saskatchewan PIT | SK |
| 13332 | 93-000-0000-PIT-000 | Yukon PIT | YT |
| 9074 | (Legacy non-Symmetry) | Canadian FWT (inactive since 2015) | See Issue #2 |

---


## 17. Filing Deadlines

| Form | Filed With | Deadline |
|------|-----------|----------|
| T4 | CRA | Last day of February following the tax year |
| T4A | CRA | Last day of February following the tax year |
| RL-1 | Revenu Quebec | Last day of February following the tax year |

For tax year 2025: February 28, 2026 (since it falls on Saturday, accepted by March 2, 2026).

---

## Sources

### CRA Guides & Specifications
- [CRA RC4120 - Employers' Guide Filing the T4 Slip and Summary](https://www.canada.ca/en/revenue-agency/services/forms-publications/publications/rc4120/employers-guide-filing-t4-slip-summary.html)
- [CRA T4 Slip - Information for Employers](https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/payroll/completing-filing-information-returns/t4-information-employers/t4-slip.html)
- [CRA T4 XML Record Layout (2025 Filing Year)](https://www.canada.ca/en/revenue-agency/services/e-services/filing-information-returns-electronically-t4-t5-other-types-returns-overview/t619-next-year/t4-2025.html)
- [CRA T4A Slip - Information for Payers](https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/payroll/completing-filing-information-returns/t4a-information-payers/t4a-slip.html)
- [CRA T4A XML Record Layout (2026 Filing Year)](https://www.canada.ca/en/revenue-agency/services/e-services/filing-information-returns-electronically-t4-t5-other-types-returns-overview/t619-2026/t4a-2026.html)
- [CRA RC4157 - Deducting Income Tax on Pension and Other Income, and Filing the T4A Slip](https://www.cchwebsites.com/content/pdf/tax_forms/ca/en/rc4157_en.pdf)

### Revenu Quebec
- [Revenu Quebec RL-1 Filing Guide](https://www.revenuquebec.ca/en/online-services/forms-and-publications/rl-1-g-v/guide-to-filing-the-rl-1-slip-employment-and-other-income/)
- [Revenu Quebec RL-1 Box A](https://www.revenuquebec.ca/en/businesses/source-deductions-and-employer-contributions/filing-rl-slips-and-the-rl-1-summary-general-rules/rl-1-slip-employment-and-other-income/how-to-complete-the-rl-1-slip-box-by-box-instructions/box-a/)
- [Understanding your 2025 RL-1 tax slip (Avanti)](https://www.avanti.ca/resources/rl1-tax-slip-guide)

### Equifax
- Equifax Canadian FMO23 Record Format Specification: `specs/FMO23_Dec2023v2 1.xlsx` (December 2023, version 2.1)
- [Equifax T4 eXpress - Tax Slip Management](https://www.t4express.com/products-and-services)

### Additional References
- [T4A Box-by-Box Guide (Numeracy Accounting)](https://numeracyaccounting.com/blog/understanding-the-t4a-slip-box-by-box-breakdown-for-2025-tax-filing/)
- [CRA T4A Reporting Requirements - Trucking Industry (MNP)](https://www.mnp.ca/en/insights/directory/understanding-cra-t4a-requirements-trucking-industry)
