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
('Pr_Tax_Non_Symmetry_Location'),
('Pr_Tax_Payment'),
('Pr_Tax_States'),
('Pr_Tax_States_Non_Res_Cert'),
('Pr_Tax_Type'),
('Pr_Tax_Type_Rate'),
('Pr_Vendor'),
('Pr_W2_Code'),
('Sag_Xml_Contract_Type'),
('Su_Hire_Location'),
('Su_Holiday_Date'),
('Su_Holiday_Def'),
('Su_Location'),
('Su_Lookup'),
('Su_Minor_Trust'),
('Su_Paytype_Mapping'),
('Su_Tax_Rate'),
('Su_Tracking_Key_Set'),
('Su_Work_Status'),
('Su_Work_Zone'),
('Sys_Iso_Country'),
('Sys_Printer'),
('Sys_Security_Department'),
('Sys_Security_Question'),
('Sys_Security_Role'),
('Sys_Security_Role_Securable'),
('Sys_Security_Securable'),
('Sys_Security_Securable_API_URL'),
('Sys_Security_Titles'),
('Sys_Security_User_Role'),
('Sys_System_Status'),
('Tc_Timecard_Punch'),
('Tc_Timecard_Type');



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

