/*
1) load required keys into temp table
2) create index on id column
3) rename default constraints
4) rename primary key constaint
5) rename table
6) create table with primary key constaint and default constaint(no indexes)
7) insert data from backup table joined with temp table on id column
8) verify records count
9) create remaining indexes on the table
10) perform smoke testing
*/

-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 22 to 24)
-- 2.) Run step 1 to 7 in one go (Line no 29 to 311 )
-- 3.) if step 2 is sucess , please run 7 and 8 steps (Line no 318 to 355 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/
SELECT
    YEAR(Updated_On) AS Created_Year,
    Is_Deleted,
    COUNT(*)         AS Record_Counts
FROM
    CapsPay.Tc_Expense WITH (NOLOCK)
GROUP BY
    YEAR(Updated_On),
    Is_Deleted;

/*
2.) Run step 1 to 7 in one go.
*/
BEGIN TRY

    BEGIN TRAN movetablerecords;

    --3) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Expense'))
    AND type IN ('D');
    
    */

    EXEC sp_rename
        'CapsPay.DF_Tc_Expense_Expense_Date',
        'DF_Tc_Expense_Bkp_Expense_Date';
    EXEC sp_rename
        'CapsPay.DF_Tc_Expense_Expense_Rate',
        'DF_Tc_Expense_Bkp_Expense_Rate';
    EXEC sp_rename
        'CapsPay.DF__Tc_Expens__is_wo__4855739B',
        'DF__Tc_Expens__Bkp_is_wo__4855739B';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num',
        'FK_Tc_Expense_Bkp_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Location_Id_Su_Location',
        'FK_Tc_Expense_Bkp_Location_Id_Su_Location';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Pay_Type_Id_Pr_Pay_Type',
        'FK_Tc_Expense_Bkp_Pay_Type_Id_Pr_Pay_Type';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Project_Location_Id_Cl_Project_Location',
        'FK_Tc_Expense_Bkp_Project_Location_Id_Cl_Project_Location';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition',
        'FK_Tc_Expense_Bkp_Expense_Definition_Id_As_Expense_Definition';
    EXEC sp_rename
        'CapsPay.FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Expense_Bkp_Timecard_Header_Id_Tc_Timecard_Header';

    --4) rename primary key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Expense'))
    AND type IN ('PK');
    
    */

    EXEC sp_rename
        'CapsPay.PK_Tc_Expense',
        'PK_Tc_Expense_Bkp';


    --5) rename table

    EXEC sp_rename
        'CapsPay.Tc_Expense',
        'Tc_Expense_Bkp';


    --6) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Expense]
        (
            [Timecard_Expense_Id]         [BIGINT]         NOT NULL IDENTITY(602297, 1)NOT FOR REPLICATION,
            [Expense_Definition_Id]       [SMALLINT]       NULL,
            [Timecard_Header_Id]          [BIGINT]         NULL,
            [Client_Prod_Job_Num_Id]      [INT]            NULL,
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
            [Expense_Date]                [DATE]           NULL
                CONSTRAINT [DF_Tc_Expense_Expense_Date]
                    DEFAULT ('2009-04-01'),
            [Expense_Rate]                [DECIMAL](16, 6) NULL
                CONSTRAINT [DF_Tc_Expense_Expense_Rate]
                    DEFAULT ((1.0000)),
            [Location_Id]                 [SMALLINT]       NULL,
            [Expense_Quantity]            [DECIMAL](13, 4) NULL,
            [Expense_Amount]              [DECIMAL](13, 4) NULL,
            [Is_Deleted]                  [SMALLINT]       NULL,
            [Update_Count]                [INT]            NULL,
            [Updated_On]                  [DATETIME]       NULL,
            [Updated_By]                  [INT]            NULL,
            [Temp_Id]                     [BIGINT]         NULL,
            [Expense_Location]            [VARCHAR](50)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Project_Location_Id]         [INT]            NULL,
            [Is_Split]                    [BIT]            SPARSE NULL,
            [Schedule_Occupation_Id]      [INT]            NULL,
            [Work_State]                  [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Sort_Order]                  [INT]            NULL,
            [Is_Multiple]                 [BIT]            NULL,
            [Is_Usage]                    [BIT]            NULL,
            [Is_Session]                  [BIT]            NULL,
            [Scale]                       [DECIMAL](16, 4) NULL,
            [Is_Vacation]                 [BIT]            NULL,
            [Is_Holiday]                  [BIT]            NULL,
            [Is_Misc]                     [BIT]            NULL,
            [Is_Expense]                  [BIT]            NULL,
            [Is_Taxable]                  [BIT]            NULL,
            [Is_Compable]                 [BIT]            NULL,
            [Is_Fringeable]               [BIT]            NULL,
            [Is_Commissionable]           [BIT]            NULL,
            [Is_Feesable]                 [BIT]            NULL,
            [Rev_Mask]                    [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Exp_Mask]                    [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Rev_Mask_Corp]               [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Exp_Mask_Corp]               [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Supplemental_Pay]         [BIT]            NULL,
            [Pay_Type_Id]                 [INT]            NULL,
            [is_worked_hours]             [BIT]            NOT NULL
                CONSTRAINT [DF__Tc_Expens__is_wo__4855739B]
                    DEFAULT ((0)),
            [project_employee_expense_id] [INT]            NULL,
            [Is_Nondiscretionary]         [BIT]            NULL,
            [Expense_Tracking_Id]         VARCHAR(100)     NULL,
            [Rental_Days]                 VARCHAR(MAX)     NULL
        );


    --7) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Expense ON;
    INSERT INTO CapsPay.Tc_Expense
        (
            [Timecard_Expense_Id],
            [Expense_Definition_Id],
            [Timecard_Header_Id],
            [Client_Prod_Job_Num_Id],
            [Tk1_Val],
            [Tk2_Val],
            [Tk3_Val],
            [Tk4_Val],
            [Tk5_Val],
            [Tk6_Val],
            [Tk7_Val],
            [Tk8_Val],
            [Tk9_Val],
            [Tk10_Val],
            [Expense_Date],
            [Expense_Rate],
            [Location_Id],
            [Expense_Quantity],
            [Expense_Amount],
            [Is_Deleted],
            [Update_Count],
            [Updated_On],
            [Updated_By],
            [Temp_Id],
            [Expense_Location],
            [Project_Location_Id],
            [Is_Split],
            [Schedule_Occupation_Id],
            [Work_State],
            [Sort_Order],
            [Is_Multiple],
            [Is_Usage],
            [Is_Session],
            [Scale],
            [Is_Vacation],
            [Is_Holiday],
            [Is_Misc],
            [Is_Expense],
            [Is_Taxable],
            [Is_Compable],
            [Is_Fringeable],
            [Is_Commissionable],
            [Is_Feesable],
            [Rev_Mask],
            [Exp_Mask],
            [Rev_Mask_Corp],
            [Exp_Mask_Corp],
            [Is_Supplemental_Pay],
            [Pay_Type_Id],
            [is_worked_hours],
            [project_employee_expense_id],
            [Is_Nondiscretionary],
            [Expense_Tracking_Id],
            [Rental_Days]
        )
                SELECT
                    billing.[Timecard_Expense_Id],
                    billing.[Expense_Definition_Id],
                    billing.[Timecard_Header_Id],
                    billing.[Client_Prod_Job_Num_Id],
                    billing.[Tk1_Val],
                    billing.[Tk2_Val],
                    billing.[Tk3_Val],
                    billing.[Tk4_Val],
                    billing.[Tk5_Val],
                    billing.[Tk6_Val],
                    billing.[Tk7_Val],
                    billing.[Tk8_Val],
                    billing.[Tk9_Val],
                    billing.[Tk10_Val],
                    billing.[Expense_Date],
                    billing.[Expense_Rate],
                    billing.[Location_Id],
                    billing.[Expense_Quantity],
                    billing.[Expense_Amount],
                    billing.[Is_Deleted],
                    billing.[Update_Count],
                    billing.[Updated_On],
                    billing.[Updated_By],
                    billing.[Temp_Id],
                    billing.[Expense_Location],
                    billing.[Project_Location_Id],
                    billing.[Is_Split],
                    billing.[Schedule_Occupation_Id],
                    billing.[Work_State],
                    billing.[Sort_Order],
                    billing.[Is_Multiple],
                    billing.[Is_Usage],
                    billing.[Is_Session],
                    billing.[Scale],
                    billing.[Is_Vacation],
                    billing.[Is_Holiday],
                    billing.[Is_Misc],
                    billing.[Is_Expense],
                    billing.[Is_Taxable],
                    billing.[Is_Compable],
                    billing.[Is_Fringeable],
                    billing.[Is_Commissionable],
                    billing.[Is_Feesable],
                    billing.[Rev_Mask],
                    billing.[Exp_Mask],
                    billing.[Rev_Mask_Corp],
                    billing.[Exp_Mask_Corp],
                    billing.[Is_Supplemental_Pay],
                    billing.[Pay_Type_Id],
                    billing.[is_worked_hours],
                    billing.[project_employee_expense_id],
                    billing.[Is_Nondiscretionary],
                    billing.[Expense_Tracking_Id],
                    billing.[Rental_Days]
                FROM
                    CapsPay.Tc_Expense_Bkp billing WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(Is_Deleted, 0) = 1
                                AND Updated_On >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Expense OFF;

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
3.) if step 2 is sucess , please run 7 and 8 steps.
*/
--8) verify records count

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
    CapsPay.Tc_Expense_Bkp WITH (NOLOCK)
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
    CapsPay.Tc_Expense WITH (NOLOCK);


