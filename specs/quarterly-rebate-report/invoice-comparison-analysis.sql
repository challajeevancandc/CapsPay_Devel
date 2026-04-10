-- =====================================================================================
-- Invoice Comparison Analysis for Quarterly Rebate Report
-- Compares results by invoice from different sources to identify discrepancies
--
-- Purpose: Compare rebate data by invoice to validate:
-- 1. Invoice amounts match across sources
-- 2. Rebate calculations are consistent
-- 3. No missing or duplicate invoices
-- =====================================================================================

DECLARE @P_Invoice_Date_From DATE = '01/01/2026',
        @P_Invoice_Date_To DATE = '04/01/2026',
        @P_AR_Date DATE = '04/05/2026',
        @P_Min_Work_Date DATE='01/01/2026',
        @P_Max_Work_Date DATE='03/31/2026'

-- =====================================================================================
-- STEP 1: Get AR Invoice Data (from CPY-4071 query logic)
-- =====================================================================================
DROP TABLE IF EXISTS #AR_Invoice_Id;
SELECT prarinv.AR_Invoice_Id,
       inv.Invoice_Num,
       inv.Invoice_Id,
       DENSE_RANK() OVER (PARTITION BY inv.Invoice_Num
                          ORDER BY prarinv.File_Name,
                                   CONVERT(DATE, prarinv.Created_On)
                         ) AS rownum
INTO #AR_Invoice_Id
FROM CapsPay.Pr_AR_Invoice prarinv
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = prarinv.Invoice_Id
        AND inv.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
        AND ig.Is_Deleted = 0
    LEFT JOIN CapsPay.Aa_Tca_Hierarchy tca
        ON tca.cc_prodco = prarinv.CC_ProdCo
WHERE ig.Pay_Date >= @P_Invoice_Date_From
      AND ig.Pay_Date < @P_Invoice_Date_To
      AND prarinv.GL_Account LIKE '2%'
      AND prarinv.Pay_Code LIKE '%Rebate%'
      AND prarinv.Is_Deleted = 0;

-- =====================================================================================
-- STEP 2: Get Rebate Summary by Invoice from AR Source (IT Query)
-- =====================================================================================
DROP TABLE IF EXISTS #IT_Rebate_Summary;
SELECT
    inv.Invoice_Id,
    inv.Invoice_Num,
    prarinv.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code,
    prarinv.Type,
    COUNT(*) AS Line_Count,
    SUM(prarinv.Item_Amount*-1) AS Total_Rebate_Amount,
    STRING_AGG(prarinv.GL_Account, ', ') AS GL_Accounts,
    STRING_AGG(
        SUBSTRING(
            Item_Description,
            PATINDEX('%[0-9]%', Item_Description),
            PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
        ), ', '
    ) AS Rebate_Percentages
INTO #IT_Rebate_Summary
FROM #AR_Invoice_Id ar
    JOIN CapsPay.Pr_AR_Invoice prarinv
        ON prarinv.AR_Invoice_Id = ar.AR_Invoice_Id
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = prarinv.Invoice_Id
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    LEFT JOIN CapsPay.Cl_Client cl
        ON cl.Am_Customer_Num = prarinv.Am_Customer_Num
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND prarinv.Type = 'Rebate'
      AND ar.rownum = 1
GROUP BY
    inv.Invoice_Id,
    inv.Invoice_Num,
    prarinv.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code,
    prarinv.Type;

-- =====================================================================================
-- STEP 3: Get Invoice Summary from Invoice Group (Subledger)
-- =====================================================================================
DROP TABLE IF EXISTS #Subledger_Invoice_Summary;
SELECT
    inv.Invoice_Id,
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name,
    ig.Pay_Date,
    ig.Hold_Release_On,
    ig.Posted_To_AR,
    ig.Invoice_Amount,
    COUNT(DISTINCT pb.Batch_Id) AS Batch_Count
INTO #Subledger_Invoice_Summary
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    JOIN CapsPay.Pa_Batch pb
        ON pb.Invoice_Id = inv.Invoice_Id
        AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project pr
        ON pr.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = pr.Client_Id
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND ig.Is_Deleted = 0
      AND inv.Is_Deleted = 0
      AND ig.Is_Finalized = 1
      AND ig.Is_Checks_Printed = 1
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY
    inv.Invoice_Id,
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name,
    ig.Pay_Date,
    ig.Hold_Release_On,
    ig.Posted_To_AR,
    ig.Invoice_Amount;

-- =====================================================================================
-- STEP 4: Get Expected Rebate from HF Rebate Rate Report Logic
-- =====================================================================================
DROP TABLE IF EXISTS #Expected_Rebate;
SELECT
    inv.Invoice_Id,
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name,
    SUM(hf.Applicable_wages) AS Total_Applicable_Wages,
    SUM(hf.handling_fees) AS Total_Handling_Fees,
    AVG(ISNULL(hf.Rebate_Rate, 0)) AS Avg_Rebate_Rate,
    SUM(ISNULL((hf.Applicable_wages * ISNULL(hf.Rebate_Rate, 0)) / 100, 0)) AS Expected_Rebate_Amount
