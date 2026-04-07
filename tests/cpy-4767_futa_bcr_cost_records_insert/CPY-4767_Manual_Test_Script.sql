/********************************************************************************
 * CPY-4767: FUTA BCR Cost Records - Manual Test Execution Script
 *
 * Date: 2026-04-05
 * Purpose: Comprehensive manual testing of usp_insert_cost_records_based_on_billing
 * User ID: 10347
 * Tax Type: 13341 (Supplemental BCR)
 *
 * ENVIRONMENT CONFIGURATION:
 * - DEV:  cpas-db-dev1.dev.aws.castandcrew.com / Caps_Pay_Payroll_Dev_Redesign
 * - TEST: cpas-db-qa1.dev.aws.castandcrew.com  / Caps_Pay_Payroll_Test
 *
 * INSTRUCTIONS:
 * 1. Connect to desired environment (DEV or TEST)
 * 2. Update USE statement below to match environment
 * 3. Run each section sequentially
 * 4. Review results after each test
 * 5. Document any failures
 ********************************************************************************/

-- SELECT ENVIRONMENT: Uncomment the appropriate USE statement

-- DEV Environment
USE Caps_Pay_Payroll_Dev_Redesign;

-- TEST Environment
-- USE Caps_Pay_Payroll_Test;

GO

SET NOCOUNT ON;
GO

-- Display current environment
DECLARE @CurrentDB VARCHAR(100) = DB_NAME();
DECLARE @CurrentServer VARCHAR(100) = @@SERVERNAME;

PRINT '========================================';
PRINT 'CPY-4767 Manual Test Execution';
PRINT 'Environment: ' + @CurrentDB + ' on ' + @CurrentServer;
PRINT 'Date: ' + CONVERT(VARCHAR(30), GETDATE(), 121);
PRINT 'User ID: 10347';
PRINT 'Tax Type: 13341';
PRINT '========================================';
PRINT '';

/********************************************************************************
 * SECTION 1: SMOKE TESTS
 ********************************************************************************/

PRINT '=== SECTION 1: SMOKE TESTS ===';
PRINT '';

-- Test 1.1: Verify Stored Procedure Exists
PRINT 'Test 1.1: Verify Stored Procedure Exists';
IF OBJECT_ID('CapsPay.usp_insert_cost_records_based_on_billing', 'P') IS NOT NULL
    PRINT '✅ PASS: Stored procedure exists'
ELSE
BEGIN
    PRINT '❌ FAIL: Stored procedure not found';
    PRINT '⚠️  STOP: Cannot continue without stored procedure';
    RETURN;
END
PRINT '';

-- Test 1.2: Verify EOR Configuration
PRINT 'Test 1.2: Verify EOR Configuration (Expected: CAPS=1, PAI=3)';
SELECT eor_id, corp_code, corp_name, is_deleted
FROM CapsPay.Aa_Eor
WHERE is_deleted = 0
ORDER BY eor_id;
PRINT '';

-- Test 1.3: Verify Tax Type 13341 Exists
PRINT 'Test 1.3: Verify Tax Type 13341 Exists';
SELECT Tax_Type_Id, Tax_Type, Is_Employer, Country
FROM CapsPay.Pr_Tax_Type
WHERE Tax_Type_Id = 13341;

IF @@ROWCOUNT > 0
    PRINT '✅ PASS: Tax Type 13341 found'
ELSE
    PRINT '❌ FAIL: Tax Type 13341 not found';
PRINT '';

-- Test 1.4: Verify Required Tables Exist
PRINT 'Test 1.4: Verify Required Tables Exist';
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'CapsPay'
  AND TABLE_NAME IN (
      'Ps_Pay_Sheet',
      'Pr_Invoice_Group',
      'Tc_Timecard_Header',
      'Tc_Timecard_Billing_Tax',
      'Pr_Tax_Type',
      'Pr_Tax_States',
      'Ps_Eor_Tax',
      'Aa_Eor'
  )
ORDER BY TABLE_NAME;

