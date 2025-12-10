/*
		1) rename default constraints
		2) rename primary and Fk key constaint
		3) rename table
		4) create table with primary key constaint and default constaint(no indexes)
		5) insert data from backup table joined with temp table on id column
		6) verify records count
		7) create remaining indexes on the table
		8) perform smoke testing
		*/


-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 24 to 32)
-- 2.) Run step 1 to 5 in one go (Line no 38 to 484 )
-- 3.) if step 2 is sucess , please run 6 and 7 steps (Line no 492 to 833 )

/*
		1.) provide a screen shot of below query results before running the script in reespetive instance.
		*/

SELECT
    YEAR(Updated_On) AS Created_Year,
    Is_Deleted,
    COUNT(*)         AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Header_Tk WITH (NOLOCK)
GROUP BY
    YEAR(Updated_On),
    Is_Deleted;

/*
		2.) Run step 1 to 5 in one go.
		*/

BEGIN TRY

    BEGIN TRAN movetablerecords;

    --1) rename default constraints
    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Day'))
			AND type IN ('TR','SQ','FN','TT','S', 'D', 'IT','SO','F', 'PK','P', 'U', 'TF','UQ','V')
    
			*/

    --2) rename primary and Fk key constaint

    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
			AND type IN ('PK');
    
			*/

    --FK_Tc_Timecard_Header_Tk_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Tk_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Header_Tk_Bkp_Timecard_Header_Id_Tc_Timecard_Header';



    --PK_Tc_Timecard_Header_Tk
    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Header_Tk',
        'PK_Tc_Timecard_Header_Tk_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Header_Tk',
        'Tc_Timecard_Header_Tk_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Header_Tk]
        (
            [Timecard_Header_Tk_Id] [BIGINT]      NOT NULL IDENTITY(2631009, 1)NOT FOR REPLICATION,
            [Timecard_Header_Id]    [BIGINT]      NULL,
            [Tk1_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]               [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]              [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]            [SMALLINT]    NULL,
            [Update_Count]          [INT]         NULL,
            [Updated_On]            [DATETIME]    NULL,
            [Updated_By]            [INT]         NULL
        ) ON [PRIMARY];





    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Header_Tk ON;
    INSERT INTO CapsPay.Tc_Timecard_Header_Tk
        (
            Timecard_Header_Tk_Id,
            Timecard_Header_Id,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By
        )
                SELECT
                    tchtk.Timecard_Header_Tk_Id,
                    tchtk.Timecard_Header_Id,
                    tchtk.Tk1_Val,
                    tchtk.Tk2_Val,
                    tchtk.Tk3_Val,
                    tchtk.Tk4_Val,
                    tchtk.Tk5_Val,
                    tchtk.Tk6_Val,
                    tchtk.Tk7_Val,
                    tchtk.Tk8_Val,
                    tchtk.Tk9_Val,
                    tchtk.Tk10_Val,
                    tchtk.Is_Deleted,
                    tchtk.Update_Count,
                    tchtk.Updated_On,
                    tchtk.Updated_By
                FROM
                    CapsPay.Tc_Timecard_Header_Tk_Bkp tchtk WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tchtk.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tchtk.Is_Deleted, 0) = 1
                                AND tchtk.updated_on >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Header_Tk OFF;

    COMMIT TRAN movetablerecords;
END TRY
BEGIN CATCH

    ROLLBACK TRAN movetablerecords;

    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    SET @ErrorMessage
        = CONCAT(
                    'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                    ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                );
    SET @ErrorSeverity = ERROR_SEVERITY();
    SET @ErrorState = ERROR_STATE();

    RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);

END CATCH;

/*
		3.) if step 2 is sucess , please run 6 and 7 steps.
		*/

--6) verify records count

SELECT
    'query1' AS queryType,
    CASE
        WHEN Is_Deleted = 1
             AND updated_on < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Timecard_Header_Tk_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND updated_on < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END
UNION ALL
SELECT
    'query2' AS queryType,
    'Moved Records',
    COUNT(*)
FROM
    CapsPay.Tc_Timecard_Header_Tk WITH (NOLOCK);

--7) createing constraints


ALTER TABLE [CapsPay].[Tc_Timecard_Header_Tk]
ADD
    CONSTRAINT [PK_Tc_Timecard_Header_Tk]
    PRIMARY KEY CLUSTERED ([Timecard_Header_Tk_Id]) ON [PRIMARY];

ALTER TABLE [CapsPay].[Tc_Timecard_Header_Tk] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Timecard_Header_Tk_Timecard_Header_Id_Tc_Timecard_Header]
    FOREIGN KEY ([Timecard_Header_Id])
    REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);



--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Tk_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header_Tk] ([Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Tk2_Val])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header_Tk]
    ([Timecard_Header_Id],
     [Is_Deleted],
     [Tk1_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Tk10_Val]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

/*

----ROLLBACK plan
    DROP TABLE IF EXISTS capspay.Tc_Timecard_Header_Tk

   -- rename table

    EXEC sp_rename
     'CapsPay.Tc_Timecard_Header_Tk_Bkp',
     'Tc_Timecard_Header_Tk';

--rename FK
 EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Tk_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		 'FK_Tc_Timecard_Header_Tk_Timecard_Header_Id_Tc_Timecard_Header';

--rename PK

    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Header_Tk_Bkp',		
		'PK_Tc_Timecard_Header_Tk';

*/






