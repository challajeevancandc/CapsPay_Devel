DROP TABLE IF EXISTS #temporal_tables;
CREATE TABLE #temporal_tables
(
    id INT IDENTITY(1, 1),
    name VARCHAR(300)
);

INSERT INTO #temporal_tables
(
    name
)
VALUES
('Hg_Rest_Violation_Rule_Assignment'),
('Hg_Rest_Violation_Rule_Detail'),
('Hg_Rule_Long_Day'),
('Hg_Rule_Long_Day_Detail'),
('Hg_Scale_Rate'),
('Hg_Schedule'),
('Hg_Schedule_Occupation'),
('Hg_Spread_Of_Hours_Rule'),
('Hg_Spread_Of_Hours_Rule_Header'),
('Hg_State_Min_Wage'),
('Hg_Union_Contract'),
('Hg_Union_Contract_Benefit_Group'),
('Hg_Union_Contract_Deduction'),
('Mpiphp_Qualifying_Period'),
('Office_Bank_Mapping'),
('Payroll_Source'),
('Pr_Deduction_Class'),
('Pr_Deduction_Limit'),
('Pr_Futa_Credit_Reduction'),
('Pr_Futa_Credit_Reduction_Billing'),
('Pr_Gl_Acct'),
('Pr_Pay_Type'),
('Pr_Pay_Type_Fee_Class'),
('Pr_Tax_Limits'),
('Pr_Tax_Non_Symmetry'),
('Pr_Tax_Non_Symmetry_Client'),
('Pr_Tax_Non_Symmetry_Employee_Type');




DECLARE @total_count INT =
        (
            SELECT COUNT(*)FROM #temporal_tables
        );
DECLARE @i INT = 1;
DECLARE @name VARCHAR(300);
DECLARE @sql NVARCHAR(MAX);

WHILE (@i <= @total_count)
BEGIN

    SELECT @name = name
    FROM #temporal_tables
    WHERE id = @i;

    SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD Valid_From DATETIME2';
    EXEC sp_executesql @sql;

    SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD Valid_To DATETIME2';
    EXEC sp_executesql @sql;

    SET @sql
        = N'UPDATE CapsPay.' + @name
          + N' SET Valid_From = ''19000101 00:00:00.0000000'', Valid_To = ''99991231 23:59:59.9999999''';
    EXEC sp_executesql @sql;

    SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ALTER COLUMN Valid_From DATETIME2 NOT NULL';
    EXEC sp_executesql @sql;

    SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ALTER COLUMN Valid_To DATETIME2 NOT NULL';
    EXEC sp_executesql @sql;

    SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD PERIOD FOR SYSTEM_TIME(Valid_From, Valid_To)';
    EXEC sp_executesql @sql;

    SET @sql
        = N'ALTER TABLE CapsPay.' + @name + N' SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE=HIST.' + @name
          + N', DATA_CONSISTENCY_CHECK=ON))';
    EXEC sp_executesql @sql;

    SET @i = @i + 1;
END;

