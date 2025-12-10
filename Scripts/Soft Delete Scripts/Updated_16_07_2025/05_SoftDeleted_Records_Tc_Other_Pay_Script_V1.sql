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
-- 2.) Run step 1 to 5 in one go (Line no 38 to 324 )
-- 3.) if step 2 is sucess , please run 6 and 7 steps (Line no 333 to 552 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/

SELECT
    YEAR(Updated_On) AS Created_Year,
    Is_Deleted,
    COUNT(*)         AS Record_Counts
FROM
    CapsPay.Tc_Other_Pay WITH (NOLOCK)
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
    -- DF__Tc_Other___is_wo__4A3DBC0D
    EXEC sp_rename
        'CapsPay.DF__Tc_Other___is_wo__4A3DBC0D',
        'DF__Tc_Other___Bkp_is_wo__4A3DBC0D';



    --2) rename primary key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Tc_Other_Pay_Pay_Type_Id_Pr_Pay_Type
    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Pay_Type_Id_Pr_Pay_Type',
        'FK_Tc_Other_Pay_Bkp_Pay_Type_Id_Pr_Pay_Type';

    --FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day

    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day',
        'FK_Tc_Other_Pay_Bkp_Timecard_Day_Id_Tc_Timecard_Day';

    --FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition

    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition',
        'FK_Tc_Other_Pay_Bkp_Other_Pay_Definition_Id_As_Other_Pay_Definition';

    --FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Other_Pay_Bkp_Timecard_Header_Id_Tc_Timecard_Header';

    -- PK_Tc_Other_Pay
    EXEC sp_rename
        'CapsPay.PK_Tc_Other_Pay',
        'PK_Tc_Other_Pay_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Other_Pay',
        'Tc_Other_Pay_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Other_Pay]
        (
            [Timecard_Other_Pay_Id]   [INT]            NOT NULL IDENTITY(99823, 1)NOT FOR REPLICATION,
            [Other_Pay_Definition_Id] [SMALLINT]       NULL,
            [Timecard_Header_Id]      [BIGINT]         NULL,
            [Timecard_Day_Id]         [BIGINT]         NULL,
            [Other_Pay_Date]          [DATE]           NULL,
            [Other_Pay_Rate]          [DECIMAL](16, 6) NULL,
            [Other_Pay_Quantity]      [DECIMAL](13, 4) NULL,
            [Other_Pay_Total_Gross]   [DECIMAL](13, 2) NULL,
            [Tk1_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]                 [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]                [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]              [SMALLINT]       NULL,
            [Update_Count]            [INT]            NULL,
            [Updated_On]              [DATETIME]       NULL,
            [Updated_By]              [INT]            NULL,
            [Temp_Id]                 [BIGINT]         NULL,
            [Schedule_Occupation_Id]  [INT]            NULL,
            [Work_State]              [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Sort_Order]              [INT]            NULL,
            [Is_Multiple]             [BIT]            NULL,
            [Is_Usage]                [BIT]            NULL,
            [Is_Session]              [BIT]            NULL,
            [Scale]                   [DECIMAL](16, 4) NULL,
            [Is_Vacation]             [BIT]            NULL,
            [Is_Holiday]              [BIT]            NULL,
            [Is_Misc]                 [BIT]            NULL,
            [Is_Expense]              [BIT]            NULL,
            [Is_Taxable]              [BIT]            NULL,
            [Is_Compable]             [BIT]            NULL,
            [Is_Fringeable]           [BIT]            NULL,
            [Is_Commissionable]       [BIT]            NULL,
            [Is_Feesable]             [BIT]            NULL,
            [Rev_Mask]                [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Exp_Mask]                [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Rev_Mask_Corp]           [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Exp_Mask_Corp]           [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Supplemental_Pay]     [BIT]            NULL,
            [Pay_Type_Id]             [INT]            NULL,
            [is_worked_hours]         [BIT]            NOT NULL
                CONSTRAINT [DF__Tc_Other___is_wo__4A3DBC0D]
                    DEFAULT ((0)),
            [Is_Nondiscretionary]     [BIT]            NULL
        ) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Tc_Other_Pay]
    ADD
        CONSTRAINT [PK_Tc_Other_Pay]
        PRIMARY KEY CLUSTERED ([Timecard_Other_Pay_Id]) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition]
        FOREIGN KEY ([Other_Pay_Definition_Id])
        REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id]);

    ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Other_Pay_Pay_Type_Id_Pr_Pay_Type]
        FOREIGN KEY ([Pay_Type_Id])
        REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id]);

    ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day]
        FOREIGN KEY ([Timecard_Day_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id]);

    ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header]
        FOREIGN KEY ([Timecard_Header_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);


    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Other_Pay ON;
    INSERT INTO CapsPay.Tc_Other_Pay
        (
            Timecard_Other_Pay_Id,
            Other_Pay_Definition_Id,
            Timecard_Header_Id,
            Timecard_Day_Id,
            Other_Pay_Date,
            Other_Pay_Rate,
            Other_Pay_Quantity,
            Other_Pay_Total_Gross,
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
            Updated_By,
            Temp_Id,
            Schedule_Occupation_Id,
            Work_State,
            Sort_Order,
            Is_Multiple,
            Is_Usage,
            Is_Session,
            Scale,
            Is_Vacation,
            Is_Holiday,
            Is_Misc,
            Is_Expense,
            Is_Taxable,
            Is_Compable,
            Is_Fringeable,
            Is_Commissionable,
            Is_Feesable,
            Rev_Mask,
            Exp_Mask,
            Rev_Mask_Corp,
            Exp_Mask_Corp,
            Is_Supplemental_Pay,
            Pay_Type_Id,
            is_worked_hours,
            Is_Nondiscretionary
        )
                SELECT
                    tcop.Timecard_Other_Pay_Id,
                    tcop.Other_Pay_Definition_Id,
                    tcop.Timecard_Header_Id,
                    tcop.Timecard_Day_Id,
                    tcop.Other_Pay_Date,
                    tcop.Other_Pay_Rate,
                    tcop.Other_Pay_Quantity,
                    tcop.Other_Pay_Total_Gross,
                    tcop.Tk1_Val,
                    tcop.Tk2_Val,
                    tcop.Tk3_Val,
                    tcop.Tk4_Val,
                    tcop.Tk5_Val,
                    tcop.Tk6_Val,
                    tcop.Tk7_Val,
                    tcop.Tk8_Val,
                    tcop.Tk9_Val,
                    tcop.Tk10_Val,
                    tcop.Is_Deleted,
                    tcop.Update_Count,
                    tcop.Updated_On,
                    tcop.Updated_By,
                    tcop.Temp_Id,
                    tcop.Schedule_Occupation_Id,
                    tcop.Work_State,
                    tcop.Sort_Order,
                    tcop.Is_Multiple,
                    tcop.Is_Usage,
                    tcop.Is_Session,
                    tcop.Scale,
                    tcop.Is_Vacation,
                    tcop.Is_Holiday,
                    tcop.Is_Misc,
                    tcop.Is_Expense,
                    tcop.Is_Taxable,
                    tcop.Is_Compable,
                    tcop.Is_Fringeable,
                    tcop.Is_Commissionable,
                    tcop.Is_Feesable,
                    tcop.Rev_Mask,
                    tcop.Exp_Mask,
                    tcop.Rev_Mask_Corp,
                    tcop.Exp_Mask_Corp,
                    tcop.Is_Supplemental_Pay,
                    tcop.Pay_Type_Id,
                    tcop.is_worked_hours,
                    tcop.Is_Nondiscretionary
                FROM
                    CapsPay.Tc_Other_Pay_Bkp tcop WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tcop.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tcop.Is_Deleted, 0) = 1
                                AND tcop.Updated_On >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Other_Pay OFF;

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
             AND Updated_On < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Other_Pay_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND Updated_On < DATEADD(YEAR, -1, GETDATE())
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
    CapsPay.Tc_Other_Pay WITH (NOLOCK);

