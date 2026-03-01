# Canada Year-End Script Findings

Independent test suite validation results from comparing script .dat output
against independent recalculation from source database tables.

**Test run**: 124 passed, 8 failed, 6 skipped, 2 xpassed

---

## FINDING-1: Tax_Type_Id 9074 Included on Canadian Tax Forms

**Severity**: HIGH
**Affects**: T4A Box 022, T4 Box 22
**Scripts**: CPY-4471 (T4A), CPY-4473 (T4)

### What

All three scripts use the filter:
```sql
WHERE (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)
```
Tax_Type_Id 9074 is a legacy non-Symmetry Federal Withholding Tax classified as
**Country = 'US'** in the `Pr_Tax_Type` table. It was replaced in 2015 by
Symmetry Tax_Type_Id 13319 and is marked `Is_Deleted = 1` in
`Pr_Tax_Non_Symmetry`.

### Impact

- **T4A Box 022**: Entire $63,272.99 of reported tax comes through 9074.
  Independent recalculation (pt.Country='CA' only) returns $0.
- **T4 Box 22**: Affects 36 employees whose taxes flow exclusively through 9074.
  Total impact: ~$356.95 net difference.

### Why This Matters

CRA T4/T4A Box 022 = "Income tax deducted". Canadian tax forms should report
Canadian taxes only. Including a US-classified tax type risks CRA non-compliance.

### Recommendation

Remove `OR pt.Tax_Type_Id = 9074` from all three scripts. If 9074 records
represent legitimate Canadian taxes, update `Pr_Tax_Type.Country` to 'CA' for
Tax_Type_Id 9074 in the database.

---

## FINDING-2: Is_Taxable Flag vs Tax Engine Disagreement (T4 Box 14)

**Severity**: MEDIUM
**Affects**: T4 Box 14 (22 employees, $52,598.11 total)
**Script**: CPY-4473 (T4)

### What

The script computes Box 14 (Employment Income) using `Amount_Calculated_On` from
`Ps_Eor_Tax` — the gross amount the tax engine used to calculate taxes.

Independent recalculation uses `Is_Taxable = 1` from source tables
(Tc_Timecard_Gross, Tc_Expense, Tc_Other_Pay) — the raw taxable gross flag.

The script reports $52,598.11 MORE than the Is_Taxable=1 gross.

### Per-Employee Pattern

21 of 22 affected employees show **dat > recalc** by 30-40%, meaning the tax
engine calculated on amounts NOT flagged Is_Taxable=1 in source tables.

1 outlier (TBLTXUVXA) shows the opposite: dat=$546.61 vs recalc=$8,042.31,
suggesting the tax engine used a much lower amount than raw Is_Taxable gross.

### Why This Matters

The `Is_Taxable` flag and the tax engine's `Amount_Calculated_On` should agree.
If they don't, either:
- Source table `Is_Taxable` flags are stale/incorrect, OR
- The tax engine applies additional logic beyond the Is_Taxable flag

### Recommendation

Audit the 22 affected employees. For each, compare the raw Is_Taxable gross
against Amount_Calculated_On to identify which items cause the disagreement.
Correct the Is_Taxable flags or document the tax engine's additional logic.

---

## FINDING-3: QC PIT Not Flowing to RL-1 Output (3 Employees)

**Severity**: MEDIUM
**Affects**: RL-1 Box E (3 employees, $448.07 total)
**Script**: CPY-4476 (RL-1)

### What

Three employees have QC PIT records (Tax_Type_Id 13330) in Ps_Eor_Tax, but
the RL-1 .dat output shows Box E = $0 for them:

| Employee | DB QC PIT | .dat Box E |
|----------|-----------|------------|
| JWEWQGQV, LPVNQ | $123.50 | $0.00 |
| OGCPLUAW, YYGBMG | $113.71 | $0.00 |
| RQHGCGR, GVTUQ | $210.86 | $0.00 |

### Root Cause

The script builds tax data through several temp tables
(#timecards → #tax_timecards → #taxes_by_type → #taxes). If these employees'
timecards are excluded at the #timecards stage (e.g., by prior-year adjustment
filter or invoice group filter), their QC PIT never reaches the output.

### Why This Matters

Revenu Quebec requires Box E to report ALL QC provincial income tax deducted.
Missing $448.07 across 3 employees means incorrect RL-1 filing.

### Recommendation

Investigate why these 3 employees' timecards are excluded from #timecards_RL_1.
Verify whether the prior-year exclusion filter or another condition incorrectly
drops their records.

---

## FINDING-4: Zero-Dollar RL-1 Record

**Severity**: LOW
**Affects**: RL-1 (1 record)
**Script**: CPY-4476 (RL-1)

### What

Record 599 in the RL-1 output has both Box A (Employment Income) = $0 and
Box E (Quebec Tax) = $0.

### Why This Matters

A zero-dollar RL-1 slip serves no filing purpose. CRA/Revenu Quebec does not
require RL-1 for employees with zero Quebec employment income.

### Recommendation

Add a filter to exclude records where both Box A = 0 AND Box E = 0 from the
final output.

---

## FINDING-5: Empty Province in Project Location Data

**Severity**: LOW
**Affects**: T4 Box 14 (1 employee)
**Script**: Data quality issue

### What

Employee JNPFWY/VYPHB has work performed at a project location where
`Cl_Project_Location.State` is empty. The script assigns this employee to
province 'QC' (via `Pr_Tax_Type.State` from the tax jurisdiction), while
independent recalculation cannot attribute the income to any province.

.dat shows: (JNPFWY, VYPHB, QC) = $2,343.06
Recalc shows: no record (empty province filtered out)

### Recommendation

Fix the empty `State` in `Cl_Project_Location` for this employee's work
location.

---

## FINDING-6: T4A Box 048 Rounding (32 Cents)

**Severity**: INFORMATIONAL
**Affects**: T4A Box 048
**Script**: CPY-4471 (T4A)

### What

Total Box 048: dat=292,742,224 vs recalc=292,742,192 (diff=32 cents, 0.00001%).

Both use CAST truncation on taxable gross, but aggregation granularity differs
slightly. This is a rounding artifact, not a logic error.

### Recommendation

No action required. Monitor in future runs.