IF @@ROWCOUNT = 8
    PRINT '✅ PASS: All 8 required tables exist'
ELSE
    PRINT '❌ FAIL: Some required tables are missing';
PRINT '';

/********************************************************************************
 * SECTION 2: DATA AVAILABILITY TESTS
 ********************************************************************************/

PRINT '=== SECTION 2: DATA AVAILABILITY TESTS ===';
PRINT '';

-- Test 2.1: Count Billing Records by EOR and Year
PRINT 'Test 2.1: Count Billing Records by EOR and Year';
SELECT
    ig.Eor_Id,
    eor.Corp_Code AS EOR,
    ps.Pay_Year,
    COUNT(*) AS Billing_Records,
    SUM(btax.Amount_Billed_On) AS Total_Subject_Wages,
    SUM(btax.Amount) AS Total_Billing_Tax
FROM CapsPay.Tc_Timecard_Billing_Tax btax
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
inner join CapsPay.Pr_Invoice_Group ig on ig.invoice_group_id = ps.invoice_group_id
    INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id

WHERE btax.Tax_Type_Id = 13341
  AND btax.Is_Deleted = 0
  AND ps.Pay_Year IN (2025, 2026)
GROUP BY ig.Eor_Id, eor.Corp_Code, ps.Pay_Year
ORDER BY ig.Eor_Id, ps.Pay_Year;
PRINT '';

-- Test 2.2: Count Existing Cost Records
PRINT 'Test 2.2: Count Existing Cost Records (before data fix)';
SELECT
    ig.Eor_Id,
    YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) AS Year,
    COUNT(*) AS Existing_Cost_Records,
    SUM(cost.Amount_Calculated_On) AS Total_Subject_Wages,
    SUM(cost.Amount) AS Total_Cost_Tax
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
inner join CapsPay.Pr_Invoice_Group ig on ig.invoice_group_id = ps.invoice_group_id
WHERE cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
  AND ps.Pay_Year IN (2025, 2026)
GROUP BY ig.Eor_Id, YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE))
ORDER BY ig.Eor_Id, Year;
PRINT '';

-- Test 2.3: Identify Missing Cost Records
PRINT 'Test 2.3: Identify Missing Cost Records (Billing without Cost)';
SELECT
    ig.Eor_Id,
    ps.Pay_Year,
    COUNT(*) AS Missing_Cost_Records
FROM CapsPay.Tc_Timecard_Billing_Tax btax
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
inner join CapsPay.Pr_Invoice_Group ig on ig.invoice_group_id = ps.invoice_group_id
WHERE btax.Tax_Type_Id = 13341
  AND btax.Is_Deleted = 0
  AND ps.Pay_Year IN (2025, 2026)
  AND NOT EXISTS (
      SELECT 1
      FROM CapsPay.Ps_Eor_Tax cost
      WHERE cost.Timecard_Header_Id = tch.Timecard_Header_Id
        AND cost.Tax_Type_Id = btax.Tax_Type_Id
        AND cost.Is_Deleted = 0
  )
GROUP BY ig.Eor_Id, ps.Pay_Year
ORDER BY ig.Eor_Id, ps.Pay_Year;
PRINT '';

/********************************************************************************
 * SECTION 3: PREVIEW MODE TESTS
 ********************************************************************************/

PRINT '=== SECTION 3: PREVIEW MODE TESTS ===';
PRINT '';

-- Test 3.1: Preview 2025 CAPS
PRINT 'Test 3.1: Preview Mode - 2025 CAPS';
PRINT 'Expected: Returns data, no inserts';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=1,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2025,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=0;
PRINT '';

-- Test 3.2: Preview 2025 PAI
PRINT 'Test 3.2: Preview Mode - 2025 PAI';
PRINT 'Expected: Returns data, no inserts';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=3,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2025,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=0;
PRINT '';

-- Test 3.3: Preview 2026 CAPS
PRINT 'Test 3.3: Preview Mode - 2026 CAPS';
PRINT 'Expected: Returns data, no inserts';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=1,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2026,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=0;
PRINT '';

