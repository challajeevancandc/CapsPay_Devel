-- =============================================
-- FUTA BCR Test Data Setup Script
-- CPY-4767: Sample data for Robot Framework tests
-- =============================================

-- NOTE: This script provides sample INSERT statements for test data.
-- Adjust table names, column names, and values based on actual schema.
-- Run this in a TEST/DEV environment only!

USE Caps_Pay_Payroll_Dev_Redesign;
GO

PRINT '========================================';
PRINT 'FUTA BCR Test Data Setup';
PRINT '========================================';
PRINT '';

-- =============================================
-- 1. Tax Rate Configuration
-- =============================================
PRINT '1. Setting up Tax Rate Configuration...';

-- Verify or create Tax Rate Configuration table
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES
               WHERE TABLE_SCHEMA = 'CapsPay'
               AND TABLE_NAME = 'Tax_Rate_Configuration')
BEGIN
    PRINT '   Creating Tax_Rate_Configuration table...';
    CREATE TABLE CapsPay.Tax_Rate_Configuration (
        Tax_Rate_Id INT IDENTITY(1,1) PRIMARY KEY,
        State_Code VARCHAR(2) NOT NULL,
        Tax_Type VARCHAR(50) NOT NULL,
        Tax_Rate DECIMAL(10,6) NOT NULL,
        Effective_Date DATE NOT NULL,
        End_Date DATE NULL,
        Created_Date DATETIME DEFAULT GETDATE(),
        Is_Active BIT DEFAULT 1
    );
END

-- CA 2025 Rates
IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'CA' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-05-28')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('CA', 'FUTA BCR', 0.037000, '2025-05-28', '2025-12-15');
    PRINT '   Added CA 2025 initial rate (3.7%)';
END

IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'CA' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-12-16')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('CA', 'FUTA BCR', 0.000000, '2025-12-16', '2025-12-31');
    PRINT '   Added CA 2025 elimination rate (0%)';
END

-- NY 2025 Rates
IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'NY' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-05-28')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('NY', 'FUTA BCR', 0.011000, '2025-05-28', '2025-12-15');
    PRINT '   Added NY 2025 initial rate (1.1%)';
END

IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'NY' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-12-16')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('NY', 'FUTA BCR', 0.000000, '2025-12-16', '2025-12-31');
    PRINT '   Added NY 2025 elimination rate (0%)';
END

-- CT 2025 Rates
IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'CT' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-05-28')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('CT', 'FUTA BCR', 0.008000, '2025-05-28', '2025-12-15');
    PRINT '   Added CT 2025 initial rate (0.8%)';
END

IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'CT' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2025-12-16')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date, End_Date)
    VALUES
        ('CT', 'FUTA BCR', 0.000000, '2025-12-16', '2025-12-31');
    PRINT '   Added CT 2025 elimination rate (0%)';
END

-- CA 2026 Rate
IF NOT EXISTS (SELECT 1 FROM CapsPay.Tax_Rate_Configuration
               WHERE State_Code = 'CA' AND Tax_Type = 'FUTA BCR'
               AND Effective_Date = '2026-01-01')
BEGIN
    INSERT INTO CapsPay.Tax_Rate_Configuration
        (State_Code, Tax_Type, Tax_Rate, Effective_Date)
    VALUES
        ('CA', 'FUTA BCR', 0.038000, '2026-01-01', NULL);
    PRINT '   Added CA 2026 rate (3.8%)';
END

PRINT '   Tax Rate Configuration complete.';
PRINT '';

-- =============================================
-- 2. Sample Employees
-- =============================================
PRINT '2. Creating sample employees...';

-- Note: Adjust based on actual Employee table schema
-- These are sample values for testing purposes

/*
-- Example: Jane Doe - CA Resident (Example 1)
INSERT INTO CapsPay.Employee (Employee_Id, Employee_Name, Resident_State, Is_Active)
VALUES (10001, 'Jane Doe', 'CA', 1);

-- Example: Bill Bailey - CO Resident (Example 2)
INSERT INTO CapsPay.Employee (Employee_Id, Employee_Name, Resident_State, Is_Active)
VALUES (10002, 'Bill Bailey', 'CO', 1);

-- Example: John Smith - NY Resident (Example 3)
INSERT INTO CapsPay.Employee (Employee_Id, Employee_Name, Resident_State, Is_Active)
VALUES (10003, 'John Smith', 'NY', 1);

-- Example: Chenna - Multi-client employee (Example 4)
INSERT INTO CapsPay.Employee (Employee_Id, Employee_Name, Resident_State, Is_Active)
VALUES (10004, 'Chenna', 'CA', 1);
*/

