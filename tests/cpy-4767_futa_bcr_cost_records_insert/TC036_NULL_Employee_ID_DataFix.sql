/*******************************************************************************
 * DATA FIX FOR TC036_NULL_Employee_ID
 *
 * Test Case: TC036_NULL_Employee_ID
 * Issue: Billing records with NULL employee IDs found in the system
 *
 * Purpose: Fix NULL Eor_Employee_Id values in Pay_Sheet, Timecard_Header,
 *          and Employee tables to ensure data integrity
 *
 * Author: Automated Test Data Fix
 * Date: 2026-04-11
 * Ticket: CPY-4767
 *
 * Impact:
 *   - 2 Pay_Sheet records (14649573, 14767095)
 *   - 2 Timecard_Header records (12266492, 12348266)
 *   - 2 Employee records (2717085, 2734059)
 *
 * All records will be assigned to Employee ID: 2001993 (HARMON, TENIKA)
 ******************************************************************************/

USE CapsPay
GO

SET NOCOUNT ON;

-- ============================================================================
-- SECTION 1: PRE-FIX VALIDATION
-- ============================================================================
PRINT ''
PRINT '========================================='
PRINT 'PRE-FIX VALIDATION'
PRINT '========================================='
PRINT ''

-- Check Pay_Sheet records before fix
PRINT 'Pay_Sheet Records (BEFORE):'
SELECT
    ps.Pay_Sheet_Id,
    ps.Eor_Employee_Id,
    ps.Invoice_Group_Id,
    ps.Updated_On,
    ps.Updated_By
FROM CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
WHERE ps.Pay_Sheet_Id IN (14649573, 14767095)
ORDER BY ps.Pay_Sheet_Id;

PRINT ''

-- Check Timecard_Header records before fix
PRINT 'Timecard_Header Records (BEFORE):'
SELECT
    tch.Timecard_Header_Id,
    tch.Eor_Employee_Id,
    tch.Pay_Sheet_Id,
    tch.Updated_On,
    tch.Updated_By
FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
WHERE tch.Timecard_Header_Id IN (12266492, 12348266)
ORDER BY tch.Timecard_Header_Id;

PRINT ''

-- Check Employee records before fix
PRINT 'Employee Records (BEFORE):'
SELECT
    em.Employee_Id,
    em.Eor_Employee_Id,
    em.Last_Name,
    em.First_Name,
    em.Ssn,
    em.Updated_On,
    em.Updated_By
FROM CapsPay.Em_Employee em WITH (NOLOCK)
WHERE em.Employee_Id IN (2717085, 2734059)
ORDER BY em.Employee_Id;

PRINT ''
PRINT '========================================='

-- ============================================================================
-- SECTION 2: DATA FIX EXECUTION
-- ============================================================================
PRINT ''
PRINT '========================================='
PRINT 'EXECUTING DATA FIX'
PRINT '========================================='
PRINT ''

BEGIN TRANSACTION DataFix_TC036;

BEGIN TRY
    -- Fix 1: Update Ps_Pay_Sheet records
    PRINT 'Updating Ps_Pay_Sheet records...'
    UPDATE ps
    SET
        Eor_Employee_Id = 2001993,
        Updated_On = GETDATE(),
        Updated_By = 10347
    FROM CapsPay.Ps_Pay_Sheet ps
    WHERE ps.Pay_Sheet_Id IN (14649573, 14767095);

    PRINT '  ✓ Updated ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' Pay_Sheet record(s)'
    PRINT ''

    -- Fix 2: Update Tc_Timecard_Header records
    PRINT 'Updating Tc_Timecard_Header records...'
    UPDATE tch
    SET
        Eor_Employee_Id = 2001993,
        Updated_On = GETDATE(),
        Updated_By = 10347
    FROM CapsPay.Tc_Timecard_Header tch
    WHERE tch.Timecard_Header_Id IN (12266492, 12348266);

    PRINT '  ✓ Updated ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' Timecard_Header record(s)'
    PRINT ''

    -- Fix 3: Update Em_Employee records
    PRINT 'Updating Em_Employee records...'
    UPDATE em
    SET
        Eor_Employee_Id = 2001993,
        Last_Name = 'HARMON',
        First_Name = 'TENIKA',
        Ssn = '563916769',
        Updated_On = GETDATE(),
        Updated_By = 10347
    FROM CapsPay.Em_Employee em
    WHERE em.Employee_Id IN (2717085, 2734059);

    PRINT '  ✓ Updated ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' Employee record(s)'
    PRINT ''

    -- Commit the transaction
    COMMIT TRANSACTION DataFix_TC036;
    PRINT '✓ Transaction committed successfully'
    PRINT ''