--7) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX ix_Tc_Other_Pay_Is_Deleted_Work_State
    ON CapsPay.Tc_Other_Pay (Is_Deleted ASC, Work_State ASC)
    INCLUDE (Other_Pay_Total_Gross, Timecard_Header_Id)
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX ix_Tc_Other_Pay_Is_Deleted_Is_Compable
    ON CapsPay.Tc_Other_Pay (Is_Deleted ASC, Is_Compable ASC)
    INCLUDE
    (Is_Expense,
     Other_Pay_Date,
     Other_Pay_Definition_Id,
     Other_Pay_Quantity,
     Other_Pay_Rate,
     Other_Pay_Total_Gross,
     Scale,
     Schedule_Occupation_Id,
     Timecard_Header_Id,
     Tk1_Val,
     Tk10_Val,
     Tk2_Val,
     Tk3_Val,
     Tk4_Val,
     Tk5_Val,
     Tk6_Val,
     Tk7_Val,
     Tk8_Val,
     Tk9_Val
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_Is_Fringeable]
    ON [CapsPay].[Tc_Other_Pay] (Is_Deleted ASC, Is_Fringeable ASC)
    INCLUDE (Other_Pay_Total_Gross, Timecard_Header_Id)
    WITH (PAD_INDEX = OFF, FILLFACTOR = 90, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, STATISTICS_NORECOMPUTE = OFF,
          ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable]
    ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [Is_Misc], [Is_Taxable])
    INCLUDE ([Other_Pay_Definition_Id], [Other_Pay_Total_Gross], [Sort_Order], [Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date]
    ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [Other_Pay_Date])
    INCLUDE
    ([Other_Pay_Definition_Id],
     [Other_Pay_Quantity],
     [Other_Pay_Rate],
     [Other_Pay_Total_Gross],
     [Timecard_Header_Id],
     [Timecard_Other_Pay_Id]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted]
    ON [CapsPay].[Tc_Other_Pay] ([Other_Pay_Definition_Id], [Is_Deleted])
    INCLUDE
    ([Exp_Mask],
     [Exp_Mask_Corp],
     [Is_Commissionable],
     [Is_Compable],
     [Tk9_Val],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Sort_Order],
     [Timecard_Header_Id],
     [Timecard_Other_Pay_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Other_Pay_Rate],
     [Other_Pay_Total_Gross],
     [Pay_Type_Id],
     [Rev_Mask],
     [Rev_Mask_Corp],
     [Scale],
     [Is_Supplemental_Pay],
     [Is_Taxable],
     [Is_Usage],
     [Is_Vacation],
     [Other_Pay_Date],
     [Other_Pay_Quantity],
     [Is_Expense],
     [Is_Feesable],
     [Is_Fringeable],
     [Is_Holiday],
     [Is_Misc],
     [Is_Multiple]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Other_Pay] ([Timecard_Header_Id], [Is_Deleted])
    INCLUDE
    ([Exp_Mask],
     [Exp_Mask_Corp],
     [Is_Commissionable],
     [Tk8_Val],
     [Tk9_Val],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Rev_Mask_Corp],
     [Scale],
     [Schedule_Occupation_Id],
     [Sort_Order],
     [Tk1_Val],
     [Tk10_Val],
     [Other_Pay_Definition_Id],
     [Other_Pay_Quantity],
     [Other_Pay_Rate],
     [Other_Pay_Total_Gross],
     [Pay_Type_Id],
     [Rev_Mask],
     [Is_Multiple],
     [Is_Supplemental_Pay],
     [Is_Taxable],
     [Is_Usage],
     [Is_Vacation],
     [Other_Pay_Date],
     [Is_Compable],
     [Is_Expense],
     [Is_Feesable],
     [Is_Fringeable],
     [Is_Holiday],
     [Is_Misc],
     [Work_State]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted]
    ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted])
    INCLUDE
    ([Tk1_Val],
     [Other_Pay_Definition_Id],
     [Other_Pay_Quantity],
     [Other_Pay_Rate],
     [Pay_Type_Id],
     [Timecard_Header_Id],
     [Work_State],
     [Other_Pay_Date],
     [Other_Pay_Total_Gross]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

	
/*
  ----ROLLBACK plan
	
	
	DROP TABLE IF EXISTS capspay.Tc_Other_Pay
	
	
-- rename table

    EXEC sp_rename
    'CapsPay.Tc_Other_Pay_Bkp',
    'Tc_Other_Pay';

	--rename FK
	
	 EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Bkp_Pay_Type_Id_Pr_Pay_Type',
		
		 'FK_Tc_Other_Pay_Pay_Type_Id_Pr_Pay_Type';
        

    --FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day

    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Bkp_Timecard_Day_Id_Tc_Timecard_Day',
		 'FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day';
        

    --FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition

    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Bkp_Other_Pay_Definition_Id_As_Other_Pay_Definition',
		
		  'FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition';
		

    --FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Other_Pay_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		
		'FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header';
	
--rename PK	
	
	  -- PK_Tc_Other_Pay
    EXEC sp_rename
        'CapsPay.PK_Tc_Other_Pay_Bkp',
		
		 'PK_Tc_Other_Pay';
	
--rename DF	
	
	 EXEC sp_rename
        'CapsPay.DF__Tc_Other___Bkp_is_wo__4A3DBC0D',
		
		 'DF__Tc_Other___is_wo__4A3DBC0D';

	
	*/


	

  