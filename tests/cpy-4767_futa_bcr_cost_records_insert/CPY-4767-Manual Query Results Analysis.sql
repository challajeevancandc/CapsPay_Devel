/*
================================================================================
CPY-4767: FUTA BCR Cost Records Analysis - Parameterized Query
================================================================================
Purpose: Compare billing tax records (Tc_Timecard_Billing_Tax) with cost tax
         records (Ps_Eor_Tax) to identify discrepancies in FUTA calculations.

Author: Auto-generated
Date: 2026-04-13
================================================================================
*/

-- ============================================================================
-- PARAMETER DECLARATIONS
-- ============================================================================
DECLARE @PayYear INT = 2026;                    -- Year to analyze
DECLARE @TaxTypeId INT = 13341;                 -- FUTA Tax Type ID
DECLARE @AmountThreshold DECIMAL(18,2) = 0.1;   -- Threshold for amount discrepancies (ignore differences < $0.10)
DECLARE @WageCap DECIMAL(18,2) = 7000.00;       -- FUTA wage cap per employee per year

PRINT '================================================================================';
PRINT 'CPY-4767: FUTA BCR Cost Records Analysis';
PRINT '================================================================================';
PRINT 'Parameters:';
PRINT '  Pay Year: ' + CAST(@PayYear AS VARCHAR(10));
PRINT '  Tax Type ID: ' + CAST(@TaxTypeId AS VARCHAR(10)) + ' (FUTA)';
PRINT '  Amount Threshold: $' + CAST(@AmountThreshold AS VARCHAR(10));
PRINT '  Wage Cap: $' + CAST(@WageCap AS VARCHAR(10));
PRINT '  Execution Time: ' + CONVERT(VARCHAR(30), GETDATE(), 120);
PRINT '================================================================================';
PRINT '';

-- ============================================================================
-- STEP 1: Extract Billing Tax Records
-- ============================================================================
PRINT 'STEP 1: Extracting billing tax records from Tc_Timecard_Billing_Tax...';

DROP TABLE IF EXISTS #billing;

SELECT ig.Eor_Id,
       emp.Eor_Employee_Master_Id,
       RIGHT(ps.Ssn,4) AS last4ssn,
       emp.Eor_Employee_Id,
       empm.First_Name,
       empm.Last_Name,
       tax.Timecard_Header_Id,
       tax.Amount_Billed_On,
       tax.Amount,
       tax.Taxable_Amount,
       tax.Created_On,
       tax.Work_State,
       tax.State,
       addr.State AS resident_state
INTO #billing
FROM CapsPay.Ps_Pay_Sheet ps
         JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
         JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
         JOIN CapsPay.Tc_Timecard_Billing_Tax tax ON tax.Timecard_Header_Id=tch.Timecard_Header_Id AND tax.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
WHERE ps.Is_Deleted=0
  AND YEAR(ig.Pay_Date) = @PayYear
  AND tax.Tax_Type_Id = @TaxTypeId;

PRINT '  Billing records extracted: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';

-- ============================================================================
-- STEP 2: Extract Cost Tax Records
-- ============================================================================
PRINT 'STEP 2: Extracting cost tax records from Ps_Eor_Tax...';

DROP TABLE IF EXISTS #cost;

SELECT ig.Eor_Id,
       emp.Eor_Employee_Master_Id,
       RIGHT(ps.Ssn,4) AS last4ssn,
       emp.Eor_Employee_Id,
       empm.First_Name,
       empm.Last_Name,
       tax.Timecard_Header_Id,
       tax.Amount_Calculated_On,
       tax.Amount,
       tax.Taxable_Amount,
       tax.Created_On,
       tax.State,
       addr.State AS resident_state
INTO #cost
FROM CapsPay.Ps_Pay_Sheet ps
         JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
         JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
         JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id=tch.Timecard_Header_Id AND tax.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
         JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
WHERE ps.Is_Deleted=0
  AND YEAR(ig.Pay_Date) = @PayYear
  AND tax.Tax_Type_Id = @TaxTypeId;