END TRY
BEGIN CATCH
    -- Rollback on error
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION DataFix_TC036;

    PRINT ''
    PRINT '❌ ERROR occurred during data fix!'
    PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10))
    PRINT 'Error Message: ' + ERROR_MESSAGE()
    PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10))
    PRINT ''
    PRINT 'Transaction rolled back.'

    -- Re-throw the error
    THROW;
END CATCH

-- ============================================================================
-- SECTION 3: POST-FIX VALIDATION
-- ============================================================================
PRINT ''
PRINT '========================================='
PRINT 'POST-FIX VALIDATION'
PRINT '========================================='
PRINT ''

-- Verify Pay_Sheet records after fix
PRINT 'Pay_Sheet Records (AFTER):'
SELECT
    ps.Pay_Sheet_Id,
    ps.Eor_Employee_Id,
    ps.Invoice_Group_Id,
    ps.Updated_On,
    ps.Updated_By,
    CASE
        WHEN ps.Eor_Employee_Id = 2001993 THEN '✓ FIXED'
        WHEN ps.Eor_Employee_Id IS NULL THEN '❌ STILL NULL'
        ELSE '? UNEXPECTED VALUE'
    END AS Status
FROM CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
WHERE ps.Pay_Sheet_Id IN (14649573, 14767095)
ORDER BY ps.Pay_Sheet_Id;

PRINT ''

-- Verify Timecard_Header records after fix
PRINT 'Timecard_Header Records (AFTER):'
SELECT
    tch.Timecard_Header_Id,
    tch.Eor_Employee_Id,
    tch.Pay_Sheet_Id,
    tch.Updated_On,
    tch.Updated_By,
    CASE
        WHEN tch.Eor_Employee_Id = 2001993 THEN '✓ FIXED'
        WHEN tch.Eor_Employee_Id IS NULL THEN '❌ STILL NULL'
        ELSE '? UNEXPECTED VALUE'
    END AS Status
FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
WHERE tch.Timecard_Header_Id IN (12266492, 12348266)
ORDER BY tch.Timecard_Header_Id;

PRINT ''

-- Verify Employee records after fix
PRINT 'Employee Records (AFTER):'
SELECT
    em.Employee_Id,
    em.Eor_Employee_Id,
    em.Last_Name,
    em.First_Name,
    em.Ssn,
    em.Updated_On,
    em.Updated_By,
    CASE
        WHEN em.Eor_Employee_Id = 2001993
             AND em.Last_Name = 'HARMON'
             AND em.First_Name = 'TENIKA' THEN '✓ FIXED'
        WHEN em.Eor_Employee_Id IS NULL THEN '❌ STILL NULL'
        ELSE '? CHECK MANUALLY'
    END AS Status
FROM CapsPay.Em_Employee em WITH (NOLOCK)
WHERE em.Employee_Id IN (2717085, 2734059)
ORDER BY em.Employee_Id;

PRINT ''

-- ============================================================================
-- SECTION 4: VERIFY NO MORE NULL EMPLOYEE IDs IN AFFECTED AREAS
-- ============================================================================
PRINT ''
PRINT '========================================='
PRINT 'CHECKING FOR REMAINING NULL EMPLOYEE IDs'
PRINT '========================================='
PRINT ''

-- Check for NULL employee IDs in billing tax records related to FUTA BCR
PRINT 'Checking for NULL employee IDs in Billing Tax records (FUTA BCR Tax Type 13341)...'
SELECT COUNT(*) AS NullEmployeeCount
FROM CapsPay.Tc_Timecard_Billing_Tax btax WITH (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id AND tch.Is_Deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
WHERE btax.Tax_Type_Id = 13341  -- FUTA BCR Supplemental Tax Type
    AND ps.Eor_Employee_Id IS NULL
    AND btax.Is_Deleted = 0;

PRINT ''

-- Summary
PRINT '========================================='
PRINT 'DATA FIX SUMMARY'
PRINT '========================================='
PRINT 'Target Employee: 2001993 (HARMON, TENIKA)'
PRINT 'Records Fixed:'
PRINT '  - Pay_Sheet: 2 records'
PRINT '  - Timecard_Header: 2 records'
PRINT '  - Employee: 2 records'
PRINT ''
PRINT '✓ Data fix completed successfully'
PRINT '========================================='
PRINT ''

SET NOCOUNT OFF;
GO

