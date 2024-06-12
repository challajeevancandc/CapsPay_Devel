SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [TRIGERS]
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @controls VARCHAR(MAX),
            @sql1 VARCHAR(MAX),
            @sql2 VARCHAR(MAX),
            @sql3 VARCHAR(MAX),
            @sql4 VARCHAR(MAX),
            @sql5 VARCHAR(MAX),
            @sql6 VARCHAR(MAX),
            @sql7 VARCHAR(MAX),
            @tablecount INT,
            @i INT = 1,
            @tablename VARCHAR(1000),
            @triggername VARCHAR(4000);
    DROP TABLE IF EXISTS #pk;
    SELECT tc.CONSTRAINT_TYPE,
           cu.COLUMN_NAME,
           cu.TABLE_NAME
    INTO #pk
    FROM INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE cu
        JOIN INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
            ON tc.CONSTRAINT_NAME = cu.CONSTRAINT_NAME
    WHERE tc.CONSTRAINT_TYPE = 'primary key';


    DELETE FROM #pk
    WHERE TABLE_NAME = 'Ps_Eor_Tax'
          AND COLUMN_NAME = 'Updated_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Rp_Report_Audit'
          AND COLUMN_NAME = 'Created_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Tc_Fringe'
          AND COLUMN_NAME = 'Updated_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Tc_Timecard_Billing_Fee'
          AND COLUMN_NAME = 'Updated_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Tc_Timecard_Billing_Tax'
          AND COLUMN_NAME = 'Updated_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Tc_Timecard_Gross'
          AND COLUMN_NAME = 'Created_On';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'vi_interface_employee'
          AND COLUMN_NAME = 'idinterface_employee';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'vi_interface_occ_code_map'
          AND COLUMN_NAME = 'Contract_Id';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Locations_Counties'
          AND COLUMN_NAME = 'county_id';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Locations_Multicountyzips'
          AND COLUMN_NAME = 'county_id';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Locations_Multicountyzips'
          AND COLUMN_NAME = 'state_id';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Locations_Zipcodes'
          AND COLUMN_NAME = 'gnis';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Taxes_Files'
          AND COLUMN_NAME = 'name';
    DELETE FROM #pk
    WHERE TABLE_NAME = 'Symmetry_Taxes_Oh_School_Multicounty'
          AND COLUMN_NAME = 'countyid';

    DROP TABLE IF EXISTS #duppk;
    SELECT TABLE_NAME
    INTO #duppk
    FROM #pk
    GROUP BY TABLE_NAME
    HAVING COUNT(*) > 1;

    --SELECT pk.*
    --FROM #duppk dpk
    --JOIN #pk pk ON pk.TABLE_NAME = dpk.TABLE_NAME
    --ORDER BY dpk.TABLE_NAME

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
        WHERE type = 'U'
              --AND name ='Tc_Timecard_Day'
              AND
              (
                  @tablename IS NULL
                  OR name = @tablename
              )
    ) AS a;

    SELECT @tablecount = COUNT(*)
    FROM #tables;

    WHILE (@i <= @tablecount)
    BEGIN
        SET @controls = '';
        SET @sql1 = '';
        SET @sql2 = '';
        SET @sql3 = '';
        SET @sql4 = '';
        SET @sql5 = '';
        SET @sql6 = '';
        SET @sql7 = '';
        SELECT @tablename = table_name
        FROM #tables
        WHERE id = @i;

        SELECT @triggername = N'.utrig_' + c.TABLE_NAME,
               @sql1
                   = N'CREATE TRIGGER ' + c.TABLE_SCHEMA + N'.utrig_' + c.TABLE_NAME + CHAR(10) + N' ON '
                     + c.TABLE_SCHEMA + N'.' + c.TABLE_NAME + CHAR(10) + N' AFTER UPDATE ' + CHAR(10) + N'AS '
                     + CHAR(10) + N'BEGIN ' + CHAR(10) + 'SET NOCOUNT ON' + CHAR(10)
                     + N' INSERT into Caps_Pay_Payroll_History.HIST.' + c.TABLE_NAME + N'('
                     + (STUFF(
                        (
                            SELECT ',' + ic.COLUMN_NAME
                            FROM INFORMATION_SCHEMA.COLUMNS ic
                            WHERE ic.TABLE_NAME = c.TABLE_NAME
                                  AND ic.TABLE_SCHEMA = c.TABLE_SCHEMA
                            ORDER BY ic.ORDINAL_POSITION
                            FOR XML PATH('')
                        ),
                        1,
                        1,
                        ''
                             )
                       ) + N')' + CHAR(10)
                     + ('SELECT '
                        + STUFF(
                          (
                              SELECT ', dd.' + ic.COLUMN_NAME
                              FROM INFORMATION_SCHEMA.COLUMNS ic
                              WHERE ic.TABLE_NAME = c.TABLE_NAME
                                    AND ic.TABLE_SCHEMA = c.TABLE_SCHEMA
                              ORDER BY ic.ORDINAL_POSITION
                              FOR XML PATH('')
                          ),
                          1,
                          1,
                          ''
                               )
                       ) + CHAR(10) + N'FROM Inserted id ' + CHAR(10) + N' INNER JOIN Deleted dd ON id.' +
        (
            SELECT pk.COLUMN_NAME FROM #pk pk WHERE pk.TABLE_NAME = c.TABLE_NAME
        )            + N' = dd.' +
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
            SELECT N' WHERE ('
                   +
        (
            SELECT STUFF(
        (
            SELECT ' OR ISNULL(id.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ')!=ISNULL(dd.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ') '
            FROM INFORMATION_SCHEMA.COLUMNS c
            WHERE c.TABLE_NAME = @tablename
                  AND c.TABLE_SCHEMA != 'HIST'
                  AND c.ORDINAL_POSITION < 50
                  AND NOT EXISTS
        (
            SELECT 1
            FROM #pk pk
            WHERE pk.TABLE_NAME = c.TABLE_NAME
                  AND pk.COLUMN_NAME = c.COLUMN_NAME
        )
            ORDER BY c.ORDINAL_POSITION
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'),
        1       ,
        4       ,
        ''
                        )
        )
            FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
            WHERE CONSTRAINT_TYPE = 'Primary Key'
                  AND c.TABLE_NAME = @tablename
        );


        SELECT @sql3
            = ' OR '
              +
        (
            SELECT STUFF(
        (
            SELECT ' OR ISNULL(id.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ')!=ISNULL(dd.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ') '
            FROM INFORMATION_SCHEMA.COLUMNS c
            WHERE c.TABLE_NAME = @tablename
                  AND c.TABLE_SCHEMA != 'HIST'
                  AND c.ORDINAL_POSITION >= 50
                  AND c.ORDINAL_POSITION < 100
                  AND NOT EXISTS
        (
            SELECT 1
            FROM #pk pk
            WHERE pk.TABLE_NAME = c.TABLE_NAME
                  AND pk.COLUMN_NAME = c.COLUMN_NAME
        )
            ORDER BY c.ORDINAL_POSITION
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'),
        1       ,
        4       ,
        ''
                        )
        )
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
        WHERE CONSTRAINT_TYPE = 'Primary Key'
              AND c.TABLE_NAME = @tablename;

        SELECT @sql4
            = ' OR '
              +
        (
            SELECT STUFF(
        (
            SELECT ' OR ISNULL(id.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ')!=ISNULL(dd.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ') '
            FROM INFORMATION_SCHEMA.COLUMNS c
            WHERE c.TABLE_NAME = @tablename
                  AND c.TABLE_SCHEMA != 'HIST'
                  AND c.ORDINAL_POSITION >= 100
                  AND c.ORDINAL_POSITION < 150
                  AND NOT EXISTS
        (
            SELECT 1
            FROM #pk pk
            WHERE pk.TABLE_NAME = c.TABLE_NAME
                  AND pk.COLUMN_NAME = c.COLUMN_NAME
        )
            ORDER BY c.ORDINAL_POSITION
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'),
        1       ,
        4       ,
        ''
                        )
        )
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
        WHERE CONSTRAINT_TYPE = 'Primary Key'
              AND c.TABLE_NAME = @tablename;

        SELECT @sql5
            = ' OR '
              +
        (
            SELECT STUFF(
        (
            SELECT ' OR ISNULL(id.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ')!=ISNULL(dd.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ') '
            FROM INFORMATION_SCHEMA.COLUMNS c
            WHERE c.TABLE_NAME = @tablename
                  AND c.TABLE_SCHEMA != 'HIST'
                  AND c.ORDINAL_POSITION >= 150
                  AND c.ORDINAL_POSITION < 200
                  AND NOT EXISTS
        (
            SELECT 1
            FROM #pk pk
            WHERE pk.TABLE_NAME = c.TABLE_NAME
                  AND pk.COLUMN_NAME = c.COLUMN_NAME
        )
            ORDER BY c.ORDINAL_POSITION
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'),
        1       ,
        4       ,
        ''
                        )
        )
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
        WHERE CONSTRAINT_TYPE = 'Primary Key'
              AND c.TABLE_NAME = @tablename;

        SELECT @sql6
            = ' OR '
              +
        (
            SELECT STUFF(
        (
            SELECT ' OR ISNULL(id.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ')!=ISNULL(dd.' + c.COLUMN_NAME + ', '
                   + IIF(
                     c.DATA_TYPE IN ( 'char', 'date', 'datetime', 'datetime2', 'nvarchar', 'text', 'time', 'varchar' ),
                         '''''',
                         '0') + ') '
            FROM INFORMATION_SCHEMA.COLUMNS c
            WHERE c.TABLE_NAME = @tablename
                  AND c.TABLE_SCHEMA != 'HIST'
                  AND c.ORDINAL_POSITION >= 200
                  AND NOT EXISTS
        (
            SELECT 1
            FROM #pk pk
            WHERE pk.TABLE_NAME = c.TABLE_NAME
                  AND pk.COLUMN_NAME = c.COLUMN_NAME
        )
            ORDER BY c.ORDINAL_POSITION
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'),
        1       ,
        4       ,
        ''
                        )
        )
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
        WHERE CONSTRAINT_TYPE = 'Primary Key'
              AND c.TABLE_NAME = @tablename;

        SET @sql7 = N')' + CHAR(10) + N'END';
        SET @controls
            = 'SET ANSI_NULLS ON' + CHAR(10) + 'GO' + CHAR(10) + 'SET QUOTED_IDENTIFIER ON' + CHAR(10) + 'GO';


        IF @sql1 != ''
        BEGIN

            PRINT @controls;
            PRINT @sql1;
            PRINT @sql2;
            PRINT @sql3;
            PRINT @sql4;
            PRINT @sql5;
            PRINT @sql6;
            PRINT @sql7;
            PRINT CHAR(5);
            PRINT 'GO';
        --PRINT CHAR(10);
        END;



        SET @i = @i + 1;
    END;
END;