PRINT '  Cost records extracted: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- STEP 3: Create Helper Tables
-- ============================================================================
PRINT 'STEP 3: Creating helper tables for analysis...';

DROP TABLE IF EXISTS #billing_employees;
SELECT DISTINCT Eor_Employee_Id, Eor_Id
INTO #billing_employees
FROM #billing;

PRINT '  Distinct billing employees: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

DROP TABLE IF EXISTS #billing_timecards;
SELECT DISTINCT Eor_Employee_Id, Eor_Id, Timecard_Header_Id
INTO #billing_timecards
FROM #billing;

PRINT '  Distinct billing timecards: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';

-- ============================================================================
-- ANALYSIS QUERIES - ALL RESULTS COMBINED WITH CATEGORIES
-- ============================================================================
PRINT '================================================================================';
PRINT 'ANALYSIS RESULTS - Discrepancies Found';
PRINT '================================================================================';
PRINT '';

-- ============================================================================
-- CATEGORY 1: Missing Employee Records in Cost Table
-- ============================================================================
PRINT 'CATEGORY 1: Checking for employees in billing but missing in cost...';

DROP TABLE IF EXISTS #results_category1;

SELECT DISTINCT
    'MISSING_EMPLOYEE_IN_COST' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    NULL AS Timecard_Header_Id,
    NULL AS Amount_Billed_On,
    NULL AS Billing_Amount,
    NULL AS Taxable_Amount,
    NULL AS Amount_Calculated_On,
    NULL AS Cost_Amount,
    NULL AS Cost_Taxable_Amount,
    'Employee has billing records but no corresponding cost records' AS Description
INTO #results_category1
FROM #billing b
WHERE NOT EXISTS(SELECT 1
                 FROM #cost c
                 WHERE b.Eor_Employee_Id=c.Eor_Employee_Id
                   AND b.Eor_Id=c.Eor_Id)
ORDER BY b.Eor_Id;

PRINT '  Employees missing in cost: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';

-- ============================================================================
-- CATEGORY 2: Missing Timecard Records in Cost Table
-- ============================================================================
PRINT 'CATEGORY 2: Checking for timecards in billing but missing in cost...';

DROP TABLE IF EXISTS #results_category2;

SELECT
    'MISSING_TIMECARD_IN_COST' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    NULL AS Amount_Billed_On,
    NULL AS Billing_Amount,
    NULL AS Taxable_Amount,
    NULL AS Amount_Calculated_On,
    NULL AS Cost_Amount,
    NULL AS Cost_Taxable_Amount,
    'Timecard has billing records but no corresponding cost records' AS Description
INTO #results_category2
FROM #billing b
WHERE NOT EXISTS(SELECT 1
                 FROM #cost c
                 WHERE b.Timecard_Header_Id=c.Timecard_Header_Id)
GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards missing in cost: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';

-- ============================================================================
-- CATEGORY 3: Billing Amount Less Than Cost Amount (Timecard Level)
-- ============================================================================
PRINT 'CATEGORY 3: Checking for billing amounts less than cost amounts (timecard level)...';

DROP TABLE IF EXISTS #results_category3;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
)
SELECT
    'BILLING_AMOUNT_LESS_THAN_COST' AS Category,
    bc.Eor_Employee_Id,
    bc.Eor_Id,
    bc.Timecard_Header_Id,
    bc.Amount_Billed_On,
    bc.billing_amount AS Billing_Amount,
    bc.Taxable_Amount,
    cc.Amount_Calculated_On,
    cc.cost_amount AS Cost_Amount,
    cc.Taxable_Amount AS Cost_Taxable_Amount,
    'Billing amount is less than cost amount by $' +
        CAST(ROUND(cc.cost_amount - bc.billing_amount, 2) AS VARCHAR(20)) AS Description
INTO #results_category3
FROM billing_timecard_amounts bc
    JOIN cost_timecard_amounts cc ON cc.Eor_Employee_Id = bc.Eor_Employee_Id
        AND cc.Timecard_Header_Id = bc.Timecard_Header_Id
        AND cc.Eor_Id = bc.Eor_Id
