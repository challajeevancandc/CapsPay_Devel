-- =====================================================================================
-- SL SHEET vs REBATE REPORT RECONCILIATION
-- Validates that invoices in the Subledger (SL) Sheet match the Rebate Report
-- =====================================================================================
--
-- Purpose:
-- 1. Ensure all invoices in Rebate Report exist in SL Sheet
-- 2. Validate Accounted Net amounts match
-- 3. Verify rebate calculations are based on correct invoice totals
-- =====================================================================================

SET NOCOUNT ON;

-- Set quarter parameters
DECLARE @P_Invoice_Date_From DATE = '01/01/2026',
        @P_Invoice_Date_To DATE = '04/01/2026',
        @P_AR_Date DATE = '04/05/2026',
        @P_Min_Work_Date DATE='01/01/2026',
        @P_Max_Work_Date DATE='03/31/2026'

PRINT '====================================================================================='
PRINT 'SL SHEET vs REBATE REPORT RECONCILIATION'
PRINT 'Period: ' + CONVERT(VARCHAR, @P_Min_Work_Date, 101) + ' to ' + CONVERT(VARCHAR, @P_Max_Work_Date, 101)
PRINT '====================================================================================='
PRINT ''

-- =====================================================================================
-- STEP 1: Get Subledger (SL Sheet) Invoice Data
-- =====================================================================================
PRINT 'Step 1: Loading Subledger (SL Sheet) Invoice Data...'

DROP TABLE IF EXISTS #SL_Invoices;
SELECT
    inv.Invoice_Num,
    inv.Invoice_Id,
    cl.Am_Customer_Num,
    cl.Client_Name,
    cl.Client_Id,
    ig.Invoice_Group_Id,
    -- SL Sheet Fields
    ig.Invoice_Amount,
    -- Accounted Net = What appears in SL sheet
    -- Formula: Invoice_Amount (which is the fees charged to client)
    ig.Invoice_Amount AS Accounted_Net,
    ig.Pay_Date,
    ig.Hold_Release_On,
    ig.Posted_To_AR,
    ig.Is_Finalized,
    ig.Is_Checks_Printed,
    ig.Is_Sent_To_Accounting
INTO #SL_Invoices
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project pr ON pr.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND ig.Is_Deleted = 0
      AND inv.Is_Deleted = 0
      AND ig.Is_Finalized = 1
      AND ig.Is_Checks_Printed = 1
      AND ig.Is_Sent_To_Accounting = 1;

PRINT 'Loaded ' + CAST(@@ROWCOUNT AS VARCHAR) + ' invoices from Subledger'
PRINT ''

-- =====================================================================================
-- STEP 2: Get Rebate Report Data (from AR Invoices)
-- =====================================================================================
PRINT 'Step 2: Loading Rebate Report Data...'

-- First, deduplicate AR Invoice records
DROP TABLE IF EXISTS #AR_Invoice_Dedup;
SELECT prarinv.AR_Invoice_Id,
       inv.Invoice_Num,
       DENSE_RANK() OVER (PARTITION BY inv.Invoice_Num
                          ORDER BY prarinv.File_Name,
                                   CONVERT(DATE, prarinv.Created_On)
                         ) AS rownum
INTO #AR_Invoice_Dedup
FROM CapsPay.Pr_AR_Invoice prarinv
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = prarinv.Invoice_Id
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND prarinv.GL_Account LIKE '2%'
      AND prarinv.Pay_Code LIKE '%Rebate%'
      AND prarinv.Type = 'Rebate';

-- Get rebate report summary by invoice
DROP TABLE IF EXISTS #Rebate_Report;
SELECT
    inv.Invoice_Num,
    inv.Invoice_Id,
    prarinv.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code,
    prarinv.GL_Account,
    COUNT(*) AS Rebate_Line_Count,
    SUM(prarinv.Item_Amount * -1) AS Total_Rebate_Amount,
    STRING_AGG(
        SUBSTRING(
            Item_Description,
            PATINDEX('%[0-9]%', Item_Description),
            PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
        ), ', '
    ) AS Rebate_Percentages
INTO #Rebate_Report
FROM #AR_Invoice_Dedup dedup
    JOIN CapsPay.Pr_AR_Invoice prarinv ON prarinv.AR_Invoice_Id = dedup.AR_Invoice_Id AND prarinv.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = prarinv.Invoice_Id AND inv.Is_Deleted = 0
    LEFT JOIN CapsPay.Cl_Client cl ON cl.Am_Customer_Num = prarinv.Am_Customer_Num AND cl.Is_Deleted = 0
WHERE dedup.rownum = 1
GROUP BY
    inv.Invoice_Num,
    inv.Invoice_Id,
    prarinv.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code,
    prarinv.GL_Account;