---Constraints Creation
ALTER TABLE [CapsPay].[Tc_Expense]
ADD
    CONSTRAINT [PK_Tc_Expense]
    PRIMARY KEY CLUSTERED ([Timecard_Expense_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num]
    FOREIGN KEY ([Client_Prod_Job_Num_Id])
    REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition]
    FOREIGN KEY ([Expense_Definition_Id])
    REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Location_Id_Su_Location]
    FOREIGN KEY ([Location_Id])
    REFERENCES [CapsPay].[Su_Location] ([Location_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Pay_Type_Id_Pr_Pay_Type]
    FOREIGN KEY ([Pay_Type_Id])
    REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Project_Location_Id_Cl_Project_Location]
    FOREIGN KEY ([Project_Location_Id])
    REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id]);
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header]
    FOREIGN KEY ([Timecard_Header_Id])
    REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);


--9) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Expense_Definition_Id_Is_Deleted]
    ON [CapsPay].[Tc_Expense] (Expense_Definition_Id ASC, Is_Deleted ASC)
    INCLUDE (Timecard_Header_Id)
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Expense_Date_Is_Deleted]
    ON [CapsPay].[Tc_Expense] ([Expense_Date], [Is_Deleted])
    INCLUDE
    ([Client_Prod_Job_Num_Id],
     [Expense_Amount],
     [Expense_Definition_Id],
     [Expense_Quantity],
     [Expense_Rate],
     [Pay_Type_Id],
     [Timecard_Expense_Id],
     [Timecard_Header_Id],
     [Tk1_Val]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted])
    INCLUDE
    ([Timecard_Header_Id], [Expense_Date], [Expense_Amount], [Schedule_Occupation_Id], [Is_Taxable], [Pay_Type_Id])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Expense_Date]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Expense_Date])
    INCLUDE
    ([Expense_Amount],
     [Expense_Definition_Id],
     [Expense_Quantity],
     [Expense_Rate],
     [Location_Id],
     [Timecard_Expense_Id],
     [Timecard_Header_Id]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Misc_Is_Taxable]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Misc], [Is_Taxable])
    INCLUDE
    ([Expense_Amount],
     [Expense_Definition_Id],
     [Is_Holiday],
     [Is_Vacation],
     [Pay_Type_Id],
     [Sort_Order],
     [Timecard_Header_Id]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Project_Location_Id]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Project_Location_Id])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Location_Id_Is_Deleted]
    ON [CapsPay].[Tc_Expense] ([Location_Id], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted])
    INCLUDE
    ([Client_Prod_Job_Num_Id],
     [Exp_Mask],
     [Exp_Mask_Corp],
     [Expense_Amount],
     [Updated_On],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Update_Count],
     [Updated_By],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Project_Location_Id],
     [Rev_Mask],
     [Rev_Mask_Corp],
     [Scale],
     [Schedule_Occupation_Id],
     [Sort_Order],
     [Is_Supplemental_Pay],
     [Is_Taxable],
     [Is_Usage],
     [Is_Vacation],
     [Location_Id],
     [Pay_Type_Id],
     [Is_Expense],
     [Is_Feesable],
     [Is_Fringeable],
     [Is_Holiday],
     [Is_Misc],
     [Is_Multiple],
     [Expense_Date],
     [Expense_Definition_Id],
     [Expense_Quantity],
     [Expense_Rate],
     [Is_Commissionable],
     [Is_Compable],
     [Expense_Location],
     [Work_State]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted_Is_Compable]
    ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted], [Is_Compable])
    INCLUDE
    ([Client_Prod_Job_Num_Id],
     [Exp_Mask],
     [Exp_Mask_Corp],
     [Expense_Amount],
     [Updated_On],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Update_Count],
     [Updated_By],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Project_Location_Id],
     [Rev_Mask],
     [Rev_Mask_Corp],
     [Scale],
     [Schedule_Occupation_Id],
     [Sort_Order],
     [Is_Supplemental_Pay],
     [Is_Taxable],
     [Is_Usage],
     [Is_Vacation],
     [Location_Id],
     [Pay_Type_Id],
     [Is_Expense],
     [Is_Feesable],
     [Is_Fringeable],
     [Is_Holiday],
     [Is_Misc],
     [Is_Multiple],
     [Expense_Date],
     [Expense_Definition_Id],
     [Expense_Quantity],
     [Expense_Rate],
     [Is_Commissionable],
     [Expense_Location]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Is_Compable
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Compable])
    INCLUDE
    ([Expense_Definition_Id],
     [Timecard_Header_Id],
     [Client_Prod_Job_Num_Id],
     [Tk1_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Tk10_Val],
     [Expense_Date],
     [Expense_Rate],
     [Location_Id],
     [Expense_Quantity],
     [Expense_Amount],
     [Project_Location_Id],
     [Schedule_Occupation_Id],
     [Scale],
     [Is_Expense]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_project_employee_expense_id]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [project_employee_expense_id])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Taxable_Expense_Date]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Taxable], [Expense_Date])
    INCLUDE ([Timecard_Header_Id], [Expense_Amount])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Fringeable]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Fringeable])
    INCLUDE
    ([Schedule_Occupation_Id],
     [Timecard_Header_Id],
     [Work_State],
     [Pay_Type_Id],
     [Expense_Amount],
     [Expense_Date],
     [Expense_Quantity]
    )
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Pay_Type_Id]
    ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Pay_Type_Id])
    INCLUDE ([Timecard_Header_Id], [Expense_Date], [Expense_Amount], [Schedule_Occupation_Id])
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];
GO