INTO #Expected_Rebate
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pa_Batch pb
        ON pb.Invoice_Id = inv.Invoice_Id
        AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project pr
        ON pr.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = pr.Client_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = pb.Batch_Id
        AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Billing_Fee fee
        ON fee.Timecard_Header_Id = tch.Timecard_Header_Id
        AND fee.Is_Deleted = 0
    JOIN CapsPay.Cf_Fee_Type ft
        ON ft.Fee_Type_Id = fee.Fee_Type_Id
    JOIN CapsPay.Cc_Overhead_Type ot
        ON ft.Overhead_Type_Id = ot.Overhead_Type_Id
        AND ot.overhead_type = 'HAND'
    LEFT JOIN CapsPay.Cl_Client_Fee clfee
        ON clfee.Fee_Type_Id = ft.Fee_Type_Id
        AND clfee.Client_Id = cl.Client_Id
        AND clfee.Is_Deleted = 0
    JOIN #Subledger_Invoice_Summary sub
        ON sub.Invoice_Id = inv.Invoice_Id
WHERE inv.Is_Deleted = 0
GROUP BY
    inv.Invoice_Id,
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name;

-- =====================================================================================
-- STEP 5: Compare Results by Invoice
-- =====================================================================================
PRINT '============================================================================='
PRINT 'INVOICE COMPARISON ANALYSIS - QUARTERLY REBATE REPORT'
PRINT 'Period: ' + CONVERT(VARCHAR, @P_Min_Work_Date, 101) + ' to ' + CONVERT(VARCHAR, @P_Max_Work_Date, 101)
PRINT '============================================================================='
PRINT ''

-- Summary Counts
PRINT 'SUMMARY COUNTS:'
PRINT '---------------'
SELECT
    'AR Invoice Records (Deduplicated)' AS Source,
    COUNT(DISTINCT Invoice_Num) AS Invoice_Count
FROM #IT_Rebate_Summary
UNION ALL
SELECT
    'Subledger Invoice Records' AS Source,
    COUNT(DISTINCT Invoice_Num) AS Invoice_Count
FROM #Subledger_Invoice_Summary
UNION ALL
SELECT
    'Expected Rebate Records' AS Source,
    COUNT(DISTINCT Invoice_Num) AS Invoice_Count
FROM #Expected_Rebate;

PRINT ''
PRINT '============================================================================='
PRINT 'DETAILED COMPARISON BY INVOICE'
PRINT '============================================================================='

-- Main Comparison Query
SELECT
    COALESCE(it.Invoice_Num, sub.Invoice_Num, exp.Invoice_Num) AS Invoice_Number,
    COALESCE(it.Am_Customer_Num, sub.Am_Customer_Num, exp.Am_Customer_Num) AS Customer_Num,
    COALESCE(it.Client_Name, sub.Client_Name, exp.Client_Name) AS Client_Name,

    -- Date Information
    sub.Pay_Date,
    sub.Hold_Release_On,
    sub.Posted_To_AR,

    -- Rebate Information from AR (IT Query)
    it.Pay_Code,
    it.Line_Count AS AR_Line_Count,
    it.Total_Rebate_Amount AS AR_Rebate_Amount,
    it.Rebate_Percentages AS AR_Rebate_Pct,
    it.GL_Accounts AS AR_GL_Accounts,

    -- Invoice Information from Subledger
    sub.Invoice_Amount AS Subledger_Invoice_Amount,
    sub.Batch_Count AS Subledger_Batch_Count,

    -- Expected Rebate from HF Calculation
    exp.Total_Applicable_Wages,
    exp.Total_Handling_Fees,
    exp.Avg_Rebate_Rate,
    exp.Expected_Rebate_Amount,

    -- Variance Analysis
    CASE
        WHEN it.Total_Rebate_Amount IS NULL THEN 'Missing in AR'
        WHEN exp.Expected_Rebate_Amount IS NULL THEN 'Missing Expected Calculation'
        WHEN ABS(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount) > 0.01
            THEN 'Amount Variance: ' + CAST(ROUND(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount, 2) AS VARCHAR(20))
        ELSE 'Match'
    END AS Status,

    ABS(ISNULL(it.Total_Rebate_Amount, 0) - ISNULL(exp.Expected_Rebate_Amount, 0)) AS Variance_Amount,

    CASE
        WHEN ISNULL(exp.Expected_Rebate_Amount, 0) = 0 THEN NULL
        ELSE ROUND(((ISNULL(it.Total_Rebate_Amount, 0) - ISNULL(exp.Expected_Rebate_Amount, 0))
                    / exp.Expected_Rebate_Amount * 100), 2)
    END AS Variance_Pct

FROM #IT_Rebate_Summary it
    FULL OUTER JOIN #Subledger_Invoice_Summary sub
        ON it.Invoice_Num = sub.Invoice_Num
    FULL OUTER JOIN #Expected_Rebate exp
        ON COALESCE(it.Invoice_Num, sub.Invoice_Num) = exp.Invoice_Num