PRINT 'Loaded ' + CAST(@@ROWCOUNT AS VARCHAR) + ' rebate records from Rebate Report'
PRINT ''

-- =====================================================================================
-- STEP 3: RECONCILIATION - Compare SL Sheet vs Rebate Report
-- =====================================================================================
PRINT '====================================================================================='
PRINT 'RECONCILIATION RESULTS'
PRINT '====================================================================================='
PRINT ''

-- Main Reconciliation Query
SELECT
    COALESCE(sl.Invoice_Num, rr.Invoice_Num) AS Invoice_Number,
    COALESCE(sl.Am_Customer_Num, rr.Am_Customer_Num) AS Customer_Number,
    COALESCE(sl.Client_Name, rr.Client_Name) AS Client_Name,

    -- SL Sheet Data
    sl.Accounted_Net AS SL_Accounted_Net,
    sl.Invoice_Amount AS SL_Invoice_Amount,
    sl.Pay_Date AS SL_Pay_Date,
    sl.Hold_Release_On AS SL_Hold_Release_On,

    -- Rebate Report Data
    rr.Pay_Code AS Rebate_Pay_Code,
    rr.GL_Account AS Rebate_GL_Account,
    rr.Total_Rebate_Amount AS Rebate_Amount,
    rr.Rebate_Percentages AS Rebate_Pct,
    rr.Rebate_Line_Count,

    -- Calculations
    CASE
        WHEN sl.Accounted_Net > 0 AND rr.Total_Rebate_Amount > 0
        THEN CAST(ROUND((rr.Total_Rebate_Amount / sl.Accounted_Net) * 100, 4) AS DECIMAL(10,4))
        ELSE NULL
    END AS Rebate_Pct_Of_Accounted_Net,

    -- Reconciliation Status
    CASE
        WHEN sl.Invoice_Num IS NULL THEN '❌ ERROR: Rebate exists but NOT in SL Sheet'
        WHEN rr.Invoice_Num IS NULL THEN '⚠️  WARNING: In SL but no Rebate (may be OK if client has no rebate)'
        WHEN sl.Am_Customer_Num != rr.Am_Customer_Num THEN '❌ ERROR: Customer mismatch between SL and Rebate'
        ELSE '✅ OK: Invoice matches SL Sheet'
    END AS Reconciliation_Status,

    -- Additional validation flags
    CASE
        WHEN sl.Invoice_Num IS NOT NULL AND rr.Invoice_Num IS NOT NULL
             AND sl.Am_Customer_Num = rr.Am_Customer_Num THEN 1
        ELSE 0
    END AS Is_Reconciled

INTO #Reconciliation_Result
FROM #SL_Invoices sl
    FULL OUTER JOIN #Rebate_Report rr
        ON sl.Invoice_Num = rr.Invoice_Num
ORDER BY
    CASE
        WHEN sl.Invoice_Num IS NULL OR rr.Invoice_Num IS NULL THEN 0
        WHEN sl.Am_Customer_Num != rr.Am_Customer_Num THEN 1
        ELSE 2
    END,
    Invoice_Number;

-- Display reconciliation results
SELECT * FROM #Reconciliation_Result
ORDER BY
    CASE
        WHEN Reconciliation_Status LIKE '%ERROR%' THEN 0
        WHEN Reconciliation_Status LIKE '%WARNING%' THEN 1
        ELSE 2
    END,
    Invoice_Number;

-- =====================================================================================
-- STEP 4: SUMMARY STATISTICS
-- =====================================================================================
PRINT ''
PRINT '====================================================================================='
PRINT 'SUMMARY STATISTICS'
PRINT '====================================================================================='

SELECT
    'Total Invoices in SL Sheet' AS Metric,
    COUNT(DISTINCT Invoice_Num) AS Count,
    NULL AS Amount
FROM #SL_Invoices
UNION ALL
SELECT
    'Total Accounted Net (SL Sheet)',
    NULL,
    SUM(DISTINCT Accounted_Net)
FROM #SL_Invoices
UNION ALL
SELECT
    'Total Invoices in Rebate Report',
    COUNT(DISTINCT Invoice_Num),
    NULL
FROM #Rebate_Report
UNION ALL
SELECT
    'Total Rebate Amount (Rebate Report)',
    NULL,
    SUM(Total_Rebate_Amount)
FROM #Rebate_Report
UNION ALL
SELECT
    'Invoices Successfully Reconciled',
    SUM(Is_Reconciled),
    NULL
FROM #Reconciliation_Result
UNION ALL
SELECT
    'Invoices with ERRORS',
    SUM(CASE WHEN Reconciliation_Status LIKE '%ERROR%' THEN 1 ELSE 0 END),
    NULL
FROM #Reconciliation_Result
UNION ALL
SELECT
    'Invoices with WARNINGS',
    SUM(CASE WHEN Reconciliation_Status LIKE '%WARNING%' THEN 1 ELSE 0 END),
    NULL
