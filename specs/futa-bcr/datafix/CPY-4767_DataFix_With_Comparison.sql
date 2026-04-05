-- =====================================================================
-- CPY-4767: FUTA BCR Cost Records Data Fix with Comparison
-- =====================================================================
-- Purpose: Insert missing cost records for Supplemental BCR tax
--          with full before/after analysis
-- Tax Type: 13341 (Supplemental BCR)
-- States: CA, CT, NY
-- Years: 2025, 2026
-- EORs: CAPS (1), PAI (3)
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @TaxTypeId INT = 13341;
DECLARE @WageLimit DECIMAL(18,2) = 7000.00;
DECLARE @UpdatedBy INT = 10347;

PRINT '╔═══════════════════════════════════════════════════════════════╗';
PRINT '║  CPY-4767: FUTA BCR Cost Records Data Fix                    ║';
PRINT '║  Date: ' + CONVERT(VARCHAR(20), GETDATE(), 120) + '                                        ║';
PRINT '╚═══════════════════════════════════════════════════════════════╝';
PRINT '';

-- =====================================================================
-- PHASE 1: READ EXISTING DATA
-- =====================================================================

PRINT '═══════════════════════════════════════════════════════════════';
PRINT 'PHASE 1: READING EXISTING DATA';
PRINT '═══════════════════════════════════════════════════════════════';
PRINT '';

-- 1.1: Count existing billing records
PRINT '--- 1.1: Existing Billing Records ---';
SELECT
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    btax.Work_State AS State,
    COUNT(*) AS Billing_Record_Count,
    SUM(btax.Amount_Billed_On) AS Total_Amount_Billed_On,
    SUM(btax.Amount) AS Total_Billing_Tax
INTO #ExistingBilling
FROM CapsPay.Tc_Timecard_Billing_Tax btax
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE btax.Is_Deleted = 0
  AND btax.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND btax.Work_State IN ('CA', 'CT', 'NY')
GROUP BY ig.Eor_Id, ps.Pay_Year, btax.Work_State
ORDER BY ig.Eor_Id, ps.Pay_Year, btax.Work_State;

SELECT * FROM #ExistingBilling;
PRINT '';

-- 1.2: Count existing cost records
PRINT '--- 1.2: Existing Cost Records ---';
SELECT
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    cost.State,
    COUNT(*) AS Cost_Record_Count,
    SUM(cost.Amount_Calculated_On) AS Total_Amount_Calculated_On,
    SUM(cost.Amount) AS Total_Cost_Tax
INTO #ExistingCost
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE cost.Is_Deleted = 0
  AND cost.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND cost.State IN ('CA', 'CT', 'NY')
GROUP BY ig.Eor_Id, ps.Pay_Year, cost.State
ORDER BY ig.Eor_Id, ps.Pay_Year, cost.State;

SELECT * FROM #ExistingCost;
PRINT '';

-- =====================================================================
-- PHASE 2: COMPARISON ANALYSIS
-- =====================================================================

PRINT '═══════════════════════════════════════════════════════════════';
PRINT 'PHASE 2: BILLING vs COST COMPARISON';
PRINT '═══════════════════════════════════════════════════════════════';
PRINT '';

PRINT '--- 2.1: Record Count Comparison ---';
SELECT
    COALESCE(b.Eor_Id, c.Eor_Id) AS Eor_Id,
    COALESCE(b.EOR_Name, c.EOR_Name) AS EOR_Name,
    COALESCE(b.Pay_Year, c.Pay_Year) AS Pay_Year,
    COALESCE(b.State, c.State) AS State,
    ISNULL(b.Billing_Record_Count, 0) AS Billing_Records,
    ISNULL(c.Cost_Record_Count, 0) AS Cost_Records,
    ISNULL(b.Billing_Record_Count, 0) - ISNULL(c.Cost_Record_Count, 0) AS Missing_Cost_Records,
    CASE
        WHEN ISNULL(b.Billing_Record_Count, 0) = ISNULL(c.Cost_Record_Count, 0) THEN '✅ Match'
        WHEN ISNULL(c.Cost_Record_Count, 0) = 0 THEN '❌ No Cost Records'
        ELSE '⚠️ Partial Cost Records'
    END AS Status