ORDER BY
    CASE
        WHEN it.Total_Rebate_Amount IS NULL OR exp.Expected_Rebate_Amount IS NULL THEN 0
        WHEN ABS(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount) > 0.01 THEN 1
        ELSE 2
    END,
    Variance_Amount DESC,
    Invoice_Number;

-- =====================================================================================
-- STEP 6: Identify Issues
-- =====================================================================================
PRINT ''
PRINT '============================================================================='
PRINT 'ISSUE SUMMARY'
PRINT '============================================================================='

-- Missing in AR Invoice
PRINT ''
PRINT 'Invoices in Subledger but Missing in AR:'
PRINT '-----------------------------------------'
SELECT
    sub.Invoice_Num,
    sub.Am_Customer_Num,
    sub.Client_Name,
    sub.Invoice_Amount,
    sub.Hold_Release_On
FROM #Subledger_Invoice_Summary sub
    LEFT JOIN #IT_Rebate_Summary it
        ON sub.Invoice_Num = it.Invoice_Num
WHERE it.Invoice_Num IS NULL
ORDER BY sub.Invoice_Num;

-- Missing Expected Rebate Calculation
PRINT ''
PRINT 'Invoices in AR but Missing Expected Rebate Calculation:'
PRINT '--------------------------------------------------------'
SELECT
    it.Invoice_Num,
    it.Am_Customer_Num,
    it.Client_Name,
    it.Pay_Code,
    it.Total_Rebate_Amount
FROM #IT_Rebate_Summary it
    LEFT JOIN #Expected_Rebate exp
        ON it.Invoice_Num = exp.Invoice_Num
WHERE exp.Invoice_Num IS NULL
ORDER BY it.Invoice_Num;

-- Amount Variances
PRINT ''
PRINT 'Invoices with Rebate Amount Variances (> $0.01):'
PRINT '--------------------------------------------------'
SELECT
    it.Invoice_Num,
    it.Am_Customer_Num,
    it.Client_Name,
    it.Pay_Code,
    it.Total_Rebate_Amount AS AR_Amount,
    exp.Expected_Rebate_Amount AS Expected_Amount,
    ROUND(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount, 2) AS Variance,
    ROUND(((it.Total_Rebate_Amount - exp.Expected_Rebate_Amount) / exp.Expected_Rebate_Amount * 100), 2) AS Variance_Pct
FROM #IT_Rebate_Summary it
    JOIN #Expected_Rebate exp
        ON it.Invoice_Num = exp.Invoice_Num
WHERE ABS(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount) > 0.01
ORDER BY ABS(it.Total_Rebate_Amount - exp.Expected_Rebate_Amount) DESC;

-- =====================================================================================
-- STEP 7: Duplicate Invoice Check
-- =====================================================================================
PRINT ''
PRINT '============================================================================='
PRINT 'DUPLICATE INVOICE CHECK'
PRINT '============================================================================='

-- Check for duplicate AR Invoice records before deduplication
SELECT
    inv.Invoice_Num,
    COUNT(*) AS AR_Record_Count,
    STRING_AGG(CAST(prarinv.AR_Invoice_Id AS VARCHAR), ', ') AS AR_Invoice_Ids,
    STRING_AGG(prarinv.File_Name, ', ') AS File_Names
FROM CapsPay.Pr_AR_Invoice prarinv
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = prarinv.Invoice_Id
        AND inv.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND prarinv.GL_Account LIKE '2%'
      AND prarinv.Pay_Code LIKE '%Rebate%'
      AND prarinv.Type = 'Rebate'
      AND prarinv.Is_Deleted = 0
GROUP BY inv.Invoice_Num
HAVING COUNT(*) > 1
ORDER BY COUNT(*) DESC;

-- =====================================================================================
-- STEP 8: Pay Code Breakdown
-- =====================================================================================
PRINT ''
PRINT '============================================================================='
PRINT 'REBATE BREAKDOWN BY PAY CODE'
PRINT '============================================================================='

SELECT
    Pay_Code,
    COUNT(DISTINCT Invoice_Num) AS Invoice_Count,
    COUNT(*) AS Line_Count,
    SUM(Total_Rebate_Amount) AS Total_Amount,
    AVG(Total_Rebate_Amount) AS Avg_Amount,
    MIN(Total_Rebate_Amount) AS Min_Amount,
    MAX(Total_Rebate_Amount) AS Max_Amount
FROM #IT_Rebate_Summary
GROUP BY Pay_Code
ORDER BY Total_Amount DESC;

PRINT ''
PRINT '============================================================================='
PRINT 'Analysis Complete'
PRINT '============================================================================='

-- Cleanup
DROP TABLE IF EXISTS #AR_Invoice_Id;
DROP TABLE IF EXISTS #IT_Rebate_Summary;
DROP TABLE IF EXISTS #Subledger_Invoice_Summary;
DROP TABLE IF EXISTS #Expected_Rebate;

