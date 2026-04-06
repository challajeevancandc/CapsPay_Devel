-- CapsPay Database Schema Extraction Script
-- Purpose: Extract complete table structures for documentation/training
-- Database: Caps_Pay_Payroll_Test
-- Server: cpas-db-qa1.dev.aws.castandcrew.com

-- ============================================================================
-- 1. List All Tables in CapsPay Schema
-- ============================================================================
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'CapsPay'
    AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- ============================================================================
-- 2. Get All Columns with Data Types and Constraints
-- ============================================================================
SELECT
    t.TABLE_SCHEMA,
    t.TABLE_NAME,
    c.COLUMN_NAME,
    c.ORDINAL_POSITION,
    c.DATA_TYPE,
    c.CHARACTER_MAXIMUM_LENGTH,
    c.NUMERIC_PRECISION,
    c.NUMERIC_SCALE,
    c.IS_NULLABLE,
    c.COLUMN_DEFAULT,
    CASE
        WHEN pk.COLUMN_NAME IS NOT NULL THEN 'PK'
        ELSE ''
    END AS IS_PRIMARY_KEY
FROM INFORMATION_SCHEMA.TABLES t
INNER JOIN INFORMATION_SCHEMA.COLUMNS c
    ON t.TABLE_SCHEMA = c.TABLE_SCHEMA
    AND t.TABLE_NAME = c.TABLE_NAME
LEFT JOIN (
    SELECT ku.TABLE_SCHEMA, ku.TABLE_NAME, ku.COLUMN_NAME
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
    INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE ku
        ON tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
        AND tc.CONSTRAINT_NAME = ku.CONSTRAINT_NAME
        AND tc.TABLE_SCHEMA = ku.TABLE_SCHEMA
        AND tc.TABLE_NAME = ku.TABLE_NAME
) pk ON c.TABLE_SCHEMA = pk.TABLE_SCHEMA
    AND c.TABLE_NAME = pk.TABLE_NAME
    AND c.COLUMN_NAME = pk.COLUMN_NAME
WHERE t.TABLE_SCHEMA = 'CapsPay'
    AND t.TABLE_TYPE = 'BASE TABLE'
ORDER BY t.TABLE_NAME, c.ORDINAL_POSITION;

-- ============================================================================
-- 3. Get All Foreign Key Relationships
-- ============================================================================
SELECT
    fk.name AS FK_Name,
    OBJECT_SCHEMA_NAME(fk.parent_object_id) AS Schema_Name,
    OBJECT_NAME(fk.parent_object_id) AS Table_Name,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS Column_Name,
    OBJECT_SCHEMA_NAME(fk.referenced_object_id) AS Referenced_Schema,
    OBJECT_NAME(fk.referenced_object_id) AS Referenced_Table,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Referenced_Column
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'CapsPay'
ORDER BY Table_Name, FK_Name;

-- ============================================================================
-- 4. Get Table Row Counts and Sizes
-- ============================================================================
SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    p.rows AS RowCount,
    SUM(a.total_pages) * 8 AS TotalSpaceKB,
    SUM(a.used_pages) * 8 AS UsedSpaceKB,
    (SUM(a.total_pages) - SUM(a.used_pages)) * 8 AS UnusedSpaceKB
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.indexes i ON t.object_id = i.object_id
INNER JOIN sys.partitions p ON i.object_id = p.object_id AND i.index_id = p.index_id
INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
WHERE s.name = 'CapsPay'
    AND t.is_ms_shipped = 0
    AND i.object_id > 255
GROUP BY s.name, t.name, p.rows
ORDER BY RowCount DESC;

-- ============================================================================
-- 5. Get All Indexes
-- ============================================================================
SELECT
    SCHEMA_NAME(t.schema_id) AS SchemaName,
    t.name AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    i.is_unique AS IsUnique,
    i.is_primary_key AS IsPrimaryKey,
    STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS IndexColumns
FROM sys.tables t
INNER JOIN sys.indexes i ON t.object_id = i.object_id
INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
WHERE SCHEMA_NAME(t.schema_id) = 'CapsPay'
    AND i.type > 0  -- Exclude heaps
GROUP BY SCHEMA_NAME(t.schema_id), t.name, i.name, i.type_desc, i.is_unique, i.is_primary_key
ORDER BY TableName, IndexName;