WHERE bc.billing_amount < cc.cost_amount
  AND (cc.cost_amount - bc.billing_amount) > @AmountThreshold
ORDER BY bc.Eor_Id, bc.Eor_Employee_Id, bc.Timecard_Header_Id;

PRINT '  Timecards with billing < cost: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- CATEGORY 4: Billed On Amount Less Than Calculated On Amount
-- ============================================================================
PRINT 'CATEGORY 4: Checking for Amount_Billed_On < Amount_Calculated_On...';

DROP TABLE IF EXISTS #results_category4;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
)
SELECT
    'BILLED_ON_LESS_THAN_CALCULATED_ON' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    b.Amount_Billed_On,
    b.billing_amount AS Billing_Amount,
    b.Taxable_Amount,
    c.Amount_Calculated_On,
    c.cost_amount AS Cost_Amount,
    c.Taxable_Amount AS Cost_Taxable_Amount,
    'Amount_Billed_On is less than Amount_Calculated_On by $' +
        CAST(ROUND(c.Amount_Calculated_On - b.Amount_Billed_On, 2) AS VARCHAR(20)) AS Description
INTO #results_category4
FROM billing_timecard_amounts b
    JOIN cost_timecard_amounts c ON b.Timecard_Header_Id = c.Timecard_Header_Id
WHERE b.Amount_Billed_On < c.Amount_Calculated_On
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards with billed_on < calculated_on: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- CATEGORY 5: Billing Taxable Amount Less Than Cost Taxable Amount
-- ============================================================================
PRINT 'CATEGORY 5: Checking for billing taxable amount < cost taxable amount...';

DROP TABLE IF EXISTS #results_category5;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id
)
SELECT
    'BILLING_TAXABLE_LESS_THAN_COST' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    b.Amount_Billed_On,
    b.billing_amount AS Billing_Amount,
    b.Taxable_Amount,
    c.Amount_Calculated_On,
    c.cost_amount AS Cost_Amount,
    c.Taxable_Amount AS Cost_Taxable_Amount,
    'Billing taxable amount is less than cost taxable by $' +
        CAST(ROUND(c.Taxable_Amount - b.Taxable_Amount, 2) AS VARCHAR(20)) AS Description
INTO #results_category5
FROM billing_timecard_amounts b
    JOIN cost_timecard_amounts c ON b.Timecard_Header_Id = c.Timecard_Header_Id
WHERE b.Taxable_Amount < c.Taxable_Amount
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards with billing taxable < cost taxable: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';



-- ============================================================================
-- CATEGORY 6: Billing Amount Less Than Cost Amount (By State)
-- ============================================================================
PRINT 'CATEGORY 6: Checking for billing amount < cost amount (grouped by state)...';

DROP TABLE IF EXISTS #results_category6;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           CASE WHEN b.Eor_Id=1 THEN b.Work_State
                ELSE COALESCE(b.State, b.resident_state, b.Work_State)
           END AS tax_state,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id,
             CASE WHEN b.Eor_Id=1 THEN b.Work_State
                  ELSE COALESCE(b.State, b.resident_state, b.Work_State)
             END
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           b.State,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id, b.State
)
SELECT
    'BILLING_AMOUNT_LESS_THAN_COST_BY_STATE' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    b.Amount_Billed_On,
    b.billing_amount AS Billing_Amount,
    b.Taxable_Amount,
    c.Amount_Calculated_On,
    c.cost_amount AS Cost_Amount,
    c.Taxable_Amount AS Cost_Taxable_Amount,
    'Billing amount less than cost by $' +
        CAST(ROUND(c.cost_amount - b.billing_amount, 2) AS VARCHAR(20)) +
        ' (State: ' + ISNULL(b.tax_state, 'NULL') + ')' AS Description
INTO #results_category6
FROM billing_timecard_amounts b
    JOIN cost_timecard_amounts c ON b.Timecard_Header_Id = c.Timecard_Header_Id
