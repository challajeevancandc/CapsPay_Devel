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
-- 2.) Run step 1 to 5 in one go (Line no 38 to 316 )
-- 3.) if step 2 is sucess , please run 6 ,7 and 8 steps (Line no 325 to 679 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/

SELECT
    YEAR(ISNULL(Created_On, Updated_On)) AS Created_Year,
    Is_Deleted,
    COUNT(*)                             AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Deduction WITH (NOLOCK)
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

    --DF_Tc_Timecard_Deduction_Amount
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Amount',
        'DF_Tc_Timecard_Deduction_Bkp_Amount';

    --DF_Tc_Timecard_Deduction_Is_Not_Taken
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Is_Not_Taken',
        'DF_Tc_Timecard_Deduction_Bkp_Is_Not_Taken';

    --DF_Tc_Timecard_Deduction_Is_One_Time_Deduction
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Is_One_Time_Deduction',
        'DF_Tc_Timecard_Deduction_Bkp_Is_One_Time_Deduction';

    --DF_Tc_Timecard_Deduction_Zero_Net
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Zero_Net',
        'DF_Tc_Timecard_Deduction_Bkp_Zero_Net';

    --DF_Tc_Timecard_Deduction_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Update_Count',
        'DF_Tc_Timecard_Deduction_Bkp_Update_Count';

    --DF_Tc_Timecard_Deduction_Is_Deleted
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Deduction_Is_Deleted',
        'DF_Tc_Timecard_Deduction_Bkp_Is_Deleted';


    --2) rename primary and FK key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Deduction_Bkp_Timecard_Header_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction',
        'FK_Tc_Timecard_Deduction_Bkp_Batch_Deduction_Id_Pa_Batch_Deduction';

    --FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type',
        'FK_Tc_Timecard_Deduction_Bkp_Deduction_Type_Id_Pr_Deduction_Type';

    --FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction',
        'FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction';


    --FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment',
        'FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment';

    --FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund	
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund',
        'FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund';

    --FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor',
        'FK_Tc_Timecard_Deduction_Bkp_Pr_Vendor_Id_Pr_Vendor';

    --FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction	
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction',
        'FK_Tc_Timecard_Deduction_Bkp_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction';

    -- PK_Tc_Timecard_Deduction
    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Deduction',
        'PK_Tc_Timecard_Deduction_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Deduction',
        'Tc_Timecard_Deduction_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Deduction]
        (
            [Timecard_Deduction_Id]            [BIGINT]         NOT NULL IDENTITY(4163889, 1)NOT FOR REPLICATION,
            [Timecard_Header_Id]               [BIGINT]         NULL,
            [Deduction_Type_Id]                [INT]            NULL,
            [Eor_Employee_Deduction_Id]        [INT]            NULL,
            [Union_Contract_Deduction_Id]      [INT]            NULL,
            [Batch_Deduction_Id]               [SMALLINT]       NULL,
            [Eor_Employee_Garnishment_Id]      [INT]            NULL,
            [Eor_Employee_Minor_Trust_Fund_Id] [INT]            NULL,
            [Client_Prod_Job_Num_Id]           [INT]            NULL,
            [Deduction_Date]                   [DATE]           NULL,
            [Amount]                           [DECIMAL](18, 2) NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Amount]
                    DEFAULT ((0.00)),
            [Amount_Calculated_On]             [DECIMAL](18, 2) NULL,
            [Is_Not_Taken]                     [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Is_Not_Taken]
                    DEFAULT ((0)),
            [Is_One_Time_Deduction]            [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Is_One_Time_Deduction]
                    DEFAULT ((0)),
            [Is_Zero_Net]                      [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Zero_Net]
                    DEFAULT ((0)),
            [Calc_By]                          [VARCHAR](5)     COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Calc_Rate]                        [DECIMAL](16, 6) NULL,
            [Pr_Vendor_Id]                     [INT]            NULL,
            [Tk1_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]                          [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]                         [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Note]                             [VARCHAR](255)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]                       [SMALLINT]       NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Is_Deleted]
                    DEFAULT ((0)),
            [Update_Count]                     [INT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Deduction_Update_Count]
                    DEFAULT ((0)),
            [Created_On]                       [DATETIME]       NULL,
            [Updated_On]                       [DATETIME]       NULL,
            [Updated_By]                       [INT]            NULL,
            [Is_Split]                         [BIT]            SPARSE NULL,
            [Wire_Template_Id]                 [VARCHAR](10)    NULL
        ) ON [PRIMARY];

    
    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Deduction ON;
    INSERT INTO CapsPay.Tc_Timecard_Deduction
        (
            Timecard_Deduction_Id,
            Timecard_Header_Id,
            Deduction_Type_Id,
            Eor_Employee_Deduction_Id,
            Union_Contract_Deduction_Id,
            Batch_Deduction_Id,
            Eor_Employee_Garnishment_Id,
            Eor_Employee_Minor_Trust_Fund_Id,
            Client_Prod_Job_Num_Id,
            Deduction_Date,
            Amount,
            Amount_Calculated_On,
            Is_Not_Taken,
            Is_One_Time_Deduction,
            Is_Zero_Net,
            Calc_By,
            Calc_Rate,
            Pr_Vendor_Id,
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
            Note,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By,
            Is_Split,
            Wire_Template_Id
        )
                SELECT
                    tcd.Timecard_Deduction_Id,
                    tcd.Timecard_Header_Id,
                    tcd.Deduction_Type_Id,
                    tcd.Eor_Employee_Deduction_Id,
                    tcd.Union_Contract_Deduction_Id,
                    tcd.Batch_Deduction_Id,
                    tcd.Eor_Employee_Garnishment_Id,
                    tcd.Eor_Employee_Minor_Trust_Fund_Id,
                    tcd.Client_Prod_Job_Num_Id,
                    tcd.Deduction_Date,
                    tcd.Amount,
                    tcd.Amount_Calculated_On,
                    tcd.Is_Not_Taken,
                    tcd.Is_One_Time_Deduction,
                    tcd.Is_Zero_Net,
                    tcd.Calc_By,
                    tcd.Calc_Rate,
                    tcd.Pr_Vendor_Id,
                    tcd.Tk1_Val,
                    tcd.Tk2_Val,
                    tcd.Tk3_Val,
                    tcd.Tk4_Val,
                    tcd.Tk5_Val,
                    tcd.Tk6_Val,
                    tcd.Tk7_Val,
                    tcd.Tk8_Val,
                    tcd.Tk9_Val,
                    tcd.Tk10_Val,
                    tcd.Note,
                    tcd.Is_Deleted,
                    tcd.Update_Count,
                    tcd.Created_On,
                    tcd.Updated_On,
                    tcd.Updated_By,
                    tcd.Is_Split,
                    tcd.Wire_Template_Id
                FROM
                    CapsPay.Tc_Timecard_Deduction_Bkp tcd WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tcd.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tcd.Is_Deleted, 0) = 1
                                AND ISNULL(tcd.Created_On, Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Deduction OFF;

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
    CapsPay.Tc_Timecard_Deduction_Bkp WITH (NOLOCK)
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
    CapsPay.Tc_Timecard_Deduction WITH (NOLOCK);

-- 7) creating constraints

