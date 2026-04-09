# SL Sheet vs Rebate Report Reconciliation Guide

**Created**: April 8, 2026  
**Purpose**: Ensure invoices from Subledger (SL) Sheet match with Rebate Report

---

## Overview

This guide explains how to reconcile the **SL Sheet** (Subledger) with the **Rebate Report** to ensure data accuracy and completeness. The reconciliation validates that:

1. ✅ All invoices in the Rebate Report exist in the SL Sheet
2. ✅ Customer numbers match between sources
3. ✅ Accounted Net amounts are correct
4. ✅ Rebate calculations are based on proper invoice totals

---

## What is "Accounted Net"?

**Accounted Net** is the field from the SL Sheet that represents:
- **The invoice amount charged to the client** (fees, handling charges, etc.)
- This is what appears on the client's invoice
- This is what rebates should be calculated against

**Formula**: `Accounted Net = Invoice_Amount`
- In database: `ig.Invoice_Amount` from `Pr_Invoice_Group` table
- Represents fees charged to client
- Does NOT include Net Payroll (that's what you pay employees)

---

## Why This Reconciliation Matters

### Critical Issues to Catch:

**1. Rebate exists but Invoice NOT in SL Sheet** ❌
- CRITICAL ERROR
- Means rebate was generated for an invoice that doesn't exist
- Could indicate data integrity issue
- Must be investigated immediately

**2. Customer Number Mismatch** ❌
- CRITICAL ERROR
- Rebate linked to wrong customer
- Could result in incorrect client credits
- Must be corrected before export

**3. Invoices in SL without Rebates** ⚠️
- WARNING (may be normal)
- Some clients don't have rebate agreements
- Verify if expected or if rebate is missing

---

## Files Created

### 1. SL-vs-Rebate-Report-Reconciliation.sql
**Comprehensive reconciliation script**

**What it does**:
- Loads all invoices from SL Sheet
- Loads all rebate records from Rebate Report
- Compares invoice-by-invoice
- Identifies mismatches and errors
- Generates detailed issue reports
- Provides summary statistics

**Output Sections**:
1. **Main Reconciliation** - All invoices with status flags
2. **Summary Statistics** - Counts and totals
3. **Critical Errors** - Rebates without SL invoices
4. **Customer Mismatches** - Wrong customer linkages
5. **Warnings** - SL invoices without rebates
6. **Rebate Breakdown** - By pay code (HF vs WC)

### 2. simple-invoice-comparison.sql (Updated)
**Quick comparison now includes**:
- `SL_Accounted_Net` column
- `Rebate_Pct_Of_Accounted_Net` calculation
- Clear comparison between SL and Rebate data

---

## How to Run Reconciliation

### Step 1: Set Parameters
```sql
DECLARE @P_Invoice_Date_From DATE = '01/01/2026',  -- Quarter start
        @P_Invoice_Date_To DATE = '04/01/2026',      -- Quarter end + 1 day
        @P_AR_Date DATE = '04/05/2026',               -- 5th of following month
        @P_Min_Work_Date DATE='01/01/2026',          -- First day of quarter
        @P_Max_Work_Date DATE='03/31/2026'           -- Last day of quarter
```

### Step 2: Run Script
1. Open `SL-vs-Rebate-Report-Reconciliation.sql`
2. Execute entire script
3. Review results in multiple result sets

### Step 3: Review Results

#### A. Main Reconciliation Grid
Look for:
- ❌ **ERROR** status - Must be fixed before proceeding
- ⚠️ **WARNING** status - Review but may be acceptable
- ✅ **OK** status - Properly reconciled

#### B. Summary Statistics
Validate:
```
Total Invoices in SL Sheet:        145
Total Invoices in Rebate Report:   150  ← Should be ≤ SL count
Invoices Successfully Reconciled:  140
Invoices with ERRORS:              0    ← MUST be zero!
Invoices with WARNINGS:            5    ← Review these
```

#### C. Issue Details
- **Critical Errors** - MUST be zero or resolved
- **Customer Mismatches** - MUST be zero
- **Warnings** - Review each one

---

## Expected Results

### ✅ Perfect Reconciliation
```
Summary Statistics:
- Total Invoices in SL Sheet: 150
- Total Invoices in Rebate Report: 145
- Successfully Reconciled: 145
- ERRORS: 0
- WARNINGS: 5 (clients without rebate agreements)

All rebate invoices match SL Sheet ✓
No customer mismatches ✓
Rebate % of Accounted Net: 1.25% (reasonable) ✓
```

### ❌ Issues Found
```
❌ CRITICAL: Rebates exist but Invoice NOT in SL Sheet:
Invoice: 1001397123 | Customer: ABC123 | Amount: $5,000
→ Investigation required!

❌ CRITICAL: Customer Number Mismatch:
Invoice: 1001397234 | SL Customer: XYZ789 | Rebate Customer: XYZ790
→ Must correct before export!
```

---

## Troubleshooting Common Issues

### Issue 1: "Rebate exists but NOT in SL Sheet"

**Symptoms**:
- Invoice appears in Rebate Report
- Same invoice NOT in SL Sheet query results

**Investigation Steps**:

1. **Check if invoice is finalized**:
```sql
SELECT 
    inv.Invoice_Num,
    ig.Is_Finalized,
    ig.Is_Checks_Printed,
    ig.Is_Sent_To_Accounting,
    ig.Hold_Release_On
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
WHERE inv.Invoice_Num = [MISSING_INVOICE_NUM]
```

2. **Check Hold_Release_On date**:
- Is it within the quarter date range?
- Could be a date filter issue

3. **Check batch linkage**:
```sql
SELECT 
    inv.Invoice_Num,
    COUNT(pb.Batch_Id) AS Batch_Count
FROM CapsPay.Pr_Invoice inv
    LEFT JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
WHERE inv.Invoice_Num = [MISSING_INVOICE_NUM]
GROUP BY inv.Invoice_Num
```
- If Batch_Count = 0, invoice has no batches (shouldn't happen)

**Common Causes**:
- Invoice not finalized when SL query ran
- Date filter difference between queries
- Batch deleted or missing
- Invoice in AR but not properly processed in subledger

**Resolution**:
- If invoice should be in SL: Investigate why it's not finalized/processed
- If invoice shouldn't have rebate: Remove from AR or mark as exception

---

### Issue 2: "Customer Number Mismatch"

**Symptoms**:
- Invoice exists in both sources
- Customer number differs between SL and Rebate

**Investigation Steps**:

1. **Check customer linkage**:
```sql
-- SL Side (via Project/Client)
SELECT 
    inv.Invoice_Num,
    cl.Am_Customer_Num AS SL_Customer,
    cl.Client_Name AS SL_Client_Name
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
    JOIN CapsPay.Cl_Project pr ON pr.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
WHERE inv.Invoice_Num = [MISMATCHED_INVOICE]

-- Rebate Side (from AR Invoice)
SELECT 
    inv.Invoice_Num,
    prarinv.Am_Customer_Num AS AR_Customer,
    prarinv.Client_Name AS AR_Client_Name
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_AR_Invoice prarinv ON prarinv.Invoice_Id = inv.Invoice_Id
WHERE inv.Invoice_Num = [MISMATCHED_INVOICE]
    AND prarinv.Type = 'Rebate'
```

2. **Verify correct customer**:
- Which customer number is correct?
- Check project assignment
- Check AR import data

**Common Causes**:
- AR import file has wrong customer number
- Project assigned to wrong client
- Client merger/change not reflected in AR

**Resolution**:
- Correct customer assignment in source system
- Re-import AR data if incorrect
- Document exception if temporary state

---

### Issue 3: "Accounted Net doesn't match expectation"

**Symptoms**:
- Rebate as % of Accounted Net seems too high or too low
- Expected ~1-3%, seeing 10% or 0.1%

**Investigation Steps**:

1. **Verify Accounted Net calculation**:
```sql
SELECT 
    inv.Invoice_Num,
    ig.Invoice_Amount AS Accounted_Net,
    ig.Net_Payroll,
    ig.Pay_Date
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
WHERE inv.Invoice_Num = [QUESTIONABLE_INVOICE]
```

2. **Check rebate amount**:
```sql
SELECT 
    inv.Invoice_Num,
    prarinv.Item_Amount,
    prarinv.Item_Description,
    prarinv.Pay_Code
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_AR_Invoice prarinv ON prarinv.Invoice_Id = inv.Invoice_Id
WHERE inv.Invoice_Num = [QUESTIONABLE_INVOICE]
    AND prarinv.Type = 'Rebate'
```

3. **Calculate expected rebate**:
- Accounted Net × Rebate Rate = Expected Rebate
- Compare with actual rebate amount

**Common Causes**:
- Manual adjustment in AR
- Rebate based on different calculation base
- Special client agreement
- Correction/reversal

**Resolution**:
- Document if manual adjustment is approved
- Verify calculation method is correct
- Get Finance approval for variances

---

## Quick Reference: Column Meanings

### From SL Sheet (Subledger)
| Column | Source | Meaning |
|--------|--------|---------|
| Invoice_Number | Pr_Invoice.Invoice_Num | Invoice identifier |
| Customer_Number | Cl_Client.Am_Customer_Num | AccountMate customer# |
| SL_Accounted_Net | Pr_Invoice_Group.Invoice_Amount | Fees charged to client |
| SL_Net_Payroll | Pr_Invoice_Group.Net_Payroll | Amount paid to employees |
| SL_Pay_Date | Pr_Invoice_Group.Pay_Date | Check/payment date |

### From Rebate Report
| Column | Source | Meaning |
|--------|--------|---------|
| Rebate_Amount | Pr_AR_Invoice.Item_Amount × -1 | Total rebate credit |
| Rebate_Pay_Code | Pr_AR_Invoice.Pay_Code | HF Rebate or WC Rebate |
| Rebate_Pct | Item_Description | Extracted rebate % |
| Rebate_GL_Account | Pr_AR_Invoice.GL_Account | 2255 (HF) or 2258 (WC) |

### Calculated Fields
| Column | Formula | Meaning |
|--------|---------|---------|
| Rebate_Pct_Of_Accounted_Net | (Rebate ÷ Accounted Net) × 100 | Rebate as % of invoice |
| Is_Reconciled | Match logic | 1 = matched, 0 = issue |

---

## Validation Checklist

Before finalizing quarterly rebate report:

- [ ] Run `SL-vs-Rebate-Report-Reconciliation.sql`
- [ ] Verify ERRORS count = 0
- [ ] Review all WARNING items
- [ ] Confirm all rebate invoices exist in SL Sheet
- [ ] Validate customer numbers match
- [ ] Check Rebate % of Accounted Net is reasonable (typically 0.5% - 5%)
- [ ] Review largest rebate amounts for accuracy
- [ ] Get Finance approval for any variances
- [ ] Document exceptions and resolutions
- [ ] Export final rebate file only after reconciliation passes

---

## Integration with Process

### Updated Workflow:

```
1. TCA Hierarchy Import → Loads AR data
2. Run main rebate query → Generates rebate records
3. ✨ Run SL reconciliation ✨ (NEW!) → Validates data
4. Investigate issues → Fix errors
5. Get approvals → Document variances
6. Generate final export → Create CSV
7. Submit to Oracle
```

---

## Best Practices

1. **Always reconcile before export** - Don't skip this step!
2. **Zero errors required** - Don't export with critical errors
3. **Document all warnings** - Even if they're expected
4. **Review large variances** - Any rebate > $10,000
5. **Coordinate with Finance** - Get approval for exceptions
6. **Keep audit trail** - Save reconciliation results
7. **Compare to prior quarter** - Look for unusual changes

---

## Common Questions

### Q: What if I have invoices in SL without rebates?
**A**: This is usually normal. Not all clients have rebate agreements. Review the list and confirm these clients shouldn't have rebates.

### Q: How do I know if Accounted Net is correct?
**A**: It should equal `Invoice_Amount` from the Invoice Group. This is what's charged to the client (fees, handling charges, overhead).

### Q: What's the difference between Accounted Net and Net Payroll?
**A**: 
- **Net Payroll** = What you pay employees
- **Accounted Net** = What you charge the client (fees)
- Rebates are calculated on **Accounted Net** (the fees)

### Q: Can I have more rebate invoices than SL invoices?
**A**: NO - this would be a critical error. Every rebate invoice MUST exist in SL Sheet. If you see this, investigate immediately.

### Q: What's an acceptable rebate percentage?
**A**: Typically 0.5% to 5% of Accounted Net, depending on client agreements. If you see 10% or 0.1%, investigate.

---

## Support

For issues or questions:
1. Review this guide thoroughly
2. Check `COMPARISON-ANALYSIS-GUIDE.md` for additional details
3. Contact: Finance Team (business questions) or IT/Database Team (technical issues)

---

**Document Version**: 1.0  
**Last Updated**: April 8, 2026  
**Status**: Active - Use for all quarterly rebate reconciliations