INTO #ComparisonSummary
FROM #ExistingBilling b
    FULL OUTER JOIN #ExistingCost c
        ON b.Eor_Id = c.Eor_Id
        AND b.Pay_Year = c.Pay_Year
        AND b.State = c.State
ORDER BY Eor_Id, Pay_Year, State;

SELECT * FROM #ComparisonSummary;
PRINT '';

-- 2.2: Identify missing cost records (detail level)
PRINT '--- 2.2: Missing Cost Records (Detail) ---';
SELECT
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    btax.Work_State AS State,
    ps.Eor_Employee_Id,
    tch.Timecard_Header_Id,
    btax.Amount_Billed_On,
    btax.Amount AS Billing_Tax,
    btax.Tax_Rate,
    btax.Created_On AS Billing_Created_On
INTO #MissingCostRecords
FROM CapsPay.Tc_Timecard_Billing_Tax btax
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
        AND ig.Is_Sent_To_Accounting = 1
WHERE btax.Is_Deleted = 0
  AND btax.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND btax.Work_State IN ('CA', 'CT', 'NY')
  AND ISNULL(btax.Amount, 0.00) != 0
  AND NOT EXISTS (
      SELECT 1
      FROM CapsPay.Ps_Eor_Tax cost
      WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
        AND cost.Tax_Type_Id = @TaxTypeId
        AND cost.Is_Deleted = 0
  );

PRINT 'Missing Cost Records by EOR/Year/State:';
SELECT
    Eor_Id,
    EOR_Name,
    Pay_Year,
    State,
    COUNT(*) AS Missing_Count,
    SUM(Amount_Billed_On) AS Total_Missing_Subject_Wages,
    SUM(Billing_Tax) AS Total_Missing_Tax
FROM #MissingCostRecords
GROUP BY Eor_Id, EOR_Name, Pay_Year, State
ORDER BY Eor_Id, Pay_Year, State;
PRINT '';

-- 2.3: Identify cost records with $0 amounts (potential rate issues)
PRINT '--- 2.3: Existing Cost Records with $0 Amount ---';
SELECT
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    cost.State,
    COUNT(*) AS Zero_Cost_Count,
    SUM(cost.Amount_Calculated_On) AS Total_Subject_Wages,
    SUM(cost.Taxable_Amount) AS Total_Taxable_Amount
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE cost.Is_Deleted = 0
  AND cost.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND cost.State IN ('CA', 'CT', 'NY')
  AND cost.Amount = 0
  AND cost.Tax_Rate = 0  -- Zero rate issue
GROUP BY ig.Eor_Id, ps.Pay_Year, cost.State
ORDER BY ig.Eor_Id, ps.Pay_Year, cost.State;
PRINT '';

-- =====================================================================
-- PHASE 3: PREVIEW DATA FIX FOR EACH COMBINATION
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 3: PREVIEW DATA FIX (NO CHANGES MADE YET)';
PRINT '================================================================';
PRINT '';

-- Create summary table for all previews
CREATE TABLE #PreviewSummary (
    Eor_Id TINYINT,
    EOR_Name VARCHAR(10),
    Pay_Year INT,
    Records_To_Insert INT,
    Total_Cost_Amount_Calculated_On DECIMAL(18,2),
    Total_Cost_Amount DECIMAL(18,2)
);

-- Create temp table to hold preview results
CREATE TABLE #PreviewResults (
    Timecard_Header_Id BIGINT,
    Tax_Type_Id INT,
    State_W4_Effective_Date DATETIME,
    Is_Employee_Tax BIT,
    Is_Supplemental_Pay BIT,
    Is_Pending BIT,
    Country VARCHAR(50),
    State VARCHAR(50),
    Amount DECIMAL(18,2),
    Amount_Calculated_On DECIMAL(18,2),
    Taxable_Amount DECIMAL(18,2),
    Tax_Rate DECIMAL(18,6),
    Geocode VARCHAR(50),
    Pay_Year_Month INT,
    Orig_Pay_Year_Month INT,
    Tax_Type VARCHAR(100),
    Is_Deleted BIT,
    Update_Count INT,
    Created_On DATETIME,
    Updated_On DATETIME,
    Updated_By INT,
    Timecard_Header_Void_Id BIGINT,
    Is_Courtesy_Tax BIT,
    Is_Tax_Relief BIT,
    Eor_Id TINYINT,
    Eor_Employee_Id INT,
    Client_Id INT,
    Bill_Record_Created_On DATETIME,
    Row_Sequence BIGINT,
    Running_Total_Capped DECIMAL(18,2),
    Cumulative_Amount_Billed_On DECIMAL(18,2)
);

