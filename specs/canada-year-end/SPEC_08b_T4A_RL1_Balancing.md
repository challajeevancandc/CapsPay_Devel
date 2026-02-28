← [Back to Master TOC](SPEC_00_MASTER.md)

### 8.4 T4A Form-Specific Fields (Positions 801–1618)

| Field # | Pos | Len | Fmt | CRA Box | Description | Default | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-----|---------|-------------|---------|----------------------------------|----------|
| 45 | 801–805 | 5 | A/N | — | Form Type = "T4A" | "T4A" | Hardcoded: `@P_format` | 1007 |
| 46 | 806–816 | 11 | N | 016 | Pension or Superannuation | zeroes | Hardcoded: `REPLICATE(0,11)` | 1008 |
| 47 | 817–827 | 11 | N | 018 | Lump Sum Payments | zeroes | Hardcoded: `REPLICATE(0,11)` | 1009 |
| 48 | 828–838 | 11 | N | 020 | Self-Employed Commissions | zeroes | Hardcoded: `REPLICATE(0,11)` | 1010 |
| 49 | 839–849 | 11 | N | **022** | **Income Tax Deducted** | zeroes | `#taxes.incomeTax` ← `Ps_Eor_Tax.Tax_Amount` × `@Us_To_CA_exchange_rate` | 1011 |
| 50 | 850–860 | 11 | N | 024 | Annuities | zeroes | Hardcoded: `REPLICATE(0,11)` | 1012 |
| 51 | 861–871 | 11 | N | **048** | **Fees for Services** | zeroes | `#taxes.grossTaxableForCAFIT` ← `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 1013 |
| 52 | 872–880 | 9 | N | 012 | Social Insurance Number | zeroes | Hardcoded: `REPLICATE(0,9)` | 1014 |
| 53 | 881–895 | 15 | A/N | 013 | **Recipient's Business Number** | | **[ISSUE-A]** Hardcoded: `IIF(c.payerName='CAPS','808872808RP0001','808871404RP0001')` — Should be: `Eo_Eor_Loan_Out_Corp.Fed_Id` | 1015 |
| 54 | 896–910 | 15 | A/N | **061** | **Payer's Account Number (BN)** | | `#taxes.pan` ← hardcoded per EOR+format in Phase 6 | 1016 |
| 55 | 911–950 | 40 | A/N | — | Employer/Payer Name | | `#commonfields.payerName` ← `Aa_Eor.Corp_Name` | 1017 |
| 56–79 | 951–1118 | varies | N | Other Info 1–12 | 12× (3-digit box# + 11-digit amount) | zeroes | Hardcoded: 12× `REPLICATE(0,3)` + `REPLICATE(0,11)` | 1018–1041 |
| 80 | 1119–1124 | 6 | A/N | — | Print Vendor Filler | | Hardcoded: `SPACE(6)` | 1042 |
| 81–82 | 1125–1137 | 13 | N | — | Filler | blanks | Hardcoded: `SPACE(5)` + `SPACE(8)` | 1043–1044 |
| 83–86 | 1138–1253 | 116 | A/N | — | Equifax Reserved Fields 1–4 | blanks | Hardcoded: `SPACE(29)` × 4 | 1045–1048 |
| 87 | 1254–1373 | 120 | A/N | — | Source File Name | blanks | Hardcoded: `SPACE(120)` | 1049 |
| 88 | 1374–1381 | 8 | N | — | Source File Line Number | blanks | Hardcoded: `SPACE(8)` | 1050 |
| 89 | 1382–1445 | 64 | A/N | — | Employee ID | blanks | Hardcoded: `SPACE(64)` | 1051 |
| 90 | 1446 | 1 | A/N | — | DPP Flag | blank or "P" | Hardcoded: `SPACE(1)` | 1052 |
| 91 | 1447–1618 | 1 | N | 015 | Payer-Offered Dental Benefits | | Hardcoded: `1` | 1053 |

**Key T4A differences from T4:**
- **No province of employment field** — T4A is not per-province
- **One slip per recipient** (corporation or individual) — all fees aggregated regardless of province
- Box numbers are **3-digit** (e.g., 048, 022) vs T4's 2-digit
- Dollar amounts are **11 digits** (vs T4's 10 digits)
- Field 52 (SIN) only for individuals; Field 53 (BN) for corporations — use one or the other
- Field 54 (Payer's Account Number) = the RP account number used for T4A filing

**CRA Box Reference for T4A (from RC4157 and canada.ca):**

| CRA Box | What to Report | Notes |
|---------|---------------|-------|
| **012** | Recipient's SIN (individuals only) | Do NOT use for businesses |
| **013** | Recipient's Business Number (corporations/partnerships) | Format: 9 digits + 2 letters + 4 digits |
| **015** | Dental benefits code (1-5) | Required if Box 016 has value (2024+) |
| **016** | Pension or superannuation | |
| **018** | Lump-sum payments from pension/DPSP/ALDA | |
| **020** | Self-employed commissions (excl. GST/HST/PST) | |
| **022** | **Income tax deducted — federal + provincial (EXCEPT Quebec) + territorial** | Same rule as T4 |
| **024** | Annuities (RRSP, LIF/RRIF, ALDA) | |
| **048** | **Fees for services (excl. GST/HST/PST)** | Required for amounts ≥ $500; penalties enforced 2026+ |
| **061** | Payer's 15-character payroll account number | CRA copies only |

**T4A Other Information Codes (3-digit, used in fields 56–79):**

| Code | Description |
|------|-------------|
| 028 | Other income (insurance, daycare, travel, board/lodging > $500) |
| 030 | Patronage allocations |
| 032 | RPP past service contributions (former employee) |
| 034 | Pension adjustment |
| 036 | Plan registration number (7-digit, when code 034 reported) |
| 037 | Advanced life deferred annuity (ALDA) purchase |
| 040 | RESP accumulated income payments |
| 042 | RESP educational assistance payments |
| 046 | Charitable donations |
| 102 | Lump-sum payments — non-resident services under 60(j) |
| 104 | Research grants |
| 105 | Scholarships, fellowships, bursaries, artists' project grants |
| 106 | Death benefits |
| 107 | Wage-loss replacement plan payments |
| 108 | RPP lump-sum (non-transferable) |
| 109 | Periodic payments from unregistered plan |
| 110 | Lump-sum accrued to Dec 31, 1971 |
| 115 | DPSP annuity/instalment payments |
| 116 | Medical travel assistance |
| 117 | Loan benefits |
| 118 | Medical premium benefits |
| 119 | Group term life insurance premiums |
| 124 | Board/lodging at special work sites (tax-exempt) |
| 125 | Disability benefits (not life annuity) |
| 126 | Pre-1990 past service contributions (while contributor) |
| 127 | Veterans' benefits |
| 128 | Veterans' benefits eligible for pension splitting |
| 129 | Tax-deferred cooperative share |
| 130 | Apprenticeship incentive/completion grants |
| 131 | RDSP payments |
| 132 | Wage Earner Protection Program |
| 133 | Variable pension benefits |
| 134 | TFSA/FHSA taxable amount |
| 144 | Indian Act exempt — other income |
| 146 | Indian Act exempt — pension/superannuation |
| 148 | Indian Act exempt — lump-sum payments |
| 150 | Labour Adjustment Benefits Act payments |
| 152 | Supplementary unemployment benefit plan (SUBP) |
| 154 | Cash award/prize from payer |
| 156 | Bankruptcy settlement — trustee wage payments |
| 158 | Lump-sum non-transferable (not reported elsewhere) |
| 162 | Pre-1990 past service (while not contributor) |
| 180 | DPSP lump-sum (non-transferable) |
| 190 | Lump-sum from unregistered plan |
| 194 | PRPP payments |
| 195 | Indian Act exempt — PRPP payments |
| 196 | Tuition assistance for adult basic education |
| 200 | Provincial/territorial COVID-19 assistance |
| 201 | Repayment of COVID-19 assistance |
| 210 | Postdoctoral fellowship income |

**CRA XML constraint:** Max 12 "Other Information" fields per T4A slip; duplicate codes prohibited.

### 8.5 RL-1 Form-Specific Fields (Positions 801–1884)

| Field # | Pos | Len | Fmt | RQ Box | Description | Default | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-----|--------|-------------|---------|----------------------------------|----------|
| 45 | 801–805 | 5 | A/N | — | Form Type = "RL-1" | "RL-1" | Hardcoded: `@P_format` | 1170 |
| 46 | 806–815 | 10 | N | **A** | **Employment Income** | zeroes | `#taxes.grossTaxableForCAFIT` ← `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 1171 |
| 47 | 816–825 | 10 | N | B | QPP Contribution | zeroes | Hardcoded: `REPLICATE(0,10)` | 1172 |
| 48 | 826–835 | 10 | N | C | EI Premiums | zeroes | Hardcoded: `REPLICATE(0,10)` | 1173 |
| 49 | 836–845 | 10 | N | D | RPP Contributions | zeroes | Hardcoded: `REPLICATE(0,10)` | 1174 |
| 50 | 846–855 | 10 | N | **E** | **Quebec Income Tax Withheld** | zeroes | `#taxes.incomeTax` ← `Ps_Eor_Tax.Tax_Amount` (QC PIT only, `Pr_Tax_Type.Tax_Type_Id = 13330`) × `@Us_To_CA_exchange_rate` | 1175 |
| 51 | 856–865 | 10 | N | F | Union Dues | zeroes | Hardcoded: `REPLICATE(0,10)` | 1176 |
| 52 | 866–875 | 10 | N | G | Pensionable Salary/Wages (QPP) | zeroes | Hardcoded: `REPLICATE(0,10)` | 1177 |
| 53 | 876–885 | 10 | N | H | QPIP Premiums | zeroes | Hardcoded: `REPLICATE(0,10)` | 1178 |
| 54 | 886–895 | 10 | N | I | QPIP Insurable Salary/Wages | zeroes | Hardcoded: `REPLICATE(0,10)` | 1179 |
| 55 | 896–905 | 10 | N | J | Private Health Services Plan | zeroes | Hardcoded: `REPLICATE(0,10)` | 1180 |
| 56 | 906–915 | 10 | N | K | Trips — Designated Remote Area | zeroes | Hardcoded: `REPLICATE(0,10)` | 1181 |
| 57 | 916–925 | 10 | N | L | Other Benefits | zeroes | Hardcoded: `REPLICATE(0,10)` | 1182 |
| 58 | 926–935 | 10 | N | M | Commissions (included in Box A or R) | zeroes | Hardcoded: `REPLICATE(0,10)` | 1183 |
| 59 | 936–945 | 10 | N | N | Charitable Donations | zeroes | Hardcoded: `REPLICATE(0,10)` | 1184 |
| 60 | 946–955 | 10 | N | O | Other Taxable Income (not in Box A) | zeroes | Hardcoded: `REPLICATE(0,10)` | 1185 |
| 61 | 956–965 | 10 | N | P | Multi-Employer Insurance Plan | zeroes | Hardcoded: `REPLICATE(0,10)` | 1186 |
| 62 | 966–975 | 10 | N | Q | Deferred Salary/Wages (tax-exempt) | zeroes | Hardcoded: `REPLICATE(0,10)` | 1187 |
| 63 | 976–985 | 10 | N | R | Indian Income on Reserve | zeroes | Hardcoded: `REPLICATE(0,10)` | 1188 |
| 64 | 986–995 | 10 | N | S | Tips Received (not in Box T) | zeroes | Hardcoded: `REPLICATE(0,10)` | 1189 |
| 65 | 996–1005 | 10 | N | T | Tips Allocated by Employer | zeroes | Hardcoded: `REPLICATE(0,10)` | 1190 |
| 66 | 1006–1015 | 10 | N | U | Phased Retirement | zeroes | Hardcoded: `REPLICATE(0,10)` | 1191 |
| 67 | 1016–1024 | 9 | N | — | Social Insurance Number | | Hardcoded: `REPLICATE(0,9)` **[ISSUE-F]** Should be: `Eo_Eor_Employee_Master.SSN` | 1192 |
| 68 | 1025–1033 | 9 | A/N | — | Reference Number (Employee #) | blanks | Hardcoded: `SPACE(9)` | 1193 |
| 69 | 1034–1042 | 9 | A/N | — | Tax Slip Number (mag tape) | blanks | Hardcoded: `SPACE(9)` | 1194 |
| 70 | 1043–1058 | 16 | A/N | — | Account Number / Business Number | | `#taxes.pan` ← hardcoded per EOR+format in Phase 6 | 1195 |
| 71–73 | 1059–1178 | 120 | A/N | — | Filler | blanks | Hardcoded: `SPACE(40)` × 3 | 1196–1198 |
| 74 | 1179–1180 | 2 | A/N | Code O | Code for Box O income type | blanks | Hardcoded: `SPACE(2)` | 1199 |
| 75 | 1181–1189 | 9 | N | — | CPP Contributions (mag tape) | zeroes | Hardcoded: `REPLICATE(0,9)` | 1200 |
| 76 | 1190–1197 | 8 | A/N | — | Filler | blanks | Hardcoded: `SPACE(8)` | 1201 |
| 77 | 1198–1206 | 9 | A/N | — | Tax Slip Number (paper copy) | blanks | Hardcoded: `SPACE(9)` | 1202 |
| 78–79 | 1207–1219 | 13 | | — | Filler | blanks | Hardcoded: `SPACE(5)` + `SPACE(8)` | 1203–1204 |
| 80–83 | 1220–1335 | 116 | A/N | — | Equifax Reserved Fields 1–4 | blanks | Hardcoded: `SPACE(29)` × 4 | 1205–1208 |
| 84 | 1336–1455 | 120 | A/N | — | Source File Name | blanks | Hardcoded: `SPACE(120)` | 1209 |
| 85 | 1456–1463 | 8 | N | — | Source File Line Number | blanks | Hardcoded: `SPACE(8)` | 1210 |
| 86 | 1464–1527 | 64 | A/N | — | Employee ID | blanks | Hardcoded: `SPACE(64)` | 1211 |
| 87 | 1528 | 1 | A/N | — | DPP Flag | blank or "P" | Hardcoded: `SPACE(1)` | 1212 |
| 88 | 1529–1538 | 10 | N | V | Meals and Accommodation | zeroes | Hardcoded: `REPLICATE(0,10)` | 1213 |
| 89 | 1539–1548 | 10 | N | W | Motor Vehicle Personal Use | zeroes | Hardcoded: `REPLICATE(0,10)` | 1214 |
| 90–97 | 1549–1612 | varies | A/N | — | 4× (5-char code + 11-digit amount) Additional Info | blanks/zeroes | Hardcoded: 4× `SPACE(5)` + `REPLICATE(0,11)` | 1215–1222 |
| 98 | 1613–1884 | 272 | A/N | — | Equifax Filler | blanks | Hardcoded: `SPACE(272)` | 1223 |

**Revenu Quebec RL-1 Box Reference (from RL-1.G-V Guide):**

| RQ Box | What to Report | Relationship to T4 |
|--------|---------------|-------------------|
| **A** | Employment income before source deductions (salary, wages, bonuses) | Same concept as T4 Box 14 but for Quebec only |
| **B** | QPP contributions (B.A = base QPP, B.B = additional QPP) | Equivalent to T4 Box 17 |
| **C** | Employment Insurance premiums | Same as T4 Box 18 |
| **D** | RPP contributions (current and past service) | Same as T4 Box 20 |
| **E** | **Quebec provincial income tax withheld** (including health contribution) | **NOT on T4** — this is the Quebec split |
| **F** | Union dues | Same as T4 Box 44 |
| **G** | Pensionable salary/wages under QPP | Similar to T4 Box 26 |
| **H** | QPIP premiums | Equivalent to T4 Box 55 |
| **I** | QPIP insurable salary/wages | Equivalent to T4 Box 56 |
| **J** | Private health services plan — employer-paid amount | |
| **K** | Trips for resident of designated remote area | |
| **L** | Other taxable benefits (GST/QST included) | |
| **M** | Commissions included in Box A or R | |
| **N** | Charitable donations/gifts | Same as T4 Box 46 |
| **O** | Other taxable income not in Box A | Requires Code O (field 74) |
| **P** | Multi-employer insurance plan contributions | |
| **Q** | Deferred salary/wages (tax-exempt, not in Box A/R) | |
| **R** | Indian income on reserve/premises | |
| **S** | Tips received (not in Box T), included in Box A/R | |
| **T** | Tips allocated by employer, included in Box A/R | |
| **U** | Phased retirement deemed salary/wages | |
| **V** | Meals and accommodation | |
| **W** | Motor vehicle personal use (standby charge + operating benefit) | |

**RL-1 Additional Information Codes (Renseignements complementaires):**
- Format: alphanumeric code (e.g., "A-1", "B-1", "D-2") + dollar amount
- FMO23 supports 4 code/amount pairs (fields 90–97), each: 5-char code + 11-digit amount

| Code | Description |
|------|-------------|
| A-1 to A-14 | Various employee benefits and deductions |
| B-1, B-2 | Canada Pension Plan contributions |
| D-1, D-2, D-3 | Retirement compensation arrangements / past service |
| O-6 to O-10 | Emergency/recovery benefit repayments |
| L-2 to L-10 | Various taxable/non-taxable benefits |

### 8.6 Balancing Records (Record Type 3)

Each file must contain a balancing record summarizing totals per Business Number (PAN).

#### T4 Balancing Record

| Field # | Pos | Len | Description | CRA Box | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-------------|---------|----------------------------------|----------|
| 1 | 1 | 1 | Record Type = "3" | — | Hardcoded: `3` | 889 |
| 2 | 2–6 | 5 | Form Type = "T4" | — | Hardcoded: `@P_format` | 891 |
| 3 | 7–19 | 13 | Total Employment Income | 14 | `SUM(#taxes_total.grossTaxableForCAFIT)` ← aggregated from `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 892 |
| 4 | 20–32 | 13 | Total Income Tax Deducted | 22 | `SUM(#taxes_total.incomeTax)` ← aggregated from `Ps_Eor_Tax.Tax_Amount` × `@Us_To_CA_exchange_rate` | 893 |
| 5 | 33–44 | 12 | Total CPP Contributions | 16 | Hardcoded: `REPLICATE(0,12)` | 894 |
| 6 | 45–56 | 12 | Total EI Insurable Earnings | 24 | Hardcoded: `REPLICATE(0,12)` | 895 |
| 7 | 57–68 | 12 | Total QPP Contributions | 17 | Hardcoded: `REPLICATE(0,12)` | 896 |
| 8 | 69–80 | 12 | Total Pensionable Earnings | 26 | Hardcoded: `REPLICATE(0,12)` | 897 |
| 9 | 81–92 | 12 | Total EI Premiums | 18 | Hardcoded: `REPLICATE(0,12)` | 898 |
| 10 | 93–104 | 12 | Total Union Dues | 44 | Hardcoded: `REPLICATE(0,12)` | 899 |
| 11 | 105–116 | 12 | Total RPP Contributions | 20 | Hardcoded: `REPLICATE(0,12)` | 900 |
| 12 | 117–128 | 12 | Total Charitable Donations | 46 | Hardcoded: `REPLICATE(0,12)` | 901 |
| 13 | 129–141 | 13 | Total Pension Adjustment | 52 | Hardcoded: `REPLICATE(0,13)` | 902 |
| 14–25 | 142–285 | 144 | Total Other Info Boxes 1–12 (12× 12 digits) | | Hardcoded: 12× `REPLICATE(0,12)` | 903–914 |
| 26 | 286–300 | 15 | **Payroll Account Number** | — | `#taxes_total.pan` ← hardcoded per EOR+format in Phase 6 | 915 |
| 27 | 301–312 | 12 | Total PPIP Premiums | 55 | Hardcoded: `REPLICATE(0,12)` | 916 |
| 28 | 313–324 | 12 | Total PPIP Insurable Earnings | 56 | Hardcoded: `REPLICATE(0,12)` | 917 |
| 29 | 325–336 | 12 | Total CPP2 Contributions | 16A | Hardcoded: `REPLICATE(0,12)` | 918 |
| 30 | 337–348 | 12 | Total QPP2 Contributions | 17A | Hardcoded: `REPLICATE(0,12)` | 919 |

#### T4A Balancing Record

| Field # | Pos | Len | Description | CRA Box | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-------------|---------|----------------------------------|----------|
| 1 | 1 | 1 | Record Type = "3" | — | Hardcoded: `3` | 1059 |
| 2 | 2–6 | 5 | Form Type = "T4A" | — | Hardcoded: `@P_format` | 1061 |
| 3 | 7–21 | 15 | Total Pension/Superannuation | 016 | Hardcoded: `REPLICATE(0,15)` | 1062 |
| 4 | 22–36 | 15 | Total Lump Sum Payments | 018 | Hardcoded: `REPLICATE(0,15)` | 1063 |
| 5 | 37–51 | 15 | Total Self-Employed Commissions | 020 | Hardcoded: `REPLICATE(0,15)` | 1064 |
| 6 | 52–66 | 15 | Total Income Tax Deducted | 022 | `SUM(#taxes_total.incomeTax)` ← aggregated from `Ps_Eor_Tax.Tax_Amount` × `@Us_To_CA_exchange_rate` | 1065 |
| 7 | 67–81 | 15 | Total Annuities | 024 | Hardcoded: `REPLICATE(0,15)` | 1066 |
| 8 | 82–96 | 15 | Total Fees for Services | 048 | `SUM(#taxes_total.grossTaxableForCAFIT)` ← aggregated from `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 1067 |
| 9–20 | 97–240 | 144 | Total Other Info Boxes 1–12 (12× 12 digits) | | Hardcoded: 12× `REPLICATE(0,12)` | 1068–1079 |
| 21 | 241–255 | 15 | **Payer's Account Number (BN)** | 061 | `#taxes_total.pan` ← hardcoded per EOR+format in Phase 6 | 1080 |
| 22 | 256–916 | 661 | Filler | — | Hardcoded: `SPACE(661)` | 1081 |
| 23 | 917–1266 | 350 | Equifax Filler | — | Hardcoded: `SPACE(350)` | 1082 |

#### RL-1 Balancing Record

| Field # | Pos | Len | Description | RQ Box | CAPSPay Source (DB Table.Column) | SQL Line |
|---------|-----|-----|-------------|--------|----------------------------------|----------|
| 1 | 1 | 1 | Record Type = "3" | — | Hardcoded: `3` | 1229 |
| 2 | 2–6 | 5 | Form Type = "RL-1" | — | Hardcoded: `@P_format` | 1231 |
| 3 | 7–18 | 12 | Total Employment Income | A | `SUM(#taxes_total.grossTaxableForCAFIT)` ← aggregated from `Tc_Timecard_Gross.G_Gross` + `Tc_Expense.Expense_Amount` + `Tc_Other_Pay.Other_Pay_Total_Gross` × `@Us_To_CA_exchange_rate` | 1232 |
| 4 | 19–30 | 12 | Total QPP Contributions | B | Hardcoded: `REPLICATE(0,12)` | 1233 |
| 5 | 31–42 | 12 | Total EI Premiums | C | Hardcoded: `REPLICATE(0,12)` | 1234 |
| 6 | 43–54 | 12 | Total RPP Contributions | D | Hardcoded: `REPLICATE(0,12)` | 1235 |
| 7 | 55–66 | 12 | Total Quebec Income Tax | E | `SUM(#taxes_total.incomeTax)` ← aggregated from `Ps_Eor_Tax.Tax_Amount` (QC PIT only) × `@Us_To_CA_exchange_rate` | 1236 |
| 8 | 67–78 | 12 | Total Union Dues | F | Hardcoded: `REPLICATE(0,12)` | 1237 |
| 9 | 79–90 | 12 | Total Pensionable Earnings (QPP) | G | Hardcoded: `REPLICATE(0,12)` | 1238 |
| 10 | 91–102 | 12 | Total Meals/Accommodations | V | Hardcoded: `REPLICATE(0,12)` | 1239 |
| 11 | 103–114 | 12 | Total Motor Vehicle Personal Use | W | Hardcoded: `REPLICATE(0,12)` | 1240 |
| 12 | 115–126 | 12 | Total Private Health Plan | J | Hardcoded: `REPLICATE(0,12)` | 1241 |
| 13 | 127–138 | 12 | Total Trips (Remote Areas) | K | Hardcoded: `REPLICATE(0,12)` | 1242 |
| 14 | 139–150 | 12 | Total Other Benefits | L | Hardcoded: `REPLICATE(0,12)` | 1243 |
| 15 | 151–162 | 12 | Total Commissions | M | Hardcoded: `REPLICATE(0,12)` | 1244 |
| 16 | 163–174 | 12 | Total Charitable Donations | N | Hardcoded: `REPLICATE(0,12)` | 1245 |
| 17 | 175–186 | 12 | Total Other Taxable Income | O | Hardcoded: `REPLICATE(0,12)` | 1246 |
| 18 | 187–198 | 12 | Total Multi-Employer Insurance | P | Hardcoded: `REPLICATE(0,12)` | 1247 |
| 19 | 199–210 | 12 | Total Deferred Salary (Tax-Exempt) | Q | Hardcoded: `REPLICATE(0,12)` | 1248 |
| 20 | 211–222 | 12 | Total Indian Income on Reserve | R | Hardcoded: `REPLICATE(0,12)` | 1249 |
| 21 | 223–234 | 12 | Total Tips | S | Hardcoded: `REPLICATE(0,12)` | 1250 |
| 22 | 235–246 | 12 | Total Allocated Tips | T | Hardcoded: `REPLICATE(0,12)` | 1251 |
| 23 | 247–258 | 12 | Total Phased Retirement | U | Hardcoded: `REPLICATE(0,12)` | 1252 |
| 24 | 259–274 | 16 | Account Number / Business Number | — | Hardcoded: `REPLICATE(0,16)` | 1253 |
| 25 | 275–286 | 12 | Total CPP Contributions | — | Hardcoded: `REPLICATE(0,12)` | 1254 |
| 26 | 287–298 | 12 | Total QPIP Premiums | H | Hardcoded: `REPLICATE(0,12)` | 1255 |
| 27 | 299–310 | 12 | Total QPIP Insurable Salary | I | Hardcoded: `REPLICATE(0,12)` | 1256 |
| 28–31 | 311–358 | 48 | Total Additional Info Values 1–4 (4× 12 digits) | — | Hardcoded: 4× `REPLICATE(0,12)` | 1257–1260 |
| 32 | 359–1200 | 842 | Equifax Filler | — | Hardcoded: `SPACE(842)` | 1261 |