WHERE b.billing_amount < c.cost_amount
  AND (c.cost_amount - b.billing_amount) > @AmountThreshold
  AND b.tax_state = c.State
  AND b.Eor_Id = c.Eor_Id
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards with billing < cost (by state): ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- CATEGORY 7: Billed On Amount Less Than Calculated On Amount (By State)
-- ============================================================================
PRINT 'CATEGORY 7: Checking for Amount_Billed_On < Amount_Calculated_On (by state)...';

DROP TABLE IF EXISTS #results_category7;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           CASE WHEN b.Eor_Id=1 THEN b.Work_State
                ELSE COALESCE(b.State, b.resident_state, b.Work_State)
           END AS tax_state,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id,
             CASE WHEN b.Eor_Id=1 THEN b.Work_State
                  ELSE COALESCE(b.State, b.resident_state, b.Work_State)
             END
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           b.State,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id, b.State
)
SELECT
    'BILLED_ON_LESS_THAN_CALCULATED_ON_BY_STATE' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    b.Amount_Billed_On,
    b.billing_amount AS Billing_Amount,
    b.Taxable_Amount,
    c.Amount_Calculated_On,
    c.cost_amount AS Cost_Amount,
    c.Taxable_Amount AS Cost_Taxable_Amount,
    'Amount_Billed_On less than Amount_Calculated_On by $' +
        CAST(ROUND(c.Amount_Calculated_On - b.Amount_Billed_On, 2) AS VARCHAR(20)) +
        ' (State: ' + ISNULL(b.tax_state, 'NULL') + ')' AS Description
INTO #results_category7
FROM billing_timecard_amounts b
    JOIN cost_timecard_amounts c ON b.Timecard_Header_Id = c.Timecard_Header_Id
WHERE b.Amount_Billed_On < c.Amount_Calculated_On
  AND b.tax_state = c.State
  AND b.Eor_Id = c.Eor_Id
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards with billed_on < calculated_on (by state): ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- CATEGORY 8: Billing Taxable Less Than Cost Taxable (By State)
-- ============================================================================
PRINT 'CATEGORY 8: Checking for billing taxable < cost taxable (by state)...';

DROP TABLE IF EXISTS #results_category8;

;WITH billing_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           CASE WHEN b.Eor_Id=1 THEN b.Work_State
                ELSE COALESCE(b.State, b.resident_state, b.Work_State)
           END AS tax_state,
           SUM(b.Amount_Billed_On) AS Amount_Billed_On,
           SUM(b.Amount) AS billing_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #billing b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id,
             CASE WHEN b.Eor_Id=1 THEN b.Work_State
                  ELSE COALESCE(b.State, b.resident_state, b.Work_State)
             END
),
cost_timecard_amounts AS
(
    SELECT b.Eor_Id,
           b.Eor_Employee_Id,
           b.Timecard_Header_Id,
           b.State,
           SUM(b.Amount_Calculated_On) AS Amount_Calculated_On,
           SUM(b.Amount) AS cost_amount,
           SUM(b.Taxable_Amount) AS Taxable_Amount
    FROM #cost b
    GROUP BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id, b.State
)
SELECT
    'BILLING_TAXABLE_LESS_THAN_COST_BY_STATE' AS Category,
    b.Eor_Employee_Id,
    b.Eor_Id,
    b.Timecard_Header_Id,
    b.Amount_Billed_On,
    b.billing_amount AS Billing_Amount,
    b.Taxable_Amount,
    c.Amount_Calculated_On,
    c.cost_amount AS Cost_Amount,
    c.Taxable_Amount AS Cost_Taxable_Amount,
    'Billing taxable less than cost taxable by $' +
        CAST(ROUND(c.Taxable_Amount - b.Taxable_Amount, 2) AS VARCHAR(20)) +
        ' (State: ' + ISNULL(b.tax_state, 'NULL') + ')' AS Description
INTO #results_category8
FROM billing_timecard_amounts b
    JOIN cost_timecard_amounts c ON b.Timecard_Header_Id = c.Timecard_Header_Id
WHERE b.Taxable_Amount < c.Taxable_Amount
  AND b.tax_state = c.State
  AND b.Eor_Id = c.Eor_Id
