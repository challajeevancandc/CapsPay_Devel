← [Back to Master TOC](SPEC_00_MASTER.md)

## 1. Calculation Logic Overview (Plain Language)

This section describes the calculation logic for all three forms in plain language. The key concept that drives the entire logic is: **Quebec administers its own provincial income tax separately from the CRA.** This creates a split where Quebec provincial tax never appears on T4 or T4A (filed with CRA) and instead appears on RL-1 (filed with Revenu Quebec).

### 1.1 T4 — How It Works

**Who gets a T4:** Every individual employee (not a corporation) who earned income in Canada during the tax year.

**How many slips:** One T4 slip per province the employee worked in. If an employee worked in Ontario and British Columbia, they get two T4s — one for Ontario, one for British Columbia. If they also worked in Quebec, they get a third T4 for Quebec (plus an RL-1, described below).

**What goes on each T4 slip:**

- **Box 14 (Employment Income):** The total gross taxable wages the employee earned in that specific province. This includes regular taxable wages, taxable expenses, and other taxable pay. All amounts are converted from USD to CAD using the annual exchange rate.

- **Box 22 (Income Tax Deducted):** The income tax withheld that relates to that province. The content of this box depends on the province:
  - **For any province EXCEPT Quebec:** Box 22 = the employee's share of federal income tax for that province + the provincial income tax for that province. In other words, federal and provincial taxes are combined into one number.
  - **For Quebec:** Box 22 = only the employee's share of federal income tax for Quebec. Quebec provincial tax is NOT included here — it goes on the RL-1 instead.

- **Box 10 (Province of Employment):** The two-letter province code where the work was performed (e.g., ON, BC, QC). This is determined by the project location, not by where the employee lives or where the employer is based.

**How federal tax is split across provinces (proration):**

The tax engine calculates one lump federal income tax per paycheck — it does not break it out by province. When an employee worked in multiple provinces on the same paycheck, the federal tax must be divided among those provinces. The split is proportional to taxable wages:

> If an employee earned $6,000 in Ontario and $4,000 in British Columbia on the same paycheck (total $10,000), and the federal tax was $2,000, then:
> - Ontario gets 60% of the federal tax = $1,200
> - British Columbia gets 40% of the federal tax = $800

