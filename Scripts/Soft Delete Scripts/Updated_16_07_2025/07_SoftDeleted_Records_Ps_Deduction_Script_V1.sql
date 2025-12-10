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

-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 23 to 31)
-- 2.) Run step 1 to 5 in one go (Line no 37 to 232 )
-- 3.) if step 2 is sucess , please run 6 and 7 steps (Line no 239 to 365 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/

SELECT
    YEAR(ISNULL(Created_On, Updated_On)) AS Created_Year,
    Is_Deleted,
    COUNT(*)                             AS Record_Counts
FROM
    CapsPay.Ps_Deduction WITH (NOLOCK)
GROUP BY
    YEAR(ISNULL(Created_On, Updated_On)),
    Is_Deleted;

/*
2.) Run step 1 to 5 in one go.
*/

BEGIN TRY

    --1) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Day'))
    AND type IN ('TR','SQ','FN','TT','S', 'D', 'IT','SO','F', 'PK','P', 'U', 'TF','UQ','V')
    
    */

    --DF_Ps_Deduction_Is_Deleted

    EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Is_Deleted',
        'DF_Ps_Deduction_Bkp_Is_Deleted';


    --DF_Ps_Deduction_Is_Not_Taken
    EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Is_Not_Taken',
        'DF_Ps_Deduction_Bkp_Is_Not_Taken';

    --DF_Ps_Deduction_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Update_Count',
        'DF_Ps_Deduction_Bkp_Update_Count';


    --2) rename primary and Fk key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Ps_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment
    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment',
        'FK_Ps_Deduction_Bkp_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment';

    --FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund
    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund',
        'FK_Ps_Deduction_Bkp_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund';

    --FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet
    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet',
        'FK_Ps_Deduction_Bkp_Pay_Sheet_Id_Ps_Pay_Sheet';

    --PK_Ps_Deduction	
    EXEC sp_rename
        'CapsPay.PK_Ps_Deduction',
        'PK_Ps_Deduction_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Ps_Deduction',
        'Ps_Deduction_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Ps_Deduction]
        (
            [Ps_Deduction_Id]                  [BIGINT]         NOT NULL IDENTITY(97155, 1)NOT FOR REPLICATION,
            [Pay_Sheet_Id]                     [BIGINT]         NULL,
            [Eor_Employee_Garnishment_Id]      [INT]            NULL,
            [Eor_Employee_Minor_Trust_Fund_Id] [INT]            NULL,
            [Deduction_Date]                   [DATE]           NULL,
            [Amount]                           [DECIMAL](18, 2) NULL,
            [Calc_By]                          [VARCHAR](5)     COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Amount_Calculated_On]             [DECIMAL](18, 2) NULL,
            [Is_Not_Taken]                     [BIT]            NULL
                CONSTRAINT [DF_Ps_Deduction_Is_Not_Taken]
                    DEFAULT ((0)),
            [Is_Deleted]                       [BIT]            NULL
                CONSTRAINT [DF_Ps_Deduction_Is_Deleted]
                    DEFAULT ((0)),
            [Update_Count]                     [INT]            NULL
                CONSTRAINT [DF_Ps_Deduction_Update_Count]
                    DEFAULT ((0)),
            [Created_On]                       [DATETIME]       NULL,
            [Updated_On]                       [DATETIME]       NULL,
            [Updated_By]                       [INT]            NULL,
            [Work_Period]                      [INT]            NULL,
            [Ps_Deduction_Adjustment_From_Id]  [BIGINT]         NULL
        ) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Ps_Deduction]
    ADD
        CONSTRAINT [PK_Ps_Deduction]
        PRIMARY KEY CLUSTERED ([Ps_Deduction_Id]) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Ps_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment]
        FOREIGN KEY ([Eor_Employee_Garnishment_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id]);

    ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund]
        FOREIGN KEY ([Eor_Employee_Minor_Trust_Fund_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Eor_Employee_Minor_Trust_Fund_Id]);

    ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet]
        FOREIGN KEY ([Pay_Sheet_Id])
        REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id]);



    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Ps_Deduction ON;
    INSERT INTO CapsPay.Ps_Deduction
        (
            Ps_Deduction_Id,
            Pay_Sheet_Id,
            Eor_Employee_Garnishment_Id,
            Eor_Employee_Minor_Trust_Fund_Id,
            Deduction_Date,
            Amount,
            Calc_By,
            Amount_Calculated_On,
            Is_Not_Taken,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By,
            Work_Period,
            Ps_Deduction_Adjustment_From_Id
        )
                SELECT
                    psded.Ps_Deduction_Id,
                    psded.Pay_Sheet_Id,
                    psded.Eor_Employee_Garnishment_Id,
                    psded.Eor_Employee_Minor_Trust_Fund_Id,
                    psded.Deduction_Date,
                    psded.Amount,
                    psded.Calc_By,
                    psded.Amount_Calculated_On,
                    psded.Is_Not_Taken,
                    psded.Is_Deleted,
                    psded.Update_Count,
                    psded.Created_On,
                    psded.Updated_On,
                    psded.Updated_By,
                    psded.Work_Period,
                    psded.Ps_Deduction_Adjustment_From_Id
                FROM
                    CapsPay.Ps_Deduction_Bkp psded WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(psded.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(psded.Is_Deleted, 0) = 1
                                AND ISNULL(psded.Created_On, Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Ps_Deduction OFF;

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
             AND ISNULL(Created_On, Updated_On) < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Ps_Deduction_Bkp WITH (NOLOCK)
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
    CapsPay.Ps_Deduction WITH (NOLOCK);

--7) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON

CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Garnishment_Id_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted]
    ON [CapsPay].[Ps_Deduction]
    ([Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Is_Deleted], [Pay_Sheet_Id], [Amount])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id]
    ON [CapsPay].[Ps_Deduction] ([Eor_Employee_Minor_Trust_Fund_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted]
    ON [CapsPay].[Ps_Deduction] ([Eor_Employee_Minor_Trust_Fund_Id], [Is_Deleted])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted_Amount]
    ON [CapsPay].[Ps_Deduction] ([Is_Deleted], [Amount])
    INCLUDE ([Eor_Employee_Minor_Trust_Fund_Id], [Pay_Sheet_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount]
    ON [CapsPay].[Ps_Deduction] ([Is_Deleted], [Eor_Employee_Minor_Trust_Fund_Id], [Amount])
    INCLUDE ([Pay_Sheet_Id], [Ps_Deduction_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted]
    ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted])
    INCLUDE
    ([Amount],
     [Amount_Calculated_On],
     [Calc_By],
     [Deduction_Date],
     [Eor_Employee_Garnishment_Id],
     [Eor_Employee_Minor_Trust_Fund_Id],
     [Work_Period]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Amount]
    ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted], [Amount])
    INCLUDE ([Eor_Employee_Minor_Trust_Fund_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount]
    ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted], [Eor_Employee_Minor_Trust_Fund_Id], [Amount])
    INCLUDE ([Ps_Deduction_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted]
    ON [CapsPay].[Ps_Deduction] ([Is_Deleted])
    INCLUDE
    ([Pay_Sheet_Id],
     [Eor_Employee_Garnishment_Id],
     [Amount_Calculated_On],
     [Amount],
     [Eor_Employee_Minor_Trust_Fund_Id],
     [Ps_Deduction_Adjustment_From_Id]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

/*
 ----ROLLBACK plan
    DROP TABLE IF EXISTS capspay.Ps_Deduction


   -- rename table

    EXEC sp_rename

        'CapsPay.Ps_Deduction_Bkp',
         'Ps_Deduction';


--rename FK

    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Bkp_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment',
		 'FK_Ps_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment';

    --FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund
    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Bkp_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund',
		  'FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund';

    --FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet
    EXEC sp_rename
        'CapsPay.FK_Ps_Deduction_Bkp_Pay_Sheet_Id_Ps_Pay_Sheet',		
		'FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet';

--rename PK

  EXEC sp_rename
        'CapsPay.PK_Ps_Deduction_Bkp',
		  'PK_Ps_Deduction';


--rename DF


 EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Bkp_Is_Deleted',
		 'DF_Ps_Deduction_Is_Deleted';


    --DF_Ps_Deduction_Is_Not_Taken
    EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Bkp_Is_Not_Taken',
		 'DF_Ps_Deduction_Is_Not_Taken';

    --DF_Ps_Deduction_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Ps_Deduction_Bkp_Update_Count',
		
		'DF_Ps_Deduction_Update_Count';


 */