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
    YEAR(ISNULL(Created_On, Updated_On)) AS Created_Year,
    Is_Deleted,
    COUNT(*)                             AS Record_Counts
FROM
    CapsPay.Pa_Batch_Billing WITH (NOLOCK)
GROUP BY
    YEAR(ISNULL(Created_On, Updated_On)),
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

    --DF_Pa_Batch_Billing_Is_Deleted
    EXEC sp_rename
        'CapsPay.DF_Pa_Batch_Billing_Is_Deleted',
        'DF_Pa_Batch_Billing_Bkp_Is_Deleted';

    --DF_Pa_Batch_Billing_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Pa_Batch_Billing_Update_Count',
        'DF_Pa_Batch_Billing_Bkp_Update_Count';


    --2) rename primary and Fk key constaint

    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
			AND type IN ('PK');
    
			*/

    --FK_Pa_Batch_Billing_Fee_Type_Id_Cf_Fee_Type
    EXEC sp_rename
        'CapsPay.FK_Pa_Batch_Billing_Fee_Type_Id_Cf_Fee_Type',
        'FK_Pa_Batch_Billing_Bkp_Fee_Type_Id_Cf_Fee_Type';


    --FK_Pa_Batch_Billing_Batch_Id_Pa_Batch
    EXEC sp_rename
        'CapsPay.FK_Pa_Batch_Billing_Batch_Id_Pa_Batch',
        'FK_Pa_Batch_Billing_Bkp_Batch_Id_Pa_Batch';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename
        'CapsPay.PK_Pa_Batch_Billing',
        'PK_Pa_Batch_Billing_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Pa_Batch_Billing',
        'Pa_Batch_Billing_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Pa_Batch_Billing]
        (
            [Batch_Billing_Id] [INT]            NOT NULL IDENTITY(14657, 1)NOT FOR REPLICATION,
            [Batch_Id]         [BIGINT]         NULL,
            [Fee_Type_Id]      [INT]            NULL,
            [Amount]           [DECIMAL](18, 2) NULL,
            [Calc_By]          [VARCHAR](5)     COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk1_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]         [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Description]      [VARCHAR](255)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]       [BIT]            NULL
                CONSTRAINT [DF_Pa_Batch_Billing_Is_Deleted]
                    DEFAULT ((0)),
            [Update_Count]     [INT]            NULL
                CONSTRAINT [DF_Pa_Batch_Billing_Update_Count]
                    DEFAULT ((0)),
            [Created_On]       [DATETIME]       NULL,
            [Updated_On]       [DATETIME]       NULL,
            [Updated_By]       [INT]            NULL
        ) ON [PRIMARY];




    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Pa_Batch_Billing ON;
    INSERT INTO CapsPay.Pa_Batch_Billing
        (
            Batch_Billing_Id,
            Batch_Id,
            Fee_Type_Id,
            Amount,
            Calc_By,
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
            Description,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By
        )
                SELECT
                    pab.Batch_Billing_Id,
                    pab.Batch_Id,
                    pab.Fee_Type_Id,
                    pab.Amount,
                    pab.Calc_By,
                    pab.Tk1_Val,
                    pab.Tk2_Val,
                    pab.Tk3_Val,
                    pab.Tk4_Val,
                    pab.Tk5_Val,
                    pab.Tk6_Val,
                    pab.Tk7_Val,
                    pab.Tk8_Val,
                    pab.Tk9_Val,
                    pab.Tk10_Val,
                    pab.Description,
                    pab.Is_Deleted,
                    pab.Update_Count,
                    pab.Created_On,
                    pab.Updated_On,
                    pab.Updated_By
                FROM
                    CapsPay.Pa_Batch_Billing_Bkp pab WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(pab.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(pab.Is_Deleted, 0) = 1
                                AND ISNULL(pab.Created_On, pab.updated_on) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Pa_Batch_Billing OFF;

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
             AND ISNULL(Created_On, updated_on) < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Pa_Batch_Billing_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND ISNULL(Created_On, updated_on) < DATEADD(YEAR, -1, GETDATE())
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
    CapsPay.Pa_Batch_Billing WITH (NOLOCK);

--7) createing constraints

ALTER TABLE [CapsPay].[Pa_Batch_Billing]
ADD
    CONSTRAINT [PK_Pa_Batch_Billing]
    PRIMARY KEY CLUSTERED ([Batch_Billing_Id]) ON [PRIMARY];

ALTER TABLE [CapsPay].[Pa_Batch_Billing] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pa_Batch_Billing_Batch_Id_Pa_Batch]
    FOREIGN KEY ([Batch_Id])
    REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id]);

ALTER TABLE [CapsPay].[Pa_Batch_Billing] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pa_Batch_Billing_Fee_Type_Id_Cf_Fee_Type]
    FOREIGN KEY ([Fee_Type_Id])
    REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id]);



--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Batch_Id_Is_Deleted]
    ON [CapsPay].[Pa_Batch_Billing] ([Batch_Id], [Is_Deleted])
    INCLUDE
    ([Amount],
     [Calc_By],
     [Description],
     [Fee_Type_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Fee_Type_Id_Is_Deleted]
    ON [CapsPay].[Pa_Batch_Billing] ([Fee_Type_Id], [Is_Deleted])
    INCLUDE ([Amount], [Batch_Id], [Calc_By], [Description])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Is_Deleted]
    ON [CapsPay].[Pa_Batch_Billing] ([Is_Deleted])
    INCLUDE
    ([Amount],
     [Batch_Id],
     [Calc_By],
     [Description],
     [Fee_Type_Id],
     [Batch_Billing_Id],
     [Updated_On],
     [Updated_By],
     [Created_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

/*
  ----ROLLBACK plan
    DROP TABLE IF EXISTS capspay.Pa_Batch_Billing


   -- rename table

    EXEC sp_rename

        'CapsPay.Pa_Batch_Billing_Bkp',
        'Pa_Batch_Billing';

--rename FK

 EXEC sp_rename
        'CapsPay.FK_Pa_Batch_Billing_Bkp_Fee_Type_Id_Cf_Fee_Type',
		 'FK_Pa_Batch_Billing_Fee_Type_Id_Cf_Fee_Type';


    --FK_Pa_Batch_Billing_Batch_Id_Pa_Batch
    EXEC sp_rename
        'CapsPay.FK_Pa_Batch_Billing_Bkp_Batch_Id_Pa_Batch',
		 'FK_Pa_Batch_Billing_Batch_Id_Pa_Batch';


--rename PK

   EXEC sp_rename
        'CapsPay.PK_Pa_Batch_Billing_Bkp',
		 'PK_Pa_Batch_Billing';


--rename DF

EXEC sp_rename
        'CapsPay.DF_Pa_Batch_Billing_Bkp_Is_Deleted',
		 'DF_Pa_Batch_Billing_Is_Deleted';

    --DF_Pa_Batch_Billing_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Pa_Batch_Billing_Bkp_Update_Count',
		 'DF_Pa_Batch_Billing_Update_Count';


*/