/*
  ----ROLLBACK plan
    DROP TABLE IF EXISTS capspay.Tc_Expense


   -- rename table

    EXEC sp_rename

        'CapsPay.Tc_Expense_Bkp',
     'Tc_Expense';

--rename FK
  EXEC sp_rename

        'CapsPay.FK_Tc_Expense_Bkp_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num',
    'FK_Tc_Expense_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num';

    EXEC sp_rename

        'CapsPayFK_Tc_Expense_Bkp_Location_Id_Su_Location',
    'FK_Tc_Expense_Location_Id_Su_Location';

    EXEC sp_rename

        'CapsPay.FK_Tc_Expense_Bkp_Pay_Type_Id_Pr_Pay_Type',
    'FK_Tc_Expense_Pay_Type_Id_Pr_Pay_Type';  

   EXEC sp_rename

        'CapsPay.FK_Tc_Expense_Bkp_Project_Location_Id_Cl_Project_Location',
    'FK_Tc_Expense_Project_Location_Id_Cl_Project_Location';

    EXEC sp_rename

        'CapsPay.FK_Tc_Expense_Bkp_Expense_Definition_Id_As_Expense_Definition',
    'FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition';

    EXEC sp_rename

        'CapsPay.FK_Tc_Expense_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
    'FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header';


--rename PK
  EXEC sp_rename

'CapsPay.PK_Tc_Expense_Bkp',
  'PK_Tc_Expense';


--rename DF
  EXEC sp_rename

        'CapsPay.DF_Tc_Expense_Bkp_Expense_Date',
    'DF_Tc_Expense_Expense_Date';


    EXEC sp_rename

        'CapsPay.DF_Tc_Expense_Bkp_Expense_Rate',
    'DF_Tc_Expense_Expense_Rate';


    EXEC sp_rename

        'CapsPay.DF__Tc_Expens__Bkp_is_wo__4855739B',
     'DF__Tc_Expens__is_wo__4855739B';
 */