-- Test 3.4: Preview 2026 PAI
PRINT 'Test 3.4: Preview Mode - 2026 PAI';
PRINT 'Expected: Returns data, no inserts';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=3,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2026,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=0;
PRINT '';

/********************************************************************************
 * SECTION 4: VALIDATION QUERIES (Before Execute)
 ********************************************************************************/

PRINT '=== SECTION 4: VALIDATION QUERIES ===';
PRINT '';

-- Test 4.1: Verify No Duplicate Cost Records Would Be Created
PRINT 'Test 4.1: Verify Preview Does Not Insert';
PRINT 'Check if any records exist with Updated_By = 10347 (should be 0)';
SELECT COUNT(*) AS Records_With_User_10347
FROM CapsPay.Ps_Eor_Tax
WHERE Updated_By = 10347
  AND Tax_Type_Id = 13341
  AND Is_Deleted = 0;

IF @@ROWCOUNT = 0 OR (SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax WHERE Updated_By = 10347) = 0
    PRINT '✅ PASS: Preview mode did not insert any records'
ELSE
    PRINT '⚠️  WARNING: Found records with Updated_By = 10347';
PRINT '';

/********************************************************************************
 * SECTION 5: EXECUTE MODE TESTS (COMMENTED OUT FOR SAFETY)
 ********************************************************************************/

PRINT '=== SECTION 5: EXECUTE MODE TESTS ===';
PRINT '';
PRINT '⚠️  Execute mode tests are COMMENTED OUT for safety';
PRINT '⚠️  Review all preview results first';
PRINT '⚠️  Then uncomment and run execute tests one at a time';
PRINT '';

/*
-- UNCOMMENT AFTER REVIEWING PREVIEW RESULTS

-- Test 5.1: Execute 2025 CAPS
PRINT 'Test 5.1: Execute Mode - 2025 CAPS';
PRINT 'Expected: Inserts cost records';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=1,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2025,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=1;  -- EXECUTE MODE
PRINT '';

-- Verify records inserted
SELECT COUNT(*) AS Records_Inserted
FROM CapsPay.Ps_Eor_Tax
WHERE Updated_By = 10347
  AND Tax_Type_Id = 13341
  AND Is_Deleted = 0;
PRINT '';

-- Test 5.2: Execute 2025 PAI
PRINT 'Test 5.2: Execute Mode - 2025 PAI';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=3,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2025,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=1;
PRINT '';

-- Test 5.3: Execute 2026 CAPS
PRINT 'Test 5.3: Execute Mode - 2026 CAPS';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=1,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2026,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=1;
PRINT '';

-- Test 5.4: Execute 2026 PAI
PRINT 'Test 5.4: Execute Mode - 2026 PAI';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=3,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2026,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=1;
PRINT '';

*/

/********************************************************************************
 * SECTION 6: POST-EXECUTION VALIDATION QUERIES (Run after Execute)
 ********************************************************************************/

PRINT '=== SECTION 6: POST-EXECUTION VALIDATION ===';
PRINT '(Run this section AFTER executing inserts)';
PRINT '';