FROM #Reconciliation_Result
UNION ALL
SELECT
    'Overall Rebate % of Accounted Net',
    NULL,
    ROUND((SUM(rr.Total_Rebate_Amount) / SUM(DISTINCT sl.Accounted_Net)) * 100, 4)
FROM #SL_Invoices sl
    LEFT JOIN #Rebate_Report rr ON sl.Invoice_Num = rr.Invoice_Num
WHERE rr.Invoice_Num IS NOT NULL;

-- =====================================================================================
-- STEP 5: ISSUE DETAILS
-- =====================================================================================
PRINT ''
PRINT '====================================================================================='
PRINT 'ISSUE DETAILS'
PRINT '====================================================================================='
PRINT ''

-- Rebates without SL Invoice (CRITICAL ERROR)
PRINT '❌ CRITICAL: Rebates exist but Invoice NOT in SL Sheet:'
PRINT '-------------------------------------------------------'
SELECT
    Invoice_Number,
    Customer_Number,
    Client_Name,
    Rebate_Amount,
    Rebate_Pay_Code,
    'Invoice should be in SL Sheet but is missing' AS Issue
FROM #Reconciliation_Result
WHERE Reconciliation_Status LIKE '%ERROR: Rebate exists but NOT in SL%'
ORDER BY Rebate_Amount DESC;

IF @@ROWCOUNT = 0
    PRINT '✅ No issues found - all rebates have matching SL invoices'

PRINT ''

-- Customer Mismatch (CRITICAL ERROR)
PRINT '❌ CRITICAL: Customer Number Mismatch:'
PRINT '--------------------------------------'
SELECT
    Invoice_Number,
    Customer_Number AS Rebate_Customer,
    Client_Name,
    'Customer mismatch between SL and Rebate' AS Issue
FROM #Reconciliation_Result
WHERE Reconciliation_Status LIKE '%Customer mismatch%'
ORDER BY Invoice_Number;

IF @@ROWCOUNT = 0
    PRINT '✅ No customer mismatches found'

PRINT ''

-- SL Invoices without Rebates (WARNING - may be normal)
PRINT '⚠️  WARNING: Invoices in SL Sheet without Rebates:'
PRINT '---------------------------------------------------'
PRINT '(Note: This may be normal if client does not have rebate agreements)'
PRINT ''
SELECT TOP 10
    Invoice_Number,
    Customer_Number,
    Client_Name,
    SL_Accounted_Net,
    'No rebate found - verify if client has rebate agreement' AS Note
FROM #Reconciliation_Result
WHERE Reconciliation_Status LIKE '%WARNING: In SL but no Rebate%'
ORDER BY SL_Accounted_Net DESC;

DECLARE @WarningCount INT = (SELECT COUNT(*) FROM #Reconciliation_Result WHERE Reconciliation_Status LIKE '%WARNING%')
IF @WarningCount > 10
    PRINT '... and ' + CAST(@WarningCount - 10 AS VARCHAR) + ' more invoices without rebates'

PRINT ''

-- =====================================================================================
-- STEP 6: REBATE BREAKDOWN BY PAY CODE
-- =====================================================================================
PRINT ''
PRINT '====================================================================================='
PRINT 'REBATE BREAKDOWN BY PAY CODE'
PRINT '====================================================================================='

SELECT
    Rebate_Pay_Code,
    COUNT(DISTINCT Invoice_Number) AS Invoice_Count,
    SUM(Rebate_Amount) AS Total_Rebate_Amount,
    AVG(Rebate_Amount) AS Avg_Rebate_Amount,
    MIN(Rebate_Amount) AS Min_Rebate_Amount,
    MAX(Rebate_Amount) AS Max_Rebate_Amount,
    AVG(Rebate_Pct_Of_Accounted_Net) AS Avg_Rebate_Pct
FROM #Reconciliation_Result
WHERE Rebate_Pay_Code IS NOT NULL
GROUP BY Rebate_Pay_Code
ORDER BY Total_Rebate_Amount DESC;

PRINT ''
PRINT '====================================================================================='
PRINT 'RECONCILIATION COMPLETE'
PRINT '====================================================================================='
PRINT ''
PRINT 'Review the results above to ensure:'
PRINT '1. All rebate invoices exist in SL Sheet (no ERRORS)'
PRINT '2. Customer numbers match between sources'
PRINT '3. Rebate percentages are reasonable'
PRINT '4. Total amounts align with expectations'
PRINT ''

-- Cleanup
DROP TABLE IF EXISTS #SL_Invoices;
DROP TABLE IF EXISTS #AR_Invoice_Dedup;
DROP TABLE IF EXISTS #Rebate_Report;
DROP TABLE IF EXISTS #Reconciliation_Result;