-- 3.1: Preview 2025 CAPS
PRINT '--- 3.1: Preview 2025 CAPS ---';
DELETE FROM #PreviewResults;
INSERT INTO #PreviewResults
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 0;

INSERT INTO #PreviewSummary
SELECT
    1 AS Eor_Id,
    'CAPS' AS EOR_Name,
    2025 AS Pay_Year,
    COUNT(*) AS Records_To_Insert,
    SUM(Amount_Calculated_On) AS Total_Cost_Amount_Calculated_On,
    SUM(Amount) AS Total_Cost_Amount
FROM #PreviewResults;

PRINT '';

-- 3.2: Preview 2025 PAI
PRINT '--- 3.2: Preview 2025 PAI ---';
DELETE FROM #PreviewResults;
INSERT INTO #PreviewResults
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 0;

INSERT INTO #PreviewSummary
SELECT
    1 AS Eor_Id,
    'CAPS' AS EOR_Name,
    2025 AS Pay_Year,
    COUNT(*) AS Records_To_Insert,
    SUM(Amount_Calculated_On) AS Total_Cost_Amount_Calculated_On,
    SUM(Amount) AS Total_Cost_Amount
FROM #PreviewResults;

DECLARE @RecordCount1 INT;
SELECT @RecordCount1 = COUNT(*) FROM #PreviewResults;
PRINT 'Records to insert: ' + CAST(@RecordCount1 AS VARCHAR(10));
PRINT '';

-- 3.3: Preview 2026 CAPS
PRINT '--- 3.3: Preview 2026 CAPS ---';
DELETE FROM #PreviewResults;
INSERT INTO #PreviewResults
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 0;

INSERT INTO #PreviewSummary
SELECT
    1 AS Eor_Id,
    'CAPS' AS EOR_Name,
    2026 AS Pay_Year,
    COUNT(*) AS Records_To_Insert,
    SUM(Amount_Calculated_On) AS Total_Cost_Amount_Calculated_On,
    SUM(Amount) AS Total_Cost_Amount
FROM #PreviewResults;

DECLARE @RecordCount2 INT;
SELECT @RecordCount2 = COUNT(*) FROM #PreviewResults;
PRINT 'Records to insert: ' + CAST(@RecordCount2 AS VARCHAR(10));
PRINT '';

-- 3.4: Preview 2026 PAI
PRINT '--- 3.4: Preview 2026 PAI ---';
DELETE FROM #PreviewResults;
INSERT INTO #PreviewResults
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 0;

INSERT INTO #PreviewSummary
SELECT
    3 AS Eor_Id,
    'PAI' AS EOR_Name,
    2026 AS Pay_Year,
    COUNT(*) AS Records_To_Insert,
    SUM(Amount_Calculated_On) AS Total_Cost_Amount_Calculated_On,
    SUM(Amount) AS Total_Cost_Amount
FROM #PreviewResults;