/*
-- UNCOMMENT AFTER RUNNING EXECUTE MODE

-- Validation 6.1: Total Records Inserted
PRINT 'Validation 6.1: Total Records Inserted by User 10347';
SELECT
    ig.Eor_Id,
    eor.Corp_Code,
    YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) AS Year,
    COUNT(*) AS Cost_Records_Created,
    SUM(cost.Amount_Calculated_On) AS Total_Subject_Wages,
    SUM(cost.Amount) AS Total_Cost_Tax
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.Eor_Id
WHERE cost.Updated_By = 10347
  AND cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
GROUP BY ig.Eor_Id, eor.Corp_Code, YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE))
ORDER BY ig.Eor_Id, Year;
PRINT '';

-- Validation 6.2: Verify No Employee Exceeds $7,000 Cap
PRINT 'Validation 6.2: Verify No Employee Exceeds $7,000 Cap';
SELECT
    ig.Eor_Id,
    ps.Eor_Employee_Id,
    cost.State,
    YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) AS Year,
    SUM(cost.Amount_Calculated_On) AS Total_Subject_Wages,
    CASE
        WHEN SUM(cost.Amount_Calculated_On) > 7000 THEN '❌ FAIL: Exceeds cap'
        WHEN SUM(cost.Amount_Calculated_On) = 7000 THEN '✅ PASS: At cap'
        ELSE '✅ PASS: Under cap'
    END AS Validation_Status
FROM CapsPay.Ps_Eor_Tax cost
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
WHERE cost.Updated_By = 10347
  AND cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
GROUP BY ig.Eor_Id, ps.Eor_Employee_Id, cost.State,
         YEAR(CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE))
HAVING SUM(cost.Amount_Calculated_On) > 7000;  -- Should return 0 rows

IF @@ROWCOUNT = 0
    PRINT '✅ PASS: No employees exceed $7,000 cap'
ELSE
    PRINT '❌ FAIL: Some employees exceed $7,000 cap';
PRINT '';

-- Validation 6.3: Verify Cost Records After Cap Have $0 Values
PRINT 'Validation 6.3: Verify Cost Records After Cap Have $0 Calculated On';
SELECT
    COUNT(*) AS After_Cap_Records,
    SUM(CASE WHEN Amount_Calculated_On = 0 THEN 1 ELSE 0 END) AS Zero_Calculated_On_Count,
    SUM(CASE WHEN Amount = 0 THEN 1 ELSE 0 END) AS Zero_Amount_Count
FROM CapsPay.Ps_Eor_Tax cost
WHERE cost.Updated_By = 10347
  AND cost.Tax_Type_Id = 13341
  AND cost.Is_Deleted = 0
  AND EXISTS (
      SELECT 1
      FROM CapsPay.Ps_Eor_Tax earlier_cost
      INNER JOIN CapsPay.Tc_Timecard_Header earlier_tch ON earlier_tch.Timecard_Header_Id = earlier_cost.Timecard_Header_Id
      INNER JOIN CapsPay.Ps_Pay_Sheet earlier_ps ON earlier_ps.Pay_Sheet_Id = earlier_tch.Pay_Sheet_Id
      INNER JOIN Capspay.Pr_Invoice_Group earlier_ig ON earlier_ig.invoice_group_id = earlier_ps.invoice_group_id
      INNER JOIN CapsPay.Tc_Timecard_Header cost_tch ON cost_tch.Timecard_Header_Id = cost.Timecard_Header_Id
      INNER JOIN CapsPay.Ps_Pay_Sheet cost_ps ON cost_ps.Pay_Sheet_Id = cost_tch.Pay_Sheet_Id
      INNER JOIN Capspay.Pr_Invoice_Group cost_ig ON cost_ig.invoice_group_id = cost_ps.invoice_group_id
      WHERE earlier_cost.Updated_By = 10347
        AND earlier_cost.Tax_Type_Id = 13341
        AND earlier_cost.Is_Deleted = 0
        AND earlier_ig.Eor_Id = cost_ig.Eor_Id
        AND earlier_ps.Eor_Employee_Id = cost_ps.Eor_Employee_Id
        AND earlier_cost.Created_On < cost.Created_On
      GROUP BY earlier_ig.Eor_Id, earlier_ps.Eor_Employee_Id, earlier_cost.State
      HAVING SUM(earlier_cost.Amount_Calculated_On) >= 7000
  );
PRINT '';

-- Validation 6.4: Compare Billing vs Cost Totals
PRINT 'Validation 6.4: Compare Billing vs Cost Totals';
WITH BillingTotals AS (
    SELECT
        ig.Eor_Id,
        ps.Pay_Year,
        COUNT(*) AS Billing_Count,
        SUM(btax.Amount_Billed_On) AS Total_Billing_Subject,
        SUM(btax.Amount) AS Total_Billing_Tax
    FROM CapsPay.Tc_Timecard_Billing_Tax btax
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
    WHERE btax.Tax_Type_Id = 13341
      AND btax.Is_Deleted = 0
      AND ps.Pay_Year IN (2025, 2026)
    GROUP BY ig.Eor_Id, ps.Pay_Year
),
CostTotals AS (
    SELECT
        ig.Eor_Id,
        ps.Pay_Year,
        COUNT(*) AS Cost_Count,
        SUM(cost.Amount_Calculated_On) AS Total_Cost_Subject,
        SUM(cost.Amount) AS Total_Cost_Tax
    FROM CapsPay.Ps_Eor_Tax cost
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id
    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
    WHERE cost.Updated_By = 10347
      AND cost.Tax_Type_Id = 13341
      AND cost.Is_Deleted = 0
    GROUP BY ig.Eor_Id, ps.Pay_Year
)
SELECT
    ISNULL(b.Eor_Id, c.Eor_Id) AS Eor_Id,
    ISNULL(b.Pay_Year, c.Pay_Year) AS Year,
    ISNULL(b.Billing_Count, 0) AS Billing_Records,
    ISNULL(c.Cost_Count, 0) AS Cost_Records,
    ISNULL(b.Total_Billing_Subject, 0) AS Billing_Subject_Wages,
    ISNULL(c.Total_Cost_Subject, 0) AS Cost_Subject_Wages,
    ISNULL(b.Total_Billing_Tax, 0) AS Billing_Tax,
    ISNULL(c.Total_Cost_Tax, 0) AS Cost_Tax,
    CASE
        WHEN ISNULL(b.Billing_Count, 0) = ISNULL(c.Cost_Count, 0) THEN '✅ Counts Match'
        ELSE '❌ Counts Differ'
    END AS Record_Count_Status
FROM BillingTotals b
FULL OUTER JOIN CostTotals c ON b.Eor_Id = c.Eor_Id AND b.Pay_Year = c.Pay_Year
ORDER BY Eor_Id, Year;
PRINT '';

-- Validation 6.5: Verify Chronological Processing
PRINT 'Validation 6.5: Verify Chronological Processing';
PRINT 'Check if Running_Total_Capped increases properly (only available in preview mode)';
PRINT 'NOTE: This validation requires preview mode results';
PRINT '';

*/