Any rounding difference (e.g., the split amounts don't add up to the exact original) is applied to the first province alphabetically.

Provincial taxes do not need proration — each province's tax is calculated separately by the tax engine and is already province-specific.

---

### 1.2 T4A — How It Works

**Who gets a T4A:** Corporations and loan-out companies (not individual employees) that received fees for services in Canada during the tax year.

**How many slips:** One single T4A slip per corporation, regardless of how many provinces the corporation's employees worked in. All provinces are combined into one form.

**What goes on the T4A slip:**

- **Box 048 (Fees for Services):** The total gross taxable income paid to the corporation across ALL provinces, combined into one number. There is no province-by-province breakdown.

- **Box 022 (Income Tax Deducted):** The total income tax withheld from payments to the corporation. This includes the total federal income tax plus all provincial income taxes, EXCEPT Quebec provincial tax. Same Quebec exclusion rule as T4 — Quebec provincial tax is never reported on CRA forms.

- **No Province of Employment box.** Unlike T4, the T4A does not break out data by province.

**Identification:** The T4A uses the corporation's Business Number (BN) and corporate name/address, not the individual employee's SIN.

---

### 1.3 RL-1 — How It Works

**Who gets an RL-1:** Every individual employee (not a corporation) who had Quebec as a province of employment during the tax year. This is the companion form to the T4 for Quebec work.

**How many slips:** One RL-1 slip per employee, covering only their Quebec employment.

**What goes on the RL-1 slip:**

- **Box A (Employment Income):** The total gross taxable wages earned in Quebec. This is the same amount as Box 14 on the Quebec T4 — both report Quebec taxable wages.

- **Box E (Quebec Income Tax Deducted):** The Quebec provincial income tax withheld. This is the amount that was deliberately excluded from T4 Box 22. It covers only Quebec provincial tax — no federal tax.

**How T4 and RL-1 relate for a Quebec employee:**

An employee who worked in Quebec receives BOTH a T4 and an RL-1:

> - The T4 (sent to CRA) reports: Quebec taxable wages in Box 14, and federal tax only in Box 22
> - The RL-1 (sent to Revenu Quebec) reports: Quebec taxable wages in Box A, and Quebec provincial tax in Box E
> - Together: Total tax withheld = T4 Box 22 (federal portion) + RL-1 Box E (Quebec provincial portion)

These two forms together capture the complete picture. Neither form alone shows the full tax amount for a Quebec employee.

---

### 1.4 Quick Reference: What Goes Where

| Question | T4 | T4A | RL-1 |
|----------|-----|------|------|
| Who is the recipient? | Individual employee | Corporation / loan-out | Individual employee (Quebec only) |
| How many slips? | One per province worked | One per corporation total | One per employee (QC only) |
| What income is reported? | Taxable wages earned in that province | Total fees across all provinces | Taxable wages earned in Quebec |
| What tax is reported? | Federal (prorated) + provincial tax for that province, except Quebec where federal only | Federal + all provincial except Quebec | Quebec provincial tax only |
| Filed with? | CRA | CRA | Revenu Quebec |
| Quebec provincial tax included? | NO | NO | YES (this is the only place it appears) |

---

## 2. Regulatory Authority & Sources

| Form | Authority | Guide |
|------|-----------|-------|
| T4 | CRA (Canada Revenue Agency) | RC4120 - Employers' Guide Filing the T4 Slip and Summary |
| T4A | CRA | RC4157 - Deducting Income Tax on Pension and Other Income |
| RL-1 | Revenu Quebec | RL-1.G-V - Guide to Filing the RL-1 Slip |

---

## 3. Form Definitions (Technical)

### 3.1 T4 - Statement of Remuneration Paid
- Filed with **CRA** for all **individual employees** (non-corporation, `Eo_Eor_Employee.Employee_Type_Id != 2`)
- Reports employment income, federal + provincial income tax deducted, CPP/QPP, EI/QPIP
- **Separate T4 slip required for EACH province of employment** (`Cl_Project_Location.State` where `Cl_Project_Location.Country = 'CA'`) (CRA RC4120)

### 3.2 T4A - Statement of Pension, Retirement, Annuity, and Other Income
- Filed with **CRA** for **corporations / loan-out companies** (`Eo_Eor_Employee.Employee_Type_Id = 2`)
- Reports fees for services paid to a corporation (identified by `Eo_Eor_Employee.Eor_Loan_Out_Corp_Id` → `Eo_Eor_Loan_Out_Corp`)
- **One single slip per corporation** (`Eo_Eor_Loan_Out_Corp.Eor_Loan_Out_Corp_Id`) - all provinces combined into one form

### 3.3 RL-1 - Employment and Other Income (Releve 1)
- Filed with **Revenu Quebec** for employees whose **province of employment is Quebec** (`Cl_Project_Location.State = 'QC'`)
- Reports Quebec provincial taxable wages and Quebec provincial income tax (`Pr_Tax_Type.Tax_Type_Id = 13330`)
- **Only for Quebec POE** - no RL-1 for other provinces
- Applies to individual employees only (`Eo_Eor_Employee.Employee_Type_Id != 2`)

### 3.4 Query Convention: Soft-Delete Filter
- All tables in CAPSPay use soft deletion (`Is_Deleted` column)
- **Every query must include `Is_Deleted = 0`** on every joined table that has this column
- This ensures soft-deleted records (employees, timecards, tax records, addresses, etc.) are excluded from all form data

### 3.5 Query Convention: Exclude Test Employees
- Test employees exist in the system with `Eo_Eor_Employee_Master.Last_Name = 'Test'` (case may vary)
- **Every query that produces form data must exclude test employees** using a case-insensitive filter: `UPPER(empm.Last_Name) != 'TEST'`
- The filter should be applied at the earliest point where `Eo_Eor_Employee_Master` is joined (Phase 2 — `#tax_timecards`)
- **Note:** This filter is NOT in the current code — it must be added as part of the fix

### 3.6 Query Convention: Exclude Prior-Year Adjustments

When a check is voided and reissued across year boundaries (e.g., original in 2024, reissue processed in 2025), the replacement invoice group and its timecards appear in the 2025 data. These **must be excluded** from 2025 year-end forms because the income belongs to the original (prior) year.

**How prior-year reissues work in CAPSPay:**

1. **Void/Reissue initiated:** SP `usp_reissue_check_prior_year_timecards` creates new timecards with:
   - `Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id` → points to the original timecard
   - `Tc_Timecard_Header_Adjustment.Is_Check_Reissue = 1`
   - `Tc_Timecard_Header_Adjustment.Adjustment_Type = 'REISSUE_CHECK_PRIOR'`
2. **Invoice group backdated:** Java (`PreInvoiceAuditServiceImpl`) sets `Pr_Invoice_Group.Pay_Date` to Dec 31 of the original year (e.g., `2024-12-31`)
3. **Purpose-built flags on `Pr_Invoice_Group`:**
   - `Is_Prior_Year_W2` (BIT, default 0) — set to 1 for prior-year W2 reissues
   - `Is_Adjusted_Pre_Close_W2` (BIT, default 0) — set to 1 for pre-close adjustments
   - `Is_Check_Reissue` (BIT, default 0) — set to 1 for any check reissue

**Current script approach (lines 64-74, 114-124):**
The script uses a `NOT EXISTS` subquery on `Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id` to exclude timecards whose original was from a prior year. It does NOT use `Pr_Invoice_Group.Is_Prior_Year_W2` or `Is_Adjusted_Pre_Close_W2`.

**Gap:** The `Is_Prior_Year_W2` flag is a more direct and reliable indicator than tracing the timecard adjustment chain. See ISSUE-8 in Section 15 for details.

### 3.7 Spec Convention: "Current SQL" = De-Facto Current Code
- **"Current SQL" sections must always reflect exactly what the code is today** — never what it should be
- Only "Corrected" / "Fix" / "Proposed" sections show the desired state
- If a convention (e.g., `Is_Deleted = 0`, test employee exclusion) is missing from the current code, that is documented as a gap — the "Current SQL" is NOT modified to include it

---