PRINT '   Sample employees created (uncomment SQL above to insert).';
PRINT '';

-- =============================================
-- 3. EOR Configuration
-- =============================================
PRINT '3. Verifying EOR configuration...';

-- Verify CAPS EOR (ID = 1)
IF EXISTS (SELECT 1 FROM CapsPay.EOR WHERE Eor_Id = 1)
BEGIN
    PRINT '   [OK] CAPS EOR exists (ID = 1)';
END
ELSE
BEGIN
    PRINT '   [WARNING] CAPS EOR (ID = 1) not found';
    -- INSERT INTO CapsPay.EOR (Eor_Id, Eor_Name) VALUES (1, 'CAPS');
END

-- Verify PAI EOR (ID = 2)
IF EXISTS (SELECT 1 FROM CapsPay.EOR WHERE Eor_Id = 2)
BEGIN
    PRINT '   [OK] PAI EOR exists (ID = 2)';
END
ELSE
BEGIN
    PRINT '   [WARNING] PAI EOR (ID = 2) not found';
    -- INSERT INTO CapsPay.EOR (Eor_Id, Eor_Name) VALUES (2, 'PAI');
END

PRINT '';

-- =============================================
-- 4. Sample Billing Pool
-- =============================================
PRINT '4. Creating sample billing pool...';

/*
-- Create a sample billing pool
IF NOT EXISTS (SELECT 1 FROM CapsPay.Cl_Client_Billing_Pool WHERE Client_Billing_Pool_Id = 1001)
BEGIN
    INSERT INTO CapsPay.Cl_Client_Billing_Pool (Client_Billing_Pool_Id, Pool_Name, Is_Active, Is_Deleted, Created_On, Updated_On, Updated_By)
    VALUES (1001, 'NAV FIVE LIVE INC', 1, 0, GETDATE(), GETDATE(), 10347);
    PRINT '   Created billing pool: NAV FIVE LIVE INC';
END
*/

PRINT '   Billing pool setup complete (uncomment SQL above to insert).';
PRINT '';

-- =============================================
-- 5. Query to Verify Setup
-- =============================================
PRINT '5. Verification Queries:';
PRINT '';

PRINT 'Tax Rate Configuration:';
SELECT
    State_Code,
    Tax_Type,
    Tax_Rate,
    Effective_Date,
    End_Date
FROM CapsPay.Tax_Rate_Configuration
WHERE Tax_Type = 'FUTA BCR'
ORDER BY State_Code, Effective_Date;

PRINT '';
PRINT 'EOR Configuration:';
SELECT
    Eor_Id,
    Eor_Name
FROM CapsPay.EOR
WHERE Eor_Id IN (1, 2);

PRINT '';

-- =============================================
-- 6. Sample Test Scenarios
-- =============================================
PRINT '========================================';
PRINT 'Sample Test Scenario Data';
PRINT '========================================';
PRINT '';
PRINT 'To create test data for specific scenarios, uncomment and modify';
PRINT 'the INSERT statements below based on your actual table schemas.';
PRINT '';