DECLARE @RecordCount4 INT = (SELECT COUNT(*) FROM #PreviewResults);
PRINT 'Records to insert: ' + CAST(@RecordCount4 AS VARCHAR(10));
PRINT '';

PRINT '--- Preview Summary ---';
SELECT * FROM #PreviewSummary ORDER BY Eor_Id, Pay_Year;
PRINT '';

-- =====================================================================
-- PHASE 4: SAMPLE RECORDS COMPARISON
-- =====================================================================

PRINT '═══════════════════════════════════════════════════════════════';
PRINT 'PHASE 4: SAMPLE BILLING vs COST RECORDS COMPARISON';
PRINT '═══════════════════════════════════════════════════════════════';
PRINT '';

-- Show sample of billing records that will get cost records created
PRINT '--- 4.1: Sample Billing Records Needing Cost Records (Top 10) ---';
SELECT TOP 10
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    btax.Work_State,
    ps.Eor_Employee_Id,
    tch.Timecard_Header_Id,
    btax.Amount_Billed_On AS Billing_Subject_Wages,
    btax.Taxable_Amount AS Billing_Taxable_Amount,
    btax.Amount AS Billing_Tax,
    btax.Tax_Rate,
    btax.Created_On AS Billing_Created_On,
    'MISSING' AS Cost_Status
FROM CapsPay.Tc_Timecard_Billing_Tax btax
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
        AND ig.Is_Sent_To_Accounting = 1
WHERE btax.Is_Deleted = 0
  AND btax.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND NOT EXISTS (
      SELECT 1
      FROM CapsPay.Ps_Eor_Tax cost
      WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
        AND cost.Tax_Type_Id = @TaxTypeId
        AND cost.Is_Deleted = 0
  )
ORDER BY ig.Eor_Id, ps.Pay_Year, ps.Eor_Employee_Id, tch.Timecard_Header_Id, btax.Created_On;
PRINT '';

-- 4.2: Show sample of existing cost records with zero amounts
PRINT '--- 4.2: Sample Cost Records with $0 Amount (Top 10) ---';
SELECT TOP 10
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    cost.State,
    ps.Eor_Employee_Id,
    cost.Timecard_Header_Id,
    cost.Amount_Calculated_On AS Cost_Subject_Wages,
    cost.Taxable_Amount AS Cost_Taxable_Amount,
    cost.Amount AS Cost_Tax,
    cost.Tax_Rate AS Cost_Rate,
    'ZERO RATE' AS Issue
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE cost.Is_Deleted = 0
  AND cost.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND cost.Amount = 0
  AND cost.Tax_Rate = 0
ORDER BY ig.Eor_Id, ps.Pay_Year, ps.Eor_Employee_Id, cost.Timecard_Header_Id;
PRINT '';

-- =====================================================================
-- PHASE 5: EMPLOYEE-LEVEL ANALYSIS
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 5: EMPLOYEE-LEVEL YTD ANALYSIS';
PRINT '================================================================';
PRINT '';

PRINT '--- 5.1: Employee YTD Subject Wages (Top 20 Employees) ---';
SELECT TOP 20
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    ps.Eor_Employee_Id,
    SUM(CASE WHEN btax.Timecard_Billing_Tax_Id IS NOT NULL THEN btax.Amount_Billed_On ELSE 0 END) AS Billing_YTD_Subject_Wages,
    SUM(CASE WHEN cost.Ps_Eor_Tax_Id IS NOT NULL THEN cost.Amount_Calculated_On ELSE 0 END) AS Cost_YTD_Subject_Wages,
    SUM(CASE WHEN btax.Timecard_Billing_Tax_Id IS NOT NULL THEN btax.Amount_Billed_On ELSE 0 END) -
    SUM(CASE WHEN cost.Ps_Eor_Tax_Id IS NOT NULL THEN cost.Amount_Calculated_On ELSE 0 END) AS Difference,
    CASE
        WHEN SUM(CASE WHEN cost.Ps_Eor_Tax_Id IS NOT NULL THEN cost.Amount_Calculated_On ELSE 0 END) = 0
        THEN 'No Cost Records'
        WHEN SUM(CASE WHEN btax.Timecard_Billing_Tax_Id IS NOT NULL THEN btax.Amount_Billed_On ELSE 0 END) =
             SUM(CASE WHEN cost.Ps_Eor_Tax_Id IS NOT NULL THEN cost.Amount_Calculated_On ELSE 0 END)
        THEN 'Match'
        ELSE 'Mismatch'
    END AS Status
FROM CapsPay.Ps_Pay_Sheet ps
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
        AND ig.Is_Sent_To_Accounting = 1
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
        AND tch.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Billing_Tax btax
        ON btax.Timecard_Header_Id = tch.Timecard_Header_Id
        AND btax.Tax_Type_Id = @TaxTypeId
        AND btax.Is_Deleted = 0
    LEFT JOIN CapsPay.Ps_Eor_Tax cost
        ON cost.Timecard_Header_Id = tch.Timecard_Header_Id
        AND cost.Tax_Type_Id = @TaxTypeId
        AND cost.Is_Deleted = 0
WHERE ps.Is_Deleted = 0
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND (btax.Timecard_Billing_Tax_Id IS NOT NULL OR cost.Ps_Eor_Tax_Id IS NOT NULL)
GROUP BY ig.Eor_Id, ps.Pay_Year, ps.Eor_Employee_Id
HAVING SUM(CASE WHEN btax.Timecard_Billing_Tax_Id IS NOT NULL THEN btax.Amount_Billed_On ELSE 0 END) !=
       SUM(CASE WHEN cost.Ps_Eor_Tax_Id IS NOT NULL THEN cost.Amount_Calculated_On ELSE 0 END)
ORDER BY Difference DESC, ig.Eor_Id, ps.Pay_Year;
PRINT '';

-- =====================================================================
-- PHASE 6: VALIDATION CHECKS (BEFORE FIX)
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 6: PRE-FIX VALIDATION';
PRINT '================================================================';
PRINT '';

-- 6.1: Check for employees exceeding $7,000 cap (should be none)
PRINT '--- 6.1: Employees Exceeding $7,000 Cap (BEFORE FIX) ---';
WITH EmployeeYTD AS (
    SELECT
        ig.Eor_Id,
        ps.Pay_Year,
        ps.Eor_Employee_Id,
        cost.State,
        SUM(cost.Amount_Calculated_On) AS YTD_Subject_Wages
    FROM CapsPay.Ps_Eor_Tax cost
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
    WHERE cost.Is_Deleted = 0
      AND cost.Tax_Type_Id = @TaxTypeId
      AND ps.Pay_Year IN (2025, 2026)
      AND ig.Eor_Id IN (1, 3)
    GROUP BY ig.Eor_Id, ps.Pay_Year, ps.Eor_Employee_Id, cost.State
)
SELECT
    Eor_Id,
    CASE Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    Pay_Year,
    State,
    Eor_Employee_Id,
    YTD_Subject_Wages,
    YTD_Subject_Wages - @WageLimit AS Amount_Over_Cap,
    'EXCEEDS CAP' AS Violation
FROM EmployeeYTD
WHERE YTD_Subject_Wages > @WageLimit
ORDER BY YTD_Subject_Wages DESC;

IF @@ROWCOUNT = 0
    PRINT 'PASS: No employees exceed $7,000 cap';
ELSE
    PRINT 'WARNING: Some employees exceed $7,000 cap!';
PRINT '';

-- =====================================================================
-- PHASE 7: EXECUTION DECISION POINT
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 7: EXECUTION SUMMARY';
PRINT '================================================================';
PRINT '';

PRINT '--- Data Fix Summary ---';
SELECT
    SUM(Records_To_Insert) AS Total_Records_To_Insert,
    SUM(Total_Cost_Amount_Calculated_On) AS Total_Subject_Wages,
    SUM(Total_Cost_Amount) AS Total_Cost_Tax
FROM #PreviewSummary;

PRINT '';
PRINT '--- By EOR and Year ---';
SELECT * FROM #PreviewSummary ORDER BY Eor_Id, Pay_Year;
PRINT '';

PRINT '================================================================';
PRINT '  PREVIEW COMPLETE - REVIEW RESULTS ABOVE';
PRINT '================================================================';
PRINT '';
PRINT 'If results look correct, proceed to execution phase below.';
PRINT 'UNCOMMENT the execution section to apply data fixes.';
PRINT '';

/*
-- =====================================================================
-- PHASE 8: EXECUTE DATA FIX (UNCOMMENT TO RUN)
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 8: EXECUTING DATA FIX';
PRINT '================================================================';
PRINT '';

-- Track execution results
CREATE TABLE #ExecutionResults (
    Eor_Id TINYINT,
    EOR_Name VARCHAR(10),
    Pay_Year INT,
    Records_Inserted INT,
    Execution_Time_Seconds INT,
    Status VARCHAR(20)
);

-- 8.1: Execute 2025 CAPS
PRINT '--- 8.1: Execute 2025 CAPS ---';
DECLARE @Start1 DATETIME = GETDATE();
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 1;
DECLARE @Rows1 INT = @@ROWCOUNT;
DECLARE @Duration1 INT = DATEDIFF(SECOND, @Start1, GETDATE());
INSERT INTO #ExecutionResults VALUES (1, 'CAPS', 2025, @Rows1, @Duration1, 'SUCCESS');
PRINT '';

-- 8.2: Execute 2025 PAI
PRINT '--- 8.2: Execute 2025 PAI ---';
DECLARE @Start2 DATETIME = GETDATE();
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2025,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 1;
DECLARE @Rows2 INT = @@ROWCOUNT;
DECLARE @Duration2 INT = DATEDIFF(SECOND, @Start2, GETDATE());
INSERT INTO #ExecutionResults VALUES (3, 'PAI', 2025, @Rows2, @Duration2, 'SUCCESS');
PRINT '';

-- 8.3: Execute 2026 CAPS
PRINT '--- 8.3: Execute 2026 CAPS ---';
DECLARE @Start3 DATETIME = GETDATE();
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 1;
DECLARE @Rows3 INT = @@ROWCOUNT;
DECLARE @Duration3 INT = DATEDIFF(SECOND, @Start3, GETDATE());
INSERT INTO #ExecutionResults VALUES (1, 'CAPS', 2026, @Rows3, @Duration3, 'SUCCESS');
PRINT '';

-- 8.4: Execute 2026 PAI
PRINT '--- 8.4: Execute 2026 PAI ---';
DECLARE @Start4 DATETIME = GETDATE();
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 3,
    @P_Tax_Type_Id = @TaxTypeId,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = @WageLimit,
    @P_Updated_By = @UpdatedBy,
    @P_Execute_Insert = 1;
DECLARE @Rows4 INT = @@ROWCOUNT;
DECLARE @Duration4 INT = DATEDIFF(SECOND, @Start4, GETDATE());
INSERT INTO #ExecutionResults VALUES (3, 'PAI', 2026, @Rows4, @Duration4, 'SUCCESS');
PRINT '';

PRINT '--- Execution Summary ---';
SELECT * FROM #ExecutionResults;
PRINT '';

-- =====================================================================
-- PHASE 9: POST-FIX VALIDATION
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 9: POST-FIX VALIDATION';
PRINT '================================================================';
PRINT '';

-- 9.1: Re-read cost records (AFTER fix)
PRINT '--- 9.1: Cost Records (AFTER FIX) ---';
SELECT
    ig.Eor_Id,
    CASE ig.Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    ps.Pay_Year,
    cost.State,
    COUNT(*) AS Cost_Record_Count,
    SUM(cost.Amount_Calculated_On) AS Total_Amount_Calculated_On,
    SUM(cost.Amount) AS Total_Cost_Tax
FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE cost.Is_Deleted = 0
  AND cost.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND cost.State IN ('CA', 'CT', 'NY')
GROUP BY ig.Eor_Id, ps.Pay_Year, cost.State
ORDER BY ig.Eor_Id, ps.Pay_Year, cost.State;
PRINT '';

-- 9.2: Verify no employees exceed $7,000 cap (AFTER fix)
PRINT '--- 9.2: Verify Cap Enforcement (AFTER FIX) ---';
WITH EmployeeYTD_After AS (
    SELECT
        ig.Eor_Id,
        ps.Pay_Year,
        ps.Eor_Employee_Id,
        cost.State,
        SUM(cost.Amount_Calculated_On) AS YTD_Subject_Wages
    FROM CapsPay.Ps_Eor_Tax cost
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
            AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
            AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            AND ig.Is_Deleted = 0
    WHERE cost.Is_Deleted = 0
      AND cost.Tax_Type_Id = @TaxTypeId
      AND ps.Pay_Year IN (2025, 2026)
      AND ig.Eor_Id IN (1, 3)
    GROUP BY ig.Eor_Id, ps.Pay_Year, ps.Eor_Employee_Id, cost.State
)
SELECT
    Eor_Id,
    CASE Eor_Id WHEN 1 THEN 'CAPS' WHEN 3 THEN 'PAI' END AS EOR_Name,
    Pay_Year,
    State,
    Eor_Employee_Id,
    YTD_Subject_Wages,
    YTD_Subject_Wages - @WageLimit AS Amount_Over_Cap,
    'EXCEEDS CAP' AS Violation
FROM EmployeeYTD_After
WHERE YTD_Subject_Wages > @WageLimit
ORDER BY YTD_Subject_Wages DESC;

IF @@ROWCOUNT = 0
    PRINT 'PASS: All employees within $7,000 cap - VALIDATION PASSED';
ELSE
    PRINT 'ERROR: Some employees exceed $7,000 cap - VALIDATION FAILED';
PRINT '';

-- 9.3: Verify billing/cost alignment
PRINT '--- 9.3: Verify All Billing Records Have Cost Records (AFTER FIX) ---';
SELECT
    ig.Eor_Id,
    ps.Pay_Year,
    btax.Work_State,
    COUNT(*) AS Billing_Without_Cost_Count
FROM CapsPay.Tc_Timecard_Billing_Tax btax
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        AND ig.Is_Deleted = 0
WHERE btax.Is_Deleted = 0
  AND btax.Tax_Type_Id = @TaxTypeId
  AND ps.Pay_Year IN (2025, 2026)
  AND ig.Eor_Id IN (1, 3)
  AND NOT EXISTS (
      SELECT 1
      FROM CapsPay.Ps_Eor_Tax cost
      WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
        AND cost.Tax_Type_Id = @TaxTypeId
        AND cost.Is_Deleted = 0
  )
GROUP BY ig.Eor_Id, ps.Pay_Year, btax.Work_State;

IF @@ROWCOUNT = 0
    PRINT 'PASS: All billing records have cost records - VALIDATION PASSED';
ELSE
    PRINT 'ERROR: Some billing records still missing cost records - VALIDATION FAILED';
PRINT '';

-- =====================================================================
-- PHASE 10: BEFORE/AFTER COMPARISON
-- =====================================================================

PRINT '================================================================';
PRINT 'PHASE 10: BEFORE vs AFTER COMPARISON';
PRINT '================================================================';
PRINT '';

PRINT '--- Record Count Comparison ---';
SELECT
    b.Eor_Id,
    b.EOR_Name,
    b.Pay_Year,
    b.State,
    b.Billing_Records,
    ISNULL(before_cost.Cost_Record_Count, 0) AS Cost_Records_Before,
    ISNULL(before_cost.Cost_Record_Count, 0) + ISNULL(exec_results.Records_Inserted, 0) AS Cost_Records_After,
    ISNULL(exec_results.Records_Inserted, 0) AS Records_Inserted,
    CASE
        WHEN b.Billing_Records = ISNULL(before_cost.Cost_Record_Count, 0) + ISNULL(exec_results.Records_Inserted, 0)
        THEN 'ALIGNED'
        ELSE 'MISMATCH'
    END AS Status
FROM #ComparisonSummary b
    LEFT JOIN #ExistingCost before_cost
        ON before_cost.Eor_Id = b.Eor_Id
        AND before_cost.Pay_Year = b.Pay_Year
        AND before_cost.State = b.State
    LEFT JOIN #ExecutionResults exec_results
        ON exec_results.Eor_Id = b.Eor_Id
        AND exec_results.Pay_Year = b.Pay_Year
ORDER BY b.Eor_Id, b.Pay_Year, b.State;
PRINT '';

PRINT '================================================================';
PRINT '  DATA FIX COMPLETE';
PRINT '  Time: ' + CONVERT(VARCHAR(20), GETDATE(), 120);
PRINT '================================================================';

*/

-- =====================================================================
-- CLEANUP
-- =====================================================================
DROP TABLE IF EXISTS #ExistingBilling;
DROP TABLE IF EXISTS #ExistingCost;
DROP TABLE IF EXISTS #ComparisonSummary;
DROP TABLE IF EXISTS #MissingCostRecords;
DROP TABLE IF EXISTS #PreviewSummary;
DROP TABLE IF EXISTS #PreviewResults;
-- DROP TABLE IF EXISTS #ExecutionResults;  -- Uncomment when executing

PRINT '';
PRINT '================================================================';
PRINT 'Script Complete';
PRINT '================================================================';