-- ============================================================================
-- 6. Get Specific FUTA BCR Related Tables Details
-- ============================================================================

-- Ps_Eor_Tax table details
SELECT
    'Ps_Eor_Tax' AS TableName,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'CapsPay'
    AND TABLE_NAME = 'Ps_Eor_Tax'
ORDER BY ORDINAL_POSITION;

-- Pr_Invoice_Group table details
SELECT
    'Pr_Invoice_Group' AS TableName,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'CapsPay'
    AND TABLE_NAME = 'Pr_Invoice_Group'
ORDER BY ORDINAL_POSITION;

-- Tc_Timecard_Billing_Tax table details
SELECT
    'Tc_Timecard_Billing_Tax' AS TableName,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'CapsPay'
    AND TABLE_NAME = 'Tc_Timecard_Billing_Tax'
ORDER BY ORDINAL_POSITION;

-- ============================================================================
-- 7. Get Tax Type Reference Data
-- ============================================================================
SELECT
    Tax_Type_Id,
    Tax_Type_Code,
    Tax_Type_Name,
    Is_Active
FROM CapsPay.Pr_Tax_Type
WHERE Is_Deleted = 0
ORDER BY Tax_Type_Code;

-- ============================================================================
-- 8. Get EOR (Employer of Record) Reference Data
-- ============================================================================
SELECT DISTINCT
    Eor_Id,
    COUNT(*) AS Employee_Count
FROM CapsPay.Eo_Eor_Employee
WHERE Is_Deleted = 0
GROUP BY Eor_Id
ORDER BY Eor_Id;

-- ============================================================================
-- 9. Get Sample Data Counts for Key Tables
-- ============================================================================
SELECT 'Ps_Eor_Tax' AS TableName, COUNT(*) AS RecordCount
FROM CapsPay.Ps_Eor_Tax WHERE Is_Deleted = 0
UNION ALL
SELECT 'Pr_Invoice_Group', COUNT(*)
FROM CapsPay.Pr_Invoice_Group WHERE Is_Deleted = 0
UNION ALL
SELECT 'Ps_Pay_Sheet', COUNT(*)
FROM CapsPay.Ps_Pay_Sheet WHERE Is_Deleted = 0
UNION ALL
SELECT 'Tc_Timecard_Header', COUNT(*)
FROM CapsPay.Tc_Timecard_Header WHERE Is_Deleted = 0
UNION ALL
SELECT 'Eo_Eor_Employee', COUNT(*)
FROM CapsPay.Eo_Eor_Employee WHERE Is_Deleted = 0
UNION ALL
SELECT 'Eo_Eor_Employee_Master', COUNT(*)
FROM CapsPay.Eo_Eor_Employee_Master WHERE Is_Deleted = 0;

-- ============================================================================
-- 10. Get Column Statistics for Key Tables
-- ============================================================================

-- Statistics for Ps_Eor_Tax
SELECT
    'Ps_Eor_Tax' AS TableName,
    Tax_Type_Id,
    State,
    COUNT(*) AS RecordCount,
    SUM(Amount_Calculated_On) AS Total_Subject_Wages,
    SUM(Amount) AS Total_Tax_Amount,
    MIN(Created_On) AS Earliest_Record,
    MAX(Created_On) AS Latest_Record
FROM CapsPay.Ps_Eor_Tax
WHERE Is_Deleted = 0
    AND Tax_Type_Id = 13341  -- FUTA BCR
GROUP BY Tax_Type_Id, State
ORDER BY State;

-- Statistics for Invoice Groups by EOR
SELECT
    'Pr_Invoice_Group' AS TableName,
    Eor_Id,
    YEAR(Pay_Date) AS Pay_Year,
    COUNT(DISTINCT Invoice_Group_Id) AS Invoice_Count,
    COUNT(DISTINCT Client_Id) AS Client_Count,
    MIN(Pay_Date) AS Earliest_Pay_Date,
    MAX(Pay_Date) AS Latest_Pay_Date
FROM CapsPay.Pr_Invoice_Group
WHERE Is_Deleted = 0
    AND Pay_Date >= '2025-01-01'
GROUP BY Eor_Id, YEAR(Pay_Date)
ORDER BY Eor_Id, Pay_Year;

