← [Back to Master TOC](SPEC_00_MASTER.md)

## 8. Equifax FMO23 File Format Specification

The year-end data extract generates fixed-width `.dat` files conforming to the **Equifax Canadian FMO23 Record** format. These files are sent to Equifax for printing and distribution of T4, T4A, and RL-1 tax slips.

**Source document:** `specs/FMO23_Dec2023v2 1.xlsx` (December 2023, version 2.1)

### 8.1 General Rules

1. **Separate files per form type** — Each form (T4, T4A, RL-1) must be delivered in a separate `.dat` file
2. **Dollar values** — All amounts assume 2 implied decimal places (e.g., `0000012345` = $123.45)
3. **Balancing records required** — Each file must contain a balancing record (Record Type 3) per Business Number (PAN)
4. **Balancing record placement** — May follow each set of Business Number records or be at the end of the file
5. **Reload key** — Data reload is based on `Employer Code / Form Type / SIN`
6. **Separate Employer Codes** — US (W-2) and Canadian tax slips cannot share an Equifax Employer Code
7. **Record Type 1** = data record; **Record Type 3** = balancing record

### 8.2 Common Fields (Positions 1–800) — All Form Types

All data records (T4, T4A, RL-1) share the same 800-byte header:

| Field # | Pos | Len | Fmt | Description | Default | CAPSPay Source (DB Table.Column) |
|---------|-----|-----|-----|-------------|---------|----------------------------------|
| 1 | 1 | 1 | A/N | Record Type | "1" | Hardcoded `'1'` |
| 2 | 2–8 | 7 | A/N | Filler | blanks | `SPACE(7)` |
| 3 | 9–11 | 3 | A/N | File ID | blanks | `SPACE(3)` |
| 4 | 12 | 1 | A/N | Destination Code | blanks | `SPACE(1)` |
| 5 | 13–17 | 5 | N | Audit Code | zeroes | `REPLICATE(0,5)` |
| 6 | 18–21 | 4 | A/N | Print Vendor Customer Number | blanks | `SPACE(4)` |
| 7 | 22–30 | 9 | A/N | Consecutive Numbering | blanks | `SPACE(9)` |
| 8 | 31–37 | 7 | N | Print Vendor Filler | blanks | `SPACE(7)` |
| 9 | 38–47 | 10 | N | Equifax Employer Code | blanks | `SPACE(10)` |
| 10 | 48–55 | 8 | N | Equifax Employee PIN | blanks | `SPACE(8)` |
| 11 | 56–95 | 40 | A/N | **Recipient Last Name** | | T4/RL-1: `Eo_Eor_Employee_Master.Last_Name`; T4A: `Eo_Eor_Loan_Out_Corp.Corp_Name` |
| 12 | 96–135 | 40 | A/N | **Recipient First Name** | | T4/RL-1: `Eo_Eor_Employee_Master.First_Name`; T4A: blank |
| 13 | 136 | 1 | A/N | Recipient Initial | | T4/RL-1: `Eo_Eor_Employee_Master.Middle_Initial`; T4A: blank |
| 14 | 137–175 | 39 | | Filler | blanks | `SPACE(39)` |
| 15 | 176–215 | 40 | A/N | **Recipient Delivery Address** | | `Eo_Eor_Loan_Out_Corp.Addr_Line_1` → `Eo_Eor_Employee_Address.Addr_Line_1` (COALESCE) |
| 16 | 216–255 | 40 | A/N | Recipient Location Address | | `Eo_Eor_Loan_Out_Corp.Addr_Line_2` → `Eo_Eor_Employee_Address.Addr_Line_2` (COALESCE) |
| 17 | 256–295 | 40 | A/N | **Recipient City** | | `Eo_Eor_Loan_Out_Corp.City` → `Eo_Eor_Employee_Address.City` (COALESCE) |
| 18 | 296 | 1 | N | **Recipient Country Indicator** | | Derived: `Eo_Eor_Loan_Out_Corp.Country` → `Eo_Eor_Employee_Address.Country` (1=US, 2=CA, 3=Foreign) |
| 19 | 297–298 | 2 | A/N | **Recipient State/Province** | | `Eo_Eor_Loan_Out_Corp.State` → `Eo_Eor_Employee_Address.State` (if Country ≠ 3) |
| 20 | 299–308 | 10 | A/N | **Recipient ZIP/Postal Code** | | `Eo_Eor_Loan_Out_Corp.Zip` → `Eo_Eor_Employee_Address.Zip` (if Country ≠ 3) |
| 21 | 309–331 | 23 | A/N | Recipient Foreign Province | | Same State sources (if Country = 3) |
| 22 | 332–346 | 15 | A/N | Recipient Foreign Postal Code | | Same Zip sources (if Country = 3) |
| 23 | 347–386 | 40 | A/N | Recipient Foreign Country Name | | Same Country sources (if Country = 1 or 3) |
| 24 | 387–426 | 40 | A/N | **Payer Name** | | `Aa_Eor.Corp_Name` |
| 25 | 427–466 | 40 | A/N | **Payer Delivery Address** | | `Aa_Eor.Addr_Line_1` |
| 26 | 467–506 | 40 | A/N | Payer Location Address | | `Aa_Eor.Addr_Line_2` |
| 27 | 507–546 | 40 | A/N | **Payer City** | | `Aa_Eor.City` |
| 28 | 547 | 1 | N | **Payer Country Indicator** | | Hardcoded `1` (US) — `Aa_Eor` is US-based |
| 29 | 548–549 | 2 | A/N | **Payer State/Province** | | `Aa_Eor.State` |
| 30 | 550–559 | 10 | A/N | **Payer ZIP/Postal Code** | | `Aa_Eor.Zip` |
| 31 | 560–582 | 23 | A/N | Payer Foreign Province | | `SPACE(23)` |
| 32 | 583–597 | 15 | A/N | Payer Foreign Postal Code | | `SPACE(15)` |
| 33 | 598–637 | 40 | A/N | Payer Foreign Country Name | | `SPACE(40)` ⚠️ ISSUE-E: should be populated for US |
| 34 | 638 | 1 | A/N | **Employee Status Code** | blanks | Hardcoded `SPACE(1)` |
| 35 | 639–660 | 22 | A/N | **Employer Contact Name** | | Hardcoded `'Bethany Suarez'` |
| 36 | 661–663 | 3 | N | Contact Area Code | zeroes | Hardcoded `'818'` |
| 37 | 664–671 | 8 | A/N | **Contact Telephone Number** | | Hardcoded `'8486022'` |
| 38 | 672–675 | 4 | N | Contact Extension | zeroes | `REPLICATE(0,4)` |
| 39 | 676 | 1 | A/N | Mail Flag | blanks | `SPACE(1)` |
| 40 | 677 | 1 | A/N | Filler | blanks | `SPACE(1)` |
| 41 | 678–687 | 10 | A/N | Sort Key | blanks | `SPACE(10)` |
| 42 | 688 | 1 | A/N | Filler | blanks | `SPACE(1)` |
| 43 | 689 | 1 | A/N | **Business Indicator** | blanks | T4A: hardcoded `'B'`; T4/RL-1: `SPACE(1)` |
| 44 | 690 | 1 | A/N | Filler | blanks | `SPACE(1)` |
| 45 | 691 | 1 | A/N | Filler | blanks | `SPACE(1)` |
| 46 | 692–800 | 109 | A/N | Filler | blanks | `SPACE(109)` |