ORDER BY b.Eor_Id, b.Eor_Employee_Id, b.Timecard_Header_Id;

PRINT '  Timecards with billing taxable < cost taxable (by state): ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- CATEGORY 9: Cost Amount Exceeds Wage Cap By State (Per-State Validation)
-- ============================================================================
PRINT 'CATEGORY 9: Checking for Amount_Calculated_On exceeding wage cap PER STATE...';

DROP TABLE IF EXISTS #results_category9;

;WITH employee_state_totals AS
(
    SELECT c.Eor_Id,
           c.Eor_Employee_Id,
           c.Eor_Employee_Master_Id,
           c.State,
           SUM(c.Amount_Calculated_On) AS Total_Amount_By_State,
           COUNT(DISTINCT c.Timecard_Header_Id) AS Timecard_Count
    FROM #cost c
    GROUP BY c.Eor_Id, c.Eor_Employee_Id, c.Eor_Employee_Master_Id, c.State
    HAVING SUM(c.Amount_Calculated_On) > @WageCap
)
SELECT
    'COST_AMOUNT_EXCEEDS_WAGE_CAP_BY_STATE' AS Category,
    et.Eor_Employee_Id,
    et.Eor_Id,
    NULL AS Timecard_Header_Id,
    NULL AS Amount_Billed_On,
    NULL AS Billing_Amount,
    NULL AS Taxable_Amount,
    et.Total_Amount_By_State AS Amount_Calculated_On,
    NULL AS Cost_Amount,
    NULL AS Cost_Taxable_Amount,
    'State ' + et.State + ' exceeds wage cap: $' +
        CAST(ROUND(et.Total_Amount_By_State, 2) AS VARCHAR(20)) +
        ' (cap: $' + CAST(@WageCap AS VARCHAR(20)) + ') by $' +
        CAST(ROUND(et.Total_Amount_By_State - @WageCap, 2) AS VARCHAR(20)) +
        ' across ' + CAST(et.Timecard_Count AS VARCHAR(10)) + ' timecard(s)' AS Description
INTO #results_category9
FROM employee_state_totals et
ORDER BY et.Eor_Id, et.Eor_Employee_Id, et.State;

PRINT '  State-specific wage cap violations: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
PRINT '';


-- ============================================================================
-- FINAL RESULTS: Combine All Categories
-- ============================================================================
PRINT '================================================================================';
PRINT 'FINAL RESULTS: All Discrepancies Identified';
PRINT '================================================================================';
PRINT '';

-- Union all results together with category identification
SELECT * FROM #results_category1
UNION ALL
SELECT * FROM #results_category2
UNION ALL
SELECT * FROM #results_category3
UNION ALL
SELECT * FROM #results_category4
UNION ALL
SELECT * FROM #results_category5
UNION ALL
SELECT * FROM #results_category6
UNION ALL
SELECT * FROM #results_category7
UNION ALL
SELECT * FROM #results_category8
UNION ALL
SELECT * FROM #results_category9
ORDER BY Category, Eor_Id, Eor_Employee_Id, Timecard_Header_Id;

PRINT '';
PRINT '================================================================================';
PRINT 'Analysis Complete';
PRINT 'Execution Time: ' + CONVERT(VARCHAR(30), GETDATE(), 120);
PRINT '================================================================================';

-- ============================================================================
-- CLEANUP: Drop Temporary Tables
-- ============================================================================
DROP TABLE IF EXISTS #billing;
DROP TABLE IF EXISTS #cost;
DROP TABLE IF EXISTS #billing_employees;
DROP TABLE IF EXISTS #billing_timecards;
DROP TABLE IF EXISTS #results_category1;
DROP TABLE IF EXISTS #results_category2;
DROP TABLE IF EXISTS #results_category3;
DROP TABLE IF EXISTS #results_category4;
DROP TABLE IF EXISTS #results_category5;
DROP TABLE IF EXISTS #results_category6;
DROP TABLE IF EXISTS #results_category7;
DROP TABLE IF EXISTS #results_category8;
DROP TABLE IF EXISTS #results_category9;