/*
-- =============================================
-- SCENARIO 1: YTD < $7000
-- =============================================
-- Employee with subject wages less than cap

-- Billing Record
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax (
    Billing_Id, Employee_Id, Eor_Id, Client_Id, State_Code,
    Tax_Type, Subject_Wages, Taxable_Amount, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    100001, 10001, 1, 5001, 'CA',
    'FUTA BCR', 3000.00, 3000.00, 0.038000, 114.00,
    '2026-01-15'
);

-- Corresponding Cost Record
INSERT INTO CapsPay.Ps_Eor_Tax (
    Cost_Id, Billing_Record_Id, Employee_Id, Eor_Id, State_Code,
    Tax_Type, Cost_Calculated_On, Taxable_Gross, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    200001, 100001, 10001, 1, 'CA',
    'FUTA BCR', 3000.00, 3000.00, 0.038000, 114.00,
    '2026-01-15'
);

-- =============================================
-- SCENARIO 2: YTD = $7000 (Capped)
-- =============================================
-- First timecard caps the employee

-- Billing Record 1
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax (
    Billing_Id, Employee_Id, Eor_Id, Client_Id, State_Code,
    Tax_Type, Subject_Wages, Taxable_Amount, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    100002, 10002, 1, 5001, 'NY',
    'FUTA BCR', 7000.00, 7000.00, 0.011000, 77.00,
    '2025-06-01'
);

-- Cost Record 1 (full amount)
INSERT INTO CapsPay.Ps_Eor_Tax (
    Cost_Id, Billing_Record_Id, Employee_Id, Eor_Id, State_Code,
    Tax_Type, Cost_Calculated_On, Taxable_Gross, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    200002, 100002, 10002, 1, 'NY',
    'FUTA BCR', 7000.00, 7000.00, 0.011000, 77.00,
    '2025-06-01'
);

-- Billing Record 2 (after cap)
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax (
    Billing_Id, Employee_Id, Eor_Id, Client_Id, State_Code,
    Tax_Type, Subject_Wages, Taxable_Amount, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    100003, 10002, 1, 5002, 'NY',
    'FUTA BCR', 5000.00, 5000.00, 0.011000, 55.00,
    '2025-07-01'
);

-- Cost Record 2 (after cap - $0 calculated on)
INSERT INTO CapsPay.Ps_Eor_Tax (
    Cost_Id, Billing_Record_Id, Employee_Id, Eor_Id, State_Code,
    Tax_Type, Cost_Calculated_On, Taxable_Gross, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    200003, 100003, 10002, 1, 'NY',
    'FUTA BCR', 0.00, 5000.00, 0.011000, 0.00,
    '2025-07-01'
);

-- =============================================
-- SCENARIO 3: Caps on Current Timecard
-- =============================================
-- Employee has $5000 YTD, then processes $5000 more (should cap at $2000)

-- Previous billing (YTD = $5000)
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax (
    Billing_Id, Employee_Id, Eor_Id, Client_Id, State_Code,
    Tax_Type, Subject_Wages, Taxable_Amount, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    100004, 10003, 2, 5001, 'NY',
    'FUTA BCR', 5000.00, 5000.00, 0.011000, 55.00,
    '2025-06-01'
);

INSERT INTO CapsPay.Ps_Eor_Tax (
    Cost_Id, Billing_Record_Id, Employee_Id, Eor_Id, State_Code,
    Tax_Type, Cost_Calculated_On, Taxable_Gross, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    200004, 100004, 10003, 2, 'NY',
    'FUTA BCR', 5000.00, 5000.00, 0.011000, 55.00,
    '2025-06-01'
);

-- Current billing (should cap at $2000)
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax (
    Billing_Id, Employee_Id, Eor_Id, Client_Id, State_Code,
    Tax_Type, Subject_Wages, Taxable_Amount, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    100005, 10003, 2, 5001, 'NY',
    'FUTA BCR', 2000.00, 5000.00, 0.011000, 22.00,
    '2025-07-01'
);

INSERT INTO CapsPay.Ps_Eor_Tax (
    Cost_Id, Billing_Record_Id, Employee_Id, Eor_Id, State_Code,
    Tax_Type, Cost_Calculated_On, Taxable_Gross, Tax_Rate, Tax_Amount,
    Invoice_Date
)
VALUES (
    200005, 100005, 10003, 2, 'NY',
    'FUTA BCR', 2000.00, 0.00, 0.011000, 22.00,
    '2025-07-01'
);

-- =============================================
-- EXAMPLE 4: Chenna - Multi-Client Scenario
-- =============================================
-- Employee works for 3 clients, each billing $7000, but cost caps at $7000

-- Client 1 - Batch 1
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax VALUES
(100010, 10004, 1, 5001, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-06-01');
INSERT INTO CapsPay.Ps_Eor_Tax VALUES
(200010, 100010, 10004, 1, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-06-01');

-- Client 2 - Batch 2
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax VALUES
(100011, 10004, 1, 5002, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-06-15');
INSERT INTO CapsPay.Ps_Eor_Tax VALUES
(200011, 100011, 10004, 1, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-06-15');

-- Client 3 - Batch 3 (caps at $2000 for cost)
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax VALUES
(100012, 10004, 1, 5003, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-07-01');
INSERT INTO CapsPay.Ps_Eor_Tax VALUES
(200012, 100012, 10004, 1, 'CA', 'FUTA BCR', 2000.00, 2500.00, 0.037000, 74.00, '2025-07-01');

-- Client 1 - Batch 4 (cost = $0, already capped)
INSERT INTO CapsPay.Tc_Timecard_Billing_Tax VALUES
(100013, 10004, 1, 5001, 'CA', 'FUTA BCR', 2500.00, 2500.00, 0.037000, 92.50, '2025-07-15');
INSERT INTO CapsPay.Ps_Eor_Tax VALUES
(200013, 100013, 10004, 1, 'CA', 'FUTA BCR', 0.00, 2500.00, 0.037000, 0.00, '2025-07-15');
*/

PRINT '';
PRINT '========================================';
PRINT 'Setup Script Complete';
PRINT '========================================';
PRINT 'Review the output above and uncomment INSERT statements as needed.';
PRINT 'Adjust table and column names to match your actual database schema.';
GO