/********************************************************************************
 * SECTION 7: IDEMPOTENCY TEST
 ********************************************************************************/

PRINT '=== SECTION 7: IDEMPOTENCY TEST ===';
PRINT '';

/*
-- UNCOMMENT AFTER FIRST EXECUTION

-- Test 7.1: Run Same Execute Again (Should Not Create Duplicates)
PRINT 'Test 7.1: Idempotency - Re-run Execute Mode';
PRINT 'Expected: 0 records inserted (NOT EXISTS check should prevent duplicates)';
PRINT '----------------------------------------';
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id=1,
    @P_Tax_Type_Id=13341,
    @P_Pay_Year=2025,
    @P_Wage_Limit=7000.00,
    @P_Updated_By=10347,
    @P_Execute_Insert=1;
PRINT '';

-- Should show "0 cost records inserted"
*/

/********************************************************************************
 * SECTION 8: FINAL SUMMARY
 ********************************************************************************/

PRINT '=== SECTION 8: FINAL SUMMARY ===';
PRINT '';

PRINT 'Test Execution Complete';
PRINT 'Review all results above';
PRINT '';
PRINT 'Next Steps:';
PRINT '1. ✅ Review all preview mode results';
PRINT '2. ⏳ If results look correct, uncomment Section 5 (Execute Mode)';
PRINT '3. ⏳ Run execute mode tests one at a time';
PRINT '4. ⏳ Run Section 6 (Post-Execution Validation)';
PRINT '5. ⏳ Verify Section 7 (Idempotency)';
PRINT '';
PRINT '========================================';
PRINT 'Manual Test Script Complete';
PRINT 'Date: ' + CONVERT(VARCHAR(30), GETDATE(), 121);
PRINT '========================================';