### 8.3 T4 Form-Specific Fields (Positions 801–1553)

| Field # | Pos | Len | Fmt | CRA Box | Description | Default | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-----|---------|-------------|---------|----------------------------------|----------|
| 45 | 801–805 | 5 | A/N | — | Form Type = "T4" | "T4" | Hardcoded: `@P_format` | 822 |
| 46 | 806–826 | 21 | A/N | 54 | **Payroll Account Number (PAN)** | | `#taxes.pan` ← hardcoded per EOR+format in Phase 6 | 823 |
| 47 | 827–829 | 3 | A/N | 10 | **Province of Employment** | | `#taxes.State` ← `Pr_Tax_Type.State` | 824 |
| 48 | 830–838 | 9 | N | 12 | **Social Insurance Number** | | Hardcoded: `REPLICATE(0,9)` **[ISSUE-F]** Should be: `Eo_Eor_Employee_Master.SSN` | 825 |
| 49 | 839 | 1 | A/N | 28(A) | Exempt CPP/QPP | blank or "X" | Hardcoded: `'X'` **[ISSUE-G]** | 826 |
| 50 | 840 | 1 | A/N | 28(B) | Exempt EI | blank or "X" | Hardcoded: `'X'` **[ISSUE-G]** | 827 |
| 51 | 841–842 | 2 | A/N | 29 | Employment Code | blanks | Hardcoded: `SPACE(2)` | 828 |
| 52 | 843–852 | 10 | N | **14** | **Employment Income** | zeroes | `#taxes.grossTaxableForCAFIT` ← `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 829 |
| 53 | 853–862 | 10 | N | **22** | **Income Tax Deducted** | zeroes | `#taxes.incomeTax` ← `Ps_Eor_Tax.Tax_Amount` × `@Us_To_CA_exchange_rate` | 830 |
| 54 | 863–872 | 10 | N | 16 | Employee's CPP Contribution | zeroes | Hardcoded: `REPLICATE(0,10)` | 831 |
| 55 | 873–882 | 10 | N | 24 | EI Insurable Earnings | zeroes | Hardcoded: `REPLICATE(0,10)` | 832 |
| 56 | 883–892 | 10 | N | 17 | Employee's QPP Contribution | zeroes | Hardcoded: `REPLICATE(0,10)` | 833 |
| 57 | 893–902 | 10 | N | 26 | CPP/QPP Pensionable Earnings | zeroes | Hardcoded: `REPLICATE(0,10)` | 834 |
| 58 | 903–912 | 10 | N | 18 | Employee's EI Premiums | zeroes | Hardcoded: `REPLICATE(0,10)` | 835 |
| 59 | 913–922 | 10 | N | 44 | Union Dues | zeroes | Hardcoded: `REPLICATE(0,10)` | 836 |
| 60 | 923–932 | 10 | N | 20 | RPP Contributions | zeroes | Hardcoded: `REPLICATE(0,10)` | 837 |
| 61 | 933–942 | 10 | N | 46 | Charitable Donations | zeroes | Hardcoded: `REPLICATE(0,10)` | 838 |
| 62 | 943–952 | 10 | N | 52 | Pension Adjustment | zeroes | Hardcoded: `REPLICATE(0,10)` | 839 |
| 63 | 953–973 | 21 | A/N | 50 | RPP/DPSP Registration # | | Hardcoded: `SPACE(21)` | 840 |
| 64–87 | 974–1117 | varies | N | Other Info 1–12 | 12× (2-digit box# + 10-digit amount) | zeroes | Hardcoded: 12× `REPLICATE(0,2)` + `REPLICATE(0,10)` | 841–864 |
| 88 | 1118–1197 | 80 | A/N | — | Print Vendor Filler | blanks | Hardcoded: `SPACE(80)` | 865 |
| 89–90 | 1198–1210 | 13 | A/N | — | Print Vendor Filler | blanks | Hardcoded: `SPACE(5)` + `SPACE(8)` | 866–867 |
| 91–94 | 1211–1326 | 116 | A/N | — | Equifax Reserved Fields 1–4 | blanks | Hardcoded: `SPACE(29)` × 4 | 868–871 |
| 95 | 1327–1446 | 120 | A/N | — | Source File Name | blanks | Hardcoded: `SPACE(120)` | 872 |
| 96 | 1447–1454 | 8 | N | — | Source File Line Number | blanks | Hardcoded: `SPACE(8)` | 873 |
| 97 | 1455–1518 | 64 | A/N | — | Employee ID | blanks | Hardcoded: `SPACE(64)` | 874 |
| 98 | 1519 | 1 | A/N | — | DPP Flag | blank or "P" | Hardcoded: `SPACE(1)` | 875 |
| 99 | 1520 | 1 | A/N | 28 | Exempt PPIP | blank or "X" | Hardcoded: `SPACE(1)` | 876 |
| 100 | 1521–1530 | 10 | N | 55 | Employee's PPIP Premiums | zeroes | Hardcoded: `REPLICATE(0,10)` | 877 |
| 101 | 1531–1540 | 10 | N | 56 | PPIP Insurable Earnings | zeroes | Hardcoded: `REPLICATE(0,10)` | 878 |
| 102 | 1541 | 1 | N | 45 | Employer-Offered Dental Benefits | blanks | Hardcoded: `1` | 879 |
| 103 | 1542–1547 | 6 | N | 16A | Employee's Second CPP (CPP2) | blanks | Hardcoded: `REPLICATE(0,6)` | 880 |
| 104 | 1548–1553 | 6 | N | 17A | Employee's Second QPP (QPP2) | blanks | Hardcoded: `REPLICATE(0,6)` | 881 |

**CRA Box Reference (from RC4120 and canada.ca):**

| CRA Box | What to Report | Notes |
|---------|---------------|-------|
| **10** | Province of employment (2-char code: AB,BC,MB,NB,NL,NS,NT,NU,ON,PE,QC,SK,YT,US,ZZ) | **Separate T4 per province** if employee worked in multiple provinces |
| **12** | Social Insurance Number | 9 zeros if unavailable |
| **14** | Total employment income before deductions (salary, wages, bonuses, vacation pay, tips, director's fees) | Leave blank for employment codes 11,12,13,17 |
| **22** | **Federal + provincial (EXCEPT Quebec) + territorial income tax deducted** | Quebec PIT goes on RL-1 Box E only |
| **16** | Employee CPP contributions (not employer share) | Max for 2025: varies by earnings |
| **17** | Employee QPP contributions (Quebec employees) | |
| **18** | Employee EI premiums (not employer share) | |
| **24** | EI insurable earnings (max $65,700 for 2025) | Required |
| **26** | CPP/QPP pensionable earnings (max $81,200 for 2025) | Required |
| **28** | Exemption flags: (A) CPP/QPP, (B) EI, (C) PPIP | "X" if exempt for entire period |
| **29** | Employment code: 11=agency, 12=taxi, 13=barber, 14=salary deferral, 15=SAWP, 16=detached, 17=fisher | |
| **44** | Union dues deducted | |
| **45** | Dental benefits code: 1=none, 2=payee only, 3=payee+spouse+children, 4=payee+spouse, 5=payee+children | Required for 2024+ |
| **50** | 7-digit RPP/DPSP registration number | |
| **52** | Pension adjustment (dollars only) | |
| **55** | PPIP premiums (Quebec employees) | |
| **56** | PPIP insurable earnings | |

**T4 Other Information Codes (2-digit, used in fields 64–87):**

| Code | Description | Included in Box 14? |
|------|-------------|-------------------|
| 30 | Board and lodging | Yes |
| 31 | Special work site allowance | No |
| 32 | Travel in prescribed zone | Yes |
| 33 | Medical travel assistance | Yes |
| 34 | Personal automobile/motor vehicle use benefit | Yes |
| 36 | Interest-free/low-interest loans | Yes |
| 38 | Security options benefits (pre-Jun 2024) | Yes |
| 39 | Security options deduction 110(1)(d) (pre-Jun 2024) | No |
| 40 | Other taxable allowances and benefits | Yes |
| 41 | Security options deduction 110(1)(d.1) (pre-Jun 2024) | No |
| 42 | Employment commissions | Yes |
| 43 | Canadian Armed Forces/police deduction | Yes |
| 66 | Eligible retiring allowances | No |
| 67 | Non-eligible retiring allowances | No |
| 69 | Indian Act tax-exempt retiring allowances | No |
| 74 | Past-service contributions pre-1990 (contributor) | Yes |
| 75 | Past-service contributions pre-1990 (non-contributor) | Yes |
| 77 | Workers' compensation repaid to employer | No |
| 85 | Employee-paid private health plan premiums | No |
| 87 | Emergency services volunteer exempt amount | No |
| 90 | Security options benefits (post-Jun 2024) | Yes |
| 91 | Security options deduction 110(1)(d) (post-Jun 2024) | No |
| 92 | Security options deduction 110(1)(d.1) (post-Jun 2024) | No |
| 94 | Indian Act exempt RPP contributions | No |
| 95 | Indian Act exempt union dues | No |

**CRA XML filing constraint:** Max 6 "Other Information" fields per T4 slip; if more needed, create additional slip for same employee.

**Equifax FMO23:** Supports up to 12 Other Information box/amount pairs (fields 64–87).

