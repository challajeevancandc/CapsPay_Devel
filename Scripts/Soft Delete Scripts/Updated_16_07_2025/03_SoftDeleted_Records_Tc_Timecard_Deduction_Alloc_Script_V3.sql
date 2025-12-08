/*
1) rename primary and Fk key constaint
2) rename table
3) create table with primary key constaint and default constaint(no indexes)
4) insert data from backup table joined with temp table on id column
5) verify records count
6) create remaining indexes on the table
7) perform smoke testing
*/


-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 23 to 31)
-- 2.) Run step 1 to 4 in one go (Line no 38 to 193 )
-- 3.) if step 2 is sucess , please run 5th step (Line no 201 to 236 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/

SELECT
    YEAR(ISNULL(Created_On, Updated_On)) AS Created_Year,
    Is_Deleted,
    COUNT(*)                             AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Deduction_Alloc WITH (NOLOCK)
GROUP BY
    YEAR(ISNULL(Created_On, Updated_On)),
    Is_Deleted;

/*
2.) Run step 1 to 7 in one go.
*/


BEGIN TRY

    BEGIN TRAN movetablerecords;

    --1) rename primary and FK key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    -- FK_Tc_Timecard_Deduction_Alloc_Timecard_Deduction_Id_Tc_Timecard_Deduction
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Alloc_Timecard_Deduction_Id_Tc_Timecard_Deduction',
        'FK_Tc_Timecard_Deduction_Alloc_Bkp_Timecard_Deduction_Id_Tc_Timecard_Deduction';



    -- PK_Tc_Timecard_Deduction_Alloc
    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Deduction_Alloc',
        'PK_Tc_Timecard_Deduction_Alloc_Bkp';


    --2) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Deduction_Alloc',
        'Tc_Timecard_Deduction_Alloc_Bkp';


    --3) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc]
        (
            [Timecard_Deduction_Alloc_Id] [BIGINT]         NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
            [Timecard_Deduction_Id]       [BIGINT]         NULL,
            [Tk1_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]                     [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Calc_By]                     [VARCHAR](1)     COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Split_Units]                 [DECIMAL](20, 6) NOT NULL,
            [Split_Deduction]             [DECIMAL](20, 6) NOT NULL,
            [Is_Deleted]                  [SMALLINT]       NULL,
            [Created_On]                  [DATETIME]       NOT NULL,
            [Created_By]                  [INT]            NOT NULL,
            [Updated_On]                  [DATETIME]       NOT NULL,
            [Updated_By]                  [INT]            NOT NULL
        ) ON [PRIMARY];

    
    --4) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Deduction_Alloc ON;
    INSERT INTO CapsPay.Tc_Timecard_Deduction_Alloc
        (
            Timecard_Deduction_Alloc_Id,
            Timecard_Deduction_Id,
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
            Calc_By,
            Split_Units,
            Split_Deduction,
            Is_Deleted,
            Created_On,
            Created_By,
            Updated_On,
            Updated_By
        )
                SELECT
                    tcdall.Timecard_Deduction_Alloc_Id,
                    tcdall.Timecard_Deduction_Id,
                    tcdall.Tk1_Val,
                    tcdall.Tk2_Val,
                    tcdall.Tk3_Val,
                    tcdall.Tk4_Val,
                    tcdall.Tk5_Val,
                    tcdall.Tk6_Val,
                    tcdall.Tk7_Val,
                    tcdall.Tk8_Val,
                    tcdall.Tk9_Val,
                    tcdall.Tk10_Val,
                    tcdall.Calc_By,
                    tcdall.Split_Units,
                    tcdall.Split_Deduction,
                    tcdall.Is_Deleted,
                    tcdall.Created_On,
                    tcdall.Created_By,
                    tcdall.Updated_On,
                    tcdall.Updated_By
                FROM
                    CapsPay.Tc_Timecard_Deduction_Alloc_Bkp tcdall WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tcdall.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tcdall.Is_Deleted, 0) = 1
                                AND ISNULL(tcdall.Created_On, tcdall.Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Deduction_Alloc OFF;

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
3.) if step 2 is sucess , please run 5th step.
*/

--5) verify records count

SELECT
    'query1' AS queryType,
    CASE
        WHEN Is_Deleted = 1
             AND ISNULL(Created_On, Updated_On) < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Timecard_Deduction_Alloc_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND ISNULL(Created_On, Updated_On) < DATEADD(YEAR, -1, GETDATE())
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
    CapsPay.Tc_Timecard_Deduction_Alloc WITH (NOLOCK);


	--6) creating constraints

ALTER TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc]
    ADD
        CONSTRAINT [PK_Tc_Timecard_Deduction_Alloc]
        PRIMARY KEY CLUSTERED ([Timecard_Deduction_Alloc_Id]) ON [PRIMARY];

ALTER TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Alloc_Timecard_Deduction_Id_Tc_Timecard_Deduction]
        FOREIGN KEY ([Timecard_Deduction_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Deduction_Id]);

/*
----ROLLBACK plan
DROP TABLE IF EXISTS CapsPay.Tc_Timecard_Deduction_Alloc


--Rename table
 EXEC sp_rename

     'CapsPay.Tc_Timecard_Deduction_Alloc_Bkp',
     'Tc_Timecard_Deduction_Alloc';

--rename FK
EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Alloc_Bkp_Timecard_Deduction_Id_Tc_Timecard_Deduction',
        
		  'FK_Tc_Timecard_Deduction_Alloc_Timecard_Deduction_Id_Tc_Timecard_Deduction';


--rename PK

    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Deduction_Alloc_Bkp',
         'PK_Tc_Timecard_Deduction_Alloc';

*/