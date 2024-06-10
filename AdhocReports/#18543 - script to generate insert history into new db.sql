SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @sql1 NVARCHAR(MAX),
        @sql2 NVARCHAR(MAX),
        @i INT = 1,
        @c INT;

DROP TABLE IF EXISTS #tables;
CREATE TABLE #tables
(
    id INT IDENTITY(1, 1),
    tablename VARCHAR(100)
);

INSERT INTO #tables
SELECT t.name AS tablename
FROM sys.tables t
WHERE SCHEMA_NAME(t.schema_id) = 'CapsPay'
      AND t.history_table_id IS NOT NULL;



SELECT @c = COUNT(*)
FROM #tables;

PRINT 'SET NOCOUNT ON;';
PRINT 'GO';

WHILE (@i <= @c)
BEGIN

    SELECT @sql1
        = N'Insert Into Caps_Pay_Payroll_History.HIST.' + t.name + N'('
          + STRING_AGG(IIF(c.name LIKE '%-%', '[' + c.name + ']', c.name), ', ') + N')',
           @sql2
               = N' SELECT ' + STRING_AGG(IIF(c.name LIKE '%-%', '[' + c.name + ']', c.name), ', ') + N' From HIST.'
                 + t.name + CHAR(10) + N'GO'
    FROM sys.tables t
        JOIN #tables tp
            ON t.name = tp.tablename
               AND tp.id = @i
        JOIN sys.columns c
            ON c.object_id = t.object_id
    WHERE SCHEMA_NAME(t.schema_id) = 'CapsPay'
          AND t.history_table_id IS NOT NULL
          AND c.name NOT IN ( 'Valid_From', 'Valid_To' )
    GROUP BY t.name;

    PRINT @sql1 + @sql2;

    SET @i = @i + 1;

END;

/*
manually generate below tables
aa_bank

*/