DECLARE @sql1 NVARCHAR(MAX),
        @sql2 NVARCHAR(MAX),
        @tablecount INT,
        @i INT = 1,
        @tablename VARCHAR(1000);

DROP TABLE IF EXISTS #pk;
SELECT tc.CONSTRAINT_TYPE,
       cu.COLUMN_NAME,
       cu.TABLE_NAME
INTO #pk
FROM INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE cu
    JOIN INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
        ON tc.CONSTRAINT_NAME = cu.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_TYPE = 'primary key';

DROP TABLE IF EXISTS #tables;
CREATE TABLE #tables
(
    id INT IDENTITY(1, 1),
    table_name VARCHAR(1000)
);

INSERT INTO #tables
(
    table_name
)
SELECT a.tablename
FROM
(
    SELECT DISTINCT
           name AS tablename
    FROM sys.tables
    WHERE history_table_id IS NOT NULL
    UNION ALL
    SELECT DISTINCT
           OBJECT_NAME(parent_id)
    FROM sys.triggers
    WHERE name NOT IN ( 'utrig_Work_List_History', 'utrig_cc_project', 'utrig_vacation_accrual_employee' )
) AS a;

SELECT @tablecount = COUNT(*)
FROM #tables;

WHILE (@i <= @tablecount)
BEGIN

    SELECT @tablename = table_name
    FROM #tables
    WHERE id = @i;

    SELECT @sql1
        = N'CREATE TRIGGER ' + c.TABLE_SCHEMA + N'.utrig_' + c.TABLE_NAME + CHAR(10) + N' ON ' + c.TABLE_SCHEMA + N'.'
          + c.TABLE_NAME + CHAR(10) + N' AFTER UPDATE ' + CHAR(10) + N'AS ' + CHAR(10) + N'BEGIN ' + CHAR(10)
          + N' INSERT into Caps_Pay_Payroll_History.HIST.' + c.TABLE_NAME + N'(' +
    (
        SELECT STRING_AGG(ic.COLUMN_NAME, ' , ')
        FROM INFORMATION_SCHEMA.COLUMNS ic
        WHERE ic.TABLE_NAME = c.TABLE_NAME
              AND ic.TABLE_SCHEMA = c.TABLE_SCHEMA
    )     + N')' + CHAR(10) +
    (
        SELECT 'SELECT ' + STRING_AGG('dd.' + ic.COLUMN_NAME, ' , ')
        FROM INFORMATION_SCHEMA.COLUMNS ic
        WHERE ic.TABLE_NAME = c.TABLE_NAME
              AND ic.TABLE_SCHEMA = c.TABLE_SCHEMA
    )     + CHAR(10) + N'FROM Inserted id ' + CHAR(10) + N' INNER JOIN Deleted dd ON id.' +
    (
        SELECT pk.COLUMN_NAME FROM #pk pk WHERE pk.TABLE_NAME = c.TABLE_NAME
    )     + N' = dd.' +
    (
        SELECT pk.COLUMN_NAME FROM #pk pk WHERE pk.TABLE_NAME = c.TABLE_NAME
    )
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
    WHERE CONSTRAINT_TYPE = 'Primary Key'
          AND c.TABLE_NAME = @tablename
    ORDER BY TABLE_NAME;


    SELECT @sql2
        =
    (
        SELECT ' WHERE (' + CHAR(10)
               +
    (
        SELECT STRING_AGG(
                             'ISNULL(id.' + c.COLUMN_NAME + ', '
                             + IIF(
                               c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time',
                                                'varchar'
                                              ),
                                   '''''',
                                   '0') + ') != ' + 'ISNULL(dd.' + c.COLUMN_NAME + ', '
                             + IIF(
                               c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time',
                                                'varchar'
                                              ),
                                   '''''',
                                   '0') + ') ' + CHAR(10),
                             ' OR '
                         )
        FROM INFORMATION_SCHEMA.COLUMNS c
        WHERE c.TABLE_NAME = @tablename
              AND c.TABLE_SCHEMA != 'HIST'
              AND NOT EXISTS
    (
        SELECT 1
        FROM #pk pk
        WHERE pk.TABLE_NAME = c.TABLE_NAME
              AND pk.COLUMN_NAME = c.COLUMN_NAME
    )
    )
    ) + N')' + CHAR(10) + N'END'
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
    WHERE CONSTRAINT_TYPE = 'Primary Key'
          AND c.TABLE_NAME = @tablename
    ORDER BY TABLE_NAME;

    --SELECT @sql1
    --SELECT @sql2
    PRINT '-----------------------------' + @tablename + ' script start-----------------------------' + CHAR(10)
          + CHAR(10);

    PRINT @sql1 + @sql2 + CHAR(10) + 'GO' + CHAR(10);

    PRINT '-----------------------------' + @tablename + ' script end-----------------------------' + CHAR(10)
          + CHAR(10);

    SET @i = @i + 1;
END;