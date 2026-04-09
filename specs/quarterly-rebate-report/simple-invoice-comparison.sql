-- =====================================================================================
-- SIMPLIFIED INVOICE COMPARISON - Quarterly Rebate Report
-- Quick comparison of rebate amounts by invoice
-- =====================================================================================

-- Set quarter parameters
DECLARE @P_Invoice_Date_From DATE = '01/01/2026',
        @P_Invoice_Date_To DATE = '04/01/2026'

-- Get actual rebate amounts from AR (using CPY-4071 query logic)
-- Using temp tables instead of CTEs to allow reuse in multiple queries
DROP TABLE IF EXISTS #AR_Rebates;
SELECT
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code,
    SUM(prarinv.Item_Amount * -1) AS Actual_Rebate_Amount,
    COUNT(*) AS Line_Count,
    STRING_AGG(
        SUBSTRING(
            Item_Description,
            PATINDEX('%[0-9]%', Item_Description),
            PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
        ), ', '
    ) AS Rebate_Rates
INTO #AR_Rebates
FROM CapsPay.Pr_AR_Invoice prarinv
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = prarinv.Invoice_Id
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    LEFT JOIN CapsPay.Cl_Client cl ON cl.Am_Customer_Num = prarinv.Am_Customer_Num
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND prarinv.GL_Account LIKE '2%'
      AND prarinv.Pay_Code LIKE '%Rebate%'
      AND prarinv.Type = 'Rebate'
GROUP BY
    inv.Invoice_Num,
    cl.Am_Customer_Num,
    cl.Client_Name,
    prarinv.Pay_Code;

-- Get invoice totals from subledger (SL Sheet data)
-- Accounted Net = Net Payroll + Fees charged to client
DROP TABLE IF EXISTS #Invoice_Totals;
SELECT
    inv.Invoice_Num,
    inv.Invoice_Id,
    cl.Am_Customer_Num,
    cl.Client_Name,
    ig.Invoice_Amount,
    ig.Pay_Date,
    ig.Hold_Release_On,
    ig.Posted_To_AR,
    -- Accounted Net = What appears in SL sheet (Invoice_Amount = fees charged to client)
    ig.Invoice_Amount AS Accounted_Net
INTO #Invoice_Totals
FROM CapsPay.Pr_Invoice inv
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project pr ON pr.Project_Id = pb.Project_Id AND pr.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id AND cl.Is_Deleted = 0
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      AND ig.Is_Deleted = 0
      AND inv.Is_Deleted = 0
      AND ig.Is_Finalized = 1
      AND ig.Is_Checks_Printed = 1
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY
    inv.Invoice_Num,
    inv.Invoice_Id,
    cl.Am_Customer_Num,
    cl.Client_Name,
    ig.Invoice_Amount,
    ig.Pay_Date,
    ig.Hold_Release_On,
    ig.Posted_To_AR;

-- Compare side by side
SELECT
    COALESCE(ar.Invoice_Num, it.Invoice_Num) AS Invoice_Number,
    COALESCE(ar.Am_Customer_Num, it.Am_Customer_Num) AS Customer_Number,
    COALESCE(ar.Client_Name, it.Client_Name) AS Client_Name,
    it.Invoice_Amount AS SL_Invoice_Amount,
    it.Accounted_Net AS SL_Accounted_Net,
    it.Pay_Date,
    it.Hold_Release_On,
    ar.Pay_Code,
    ar.Rebate_Rates,
    ar.Line_Count,
    ar.Actual_Rebate_Amount AS Rebate_Report_Amount,
    -- Comparison flags
    CASE
        WHEN ar.Invoice_Num IS NULL THEN 'MISSING: No AR Rebate Record'
        WHEN it.Invoice_Num IS NULL THEN 'WARNING: AR Rebate but Invoice Not Found in SL'
        ELSE 'OK: Has AR Rebate'
    END AS Status,
    -- Show rebate as % of invoice
    CASE
        WHEN it.Invoice_Amount > 0 AND ar.Actual_Rebate_Amount > 0
        THEN CAST(ROUND((ar.Actual_Rebate_Amount / it.Invoice_Amount) * 100, 4) AS DECIMAL(10,4))
        ELSE NULL
    END AS Rebate_Pct_Of_Invoice,
    -- Show rebate as % of Accounted Net
    CASE
        WHEN it.Accounted_Net > 0 AND ar.Actual_Rebate_Amount > 0
        THEN CAST(ROUND((ar.Actual_Rebate_Amount / it.Accounted_Net) * 100, 4) AS DECIMAL(10,4))
        ELSE NULL
    END AS Rebate_Pct_Of_Accounted_Net
FROM #AR_Rebates ar
    FULL OUTER JOIN #Invoice_Totals it
        ON ar.Invoice_Num = it.Invoice_Num
        AND ar.Am_Customer_Num = it.Am_Customer_Num
ORDER BY
    CASE
        WHEN ar.Invoice_Num IS NULL OR it.Invoice_Num IS NULL THEN 0
        ELSE 1
    END,
    Invoice_Number;

-- Summary statistics
SELECT
    'Total Invoices with Rebates' AS Metric,
    COUNT(*) AS Value
FROM #AR_Rebates
UNION ALL
SELECT
    'Total Rebate Amount',
    SUM(Actual_Rebate_Amount)
FROM #AR_Rebates
UNION ALL
SELECT
    'HF Rebate Count',
    COUNT(*)
FROM #AR_Rebates
WHERE Pay_Code = 'HF Rebate'
UNION ALL
SELECT
    'HF Rebate Total',
    SUM(Actual_Rebate_Amount)
FROM #AR_Rebates
WHERE Pay_Code = 'HF Rebate'
UNION ALL
SELECT
    'WC Rebate Count',
    COUNT(*)
FROM #AR_Rebates
WHERE Pay_Code = 'WC Rebate'
UNION ALL
SELECT
    'WC Rebate Total',
    SUM(Actual_Rebate_Amount)
FROM #AR_Rebates
WHERE Pay_Code = 'WC Rebate';

-- Cleanup
DROP TABLE IF EXISTS #AR_Rebates;
DROP TABLE IF EXISTS #Invoice_Totals;