ALTER TABLE [CapsPay].[Tc_Timecard_Deduction]
    ADD
        CONSTRAINT [PK_Tc_Timecard_Deduction]
        PRIMARY KEY CLUSTERED ([Timecard_Deduction_Id]) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction]
        FOREIGN KEY ([Batch_Deduction_Id])
        REFERENCES [CapsPay].[Pa_Batch_Deduction] ([Batch_Deduction_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type]
        FOREIGN KEY ([Deduction_Type_Id])
        REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction]
        FOREIGN KEY ([Eor_Employee_Deduction_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee_Deduction] ([Eor_Employee_Deduction_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment]
        FOREIGN KEY ([Eor_Employee_Garnishment_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund]
        FOREIGN KEY ([Eor_Employee_Minor_Trust_Fund_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Eor_Employee_Minor_Trust_Fund_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor]
        FOREIGN KEY ([Pr_Vendor_Id])
        REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header]
        FOREIGN KEY ([Timecard_Header_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction]
        FOREIGN KEY ([Union_Contract_Deduction_Id])
        REFERENCES [CapsPay].[Hg_Union_Contract_Deduction] ([Union_Contract_Deduction_Id]);


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Batch_Deduction_Id], [Is_Deleted], [Update_Count])
    INCLUDE
    ([Amount],
     [Amount_Calculated_On],
     [Calc_By],
     [Calc_Rate],
     [Deduction_Date],
     [Deduction_Type_Id],
     [Pr_Vendor_Id],
     [Timecard_Deduction_Id],
     [Timecard_Header_Id],
     [Updated_By],
     [Updated_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Created_On]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Created_On])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Amount])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Not_Taken_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_Not_Taken], [Is_Deleted])
    INCLUDE
    ([Timecard_Header_Id],
     [Eor_Employee_Deduction_Id],
     [Union_Contract_Deduction_Id],
     [Amount],
     [Is_One_Time_Deduction]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [ix_tc_timecard_deduction_deduction_type_id_is_one_time_deduction_is_deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_One_Time_Deduction], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Deduction_Id], [Is_Deleted])
    INCLUDE
    ([Amount],
     [Amount_Calculated_On],
     [Calc_By],
     [Calc_Rate],
     [Client_Prod_Job_Num_Id],
     [Created_On],
     [Deduction_Date],
     [Deduction_Type_Id],
     [Eor_Employee_Garnishment_Id],
     [Eor_Employee_Minor_Trust_Fund_Id],
     [Is_Not_Taken],
     [Is_One_Time_Deduction],
     [Is_Split],
     [Is_Zero_Net],
     [Note],
     [Pr_Vendor_Id],
     [Timecard_Deduction_Id],
     [Timecard_Header_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Union_Contract_Deduction_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Deduction_Id], [Union_Contract_Deduction_Id], [Is_Deleted])
    INCLUDE
    ([Amount],
     [Amount_Calculated_On],
     [Calc_By],
     [Calc_Rate],
     [Client_Prod_Job_Num_Id],
     [Created_On],
     [Deduction_Date],
     [Deduction_Type_Id],
     [Eor_Employee_Garnishment_Id],
     [Eor_Employee_Minor_Trust_Fund_Id],
     [Is_Not_Taken],
     [Is_One_Time_Deduction],
     [Is_Split],
     [Is_Zero_Net],
     [Note],
     [Pr_Vendor_Id],
     [Timecard_Deduction_Id],
     [Timecard_Header_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Update_Count],
     [Updated_By],
     [Updated_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_deduction_is_deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted])
    INCLUDE
    ([Amount],
     [Batch_Deduction_Id],
     [Deduction_Type_Id],
     [Eor_Employee_Deduction_Id],
     [Is_One_Time_Deduction],
     [Timecard_Deduction_Id],
     [Timecard_Header_Id],
     [Union_Contract_Deduction_Id],
     [Update_Count]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted], [Union_Contract_Deduction_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Not_Taken_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Not_Taken], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Deduction_Date], [Amount], [Amount_Calculated_On])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Header_Id], [Is_Deleted])
    INCLUDE
    ([Amount],
     [Amount_Calculated_On],
     [Batch_Deduction_Id],
     [Calc_By],
     [Calc_Rate],
     [Created_On],
     [Deduction_Date],
     [Deduction_Type_Id],
     [Eor_Employee_Deduction_Id],
     [Eor_Employee_Garnishment_Id],
     [Eor_Employee_Minor_Trust_Fund_Id],
     [Is_Not_Taken],
     [Is_One_Time_Deduction],
     [Is_Zero_Net],
     [Note],
     [Pr_Vendor_Id],
     [Timecard_Deduction_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Union_Contract_Deduction_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Union_Contract_Deduction_Id], [Is_One_Time_Deduction], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Updated_On]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Updated_On])
    INCLUDE ([Timecard_Deduction_Id], [Updated_By])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Not_Taken_Is_Deleted_Amount]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Not_Taken], [Is_Deleted], [Amount])
    INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Eor_Employee_Minor_Trust_Fund_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Not_Taken_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Garnishment_Id], [Is_Not_Taken], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Amount])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Deleted_Note]
    ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted], [Eor_Employee_Garnishment_Id], [Note])
    INCLUDE ([Amount], [Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

-- Rollback plan

/*
	DROP TABLE [CapsPay].[Tc_Timecard_Deduction]

	--3) rename table

    EXEC sp_rename
        
        'CapsPay.Tc_Timecard_Deduction_Bkp',
		'Tc_Timecard_Deduction';

--1) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Day'))
    AND type IN ('TR','SQ','FN','TT','S', 'D', 'IT','SO','F', 'PK','P', 'U', 'TF','UQ','V')
    
    */

    --DF_Tc_Timecard_Deduction_Amount
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Amount',
		'DF_Tc_Timecard_Deduction_Amount';

    --DF_Tc_Timecard_Deduction_Is_Not_Taken
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Is_Not_Taken',
		 'DF_Tc_Timecard_Deduction_Is_Not_Taken';

    --DF_Tc_Timecard_Deduction_Is_One_Time_Deduction
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Is_One_Time_Deduction',
		'DF_Tc_Timecard_Deduction_Is_One_Time_Deduction';

    --DF_Tc_Timecard_Deduction_Zero_Net
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Zero_Net',
		 'DF_Tc_Timecard_Deduction_Zero_Net';

    --DF_Tc_Timecard_Deduction_Update_Count
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Update_Count',
		 'DF_Tc_Timecard_Deduction_Update_Count';

    --DF_Tc_Timecard_Deduction_Is_Deleted
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Deduction_Bkp_Is_Deleted',
		'DF_Tc_Timecard_Deduction_Is_Deleted';


    --2) rename primary and FK key constaint

    --FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		'FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Batch_Deduction_Id_Pa_Batch_Deduction',
		'FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction';

    --FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Deduction_Type_Id_Pr_Deduction_Type',
		'FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type';

    --FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction',
		'FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction';


    --FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment',
		'FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment';

    --FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund	
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund',
		'FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund';

    --FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Pr_Vendor_Id_Pr_Vendor',
		'FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor';

    --FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction	
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Deduction_Bkp_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction',
		'FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction';

    -- PK_Tc_Timecard_Deduction
    EXEC sp_rename
        
        'CapsPay.PK_Tc_Timecard_Deduction_Bkp',
		'PK_Tc_Timecard_Deduction';

		*/


    