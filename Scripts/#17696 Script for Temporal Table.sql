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
('Symmetry_Taxes_Version'),
('Symmetry_Taxes_Tax_Info'),
('Symmetry_Taxes_Tax_Locals'),
('Symmetry_Taxes_State_Parms')



DECLARE @total_count INT =
        (
            SELECT COUNT(*)FROM #temporal_tables
        );
DECLARE @i INT = 1;
DECLARE @name VARCHAR(300);
DECLARE @sql NVARCHAR(MAX);


BEGIN TRY	
    BEGIN TRAN temp;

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

    COMMIT TRAN temp;
END TRY
BEGIN CATCH
    ROLLBACK TRAN temp;
    THROW;
END CATCH;
