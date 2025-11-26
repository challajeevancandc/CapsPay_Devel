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
    is_deleted,
    COUNT(*)      AS Record_Counts
FROM
    CapsPay.Pool_Sick_Time_Accrual_Processed_Data WITH (NOLOCK)
GROUP BY
    is_deleted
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


    --DF_Pool_Sick_Time_Accrual_Processed_Data_Num_Worked_Days
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Num_Worked_Days',
        'DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Num_Worked_Days';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible',
        'DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Is_Eligible';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_prev_year_sick_time_available
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_prev_year_sick_time_available',
        'DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_prev_year_sick_time_available';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_is_deleted
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_is_deleted',
        'DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_is_deleted';


    --2) rename primary and Fk key constaint

    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
			AND type IN ('PK');
    
			*/

    --FK_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee
    EXEC sp_rename
        'CapsPay.FK_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee',
        'FK_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Eor_Employee_Id_Eo_Eor_Employee';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename
        'CapsPay.PK_Pool_Sick_Time_Accrual_Processed_Data',
        'PK_Pool_Sick_Time_Accrual_Processed_Data_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Pool_Sick_Time_Accrual_Processed_Data',
        'Pool_Sick_Time_Accrual_Processed_Data_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data]
        (
            [Pool_Accrual_Id]               [INT]            NOT NULL IDENTITY(18027, 1)NOT FOR REPLICATION,
            [Client_Sick_Time_Pool_Id]      [INT]            NULL,
            [Eor_Employee_Id]               [INT]            NULL,
            [Work_State]                    [VARCHAR](50)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [City]                          [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Total_Worked_Hours]            [DECIMAL](18, 6) NULL,
            [Total_Sick_Time_Availble]      [DECIMAL](18, 6) NULL,
            [Total_Sick_Time_Taken]         [DECIMAL](18, 6) NULL,
            [Last_Worked_Date]              [DATE]           NULL,
            [Last_Paid_Date]                [DATE]           NULL,
            [Rehire_Date]                   [DATE]           NULL,
            [Last_Run_Date]                 [DATE]           NULL,
            [Num_Worked_Days]               [INT]            NULL
                CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_Data_Num_Worked_Days]
                    DEFAULT ((0)),
            [Is_Eligible]                   [BIT]            NULL
                CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible]
                    DEFAULT ((0)),
            [prev_year_sick_time_available] [DECIMAL](18, 6) NULL
                CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_Data_prev_year_sick_time_available]
                    DEFAULT ((0)),
            [partial_hours]                 [DECIMAL](18, 6) NULL,
            [rule_id]                       [INT]            NULL,
            [is_deleted]                    [BIT]            NOT NULL
                CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_Data_is_deleted]
                    DEFAULT ((0)),
            [processed_week_number]         [INT]            NULL,
            [tmp_id]                        [INT]            NULL,
            All_Years_Worked_Hours          DECIMAL(18, 6),
            First_Worked_Date               DATE             NULL
        ) ON [PRIMARY];




    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data ON;
    INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
        (
            Pool_Accrual_Id,
            Client_Sick_Time_Pool_Id,
            Eor_Employee_Id,
            Work_State,
            City,
            Total_Worked_Hours,
            Total_Sick_Time_Availble,
            Total_Sick_Time_Taken,
            Last_Worked_Date,
            Last_Paid_Date,
            Rehire_Date,
            Last_Run_Date,
            Num_Worked_Days,
            Is_Eligible,
            prev_year_sick_time_available,
            partial_hours,
            rule_id,
            is_deleted,
            processed_week_number,
            tmp_id,
            All_Years_Worked_Hours,
            First_Worked_Date
        )
                SELECT
                    siacc.Pool_Accrual_Id,
                    siacc.Client_Sick_Time_Pool_Id,
                    siacc.Eor_Employee_Id,
                    siacc.Work_State,
                    siacc.City,
                    siacc.Total_Worked_Hours,
                    siacc.Total_Sick_Time_Availble,
                    siacc.Total_Sick_Time_Taken,
                    siacc.Last_Worked_Date,
                    siacc.Last_Paid_Date,
                    siacc.Rehire_Date,
                    siacc.Last_Run_Date,
                    siacc.Num_Worked_Days,
                    siacc.Is_Eligible,
                    siacc.prev_year_sick_time_available,
                    siacc.partial_hours,
                    siacc.rule_id,
                    siacc.is_deleted,
                    siacc.processed_week_number,
                    siacc.tmp_id,
                    siacc.All_Years_Worked_Hours,
                    siacc.First_Worked_Date
                FROM
                    CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Bkp siacc WITH (NOLOCK)
                WHERE  ISNULL(siacc.Is_Deleted, 0) = 0
                    

    SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data OFF;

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
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1           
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
    CapsPay.Pool_Sick_Time_Accrual_Processed_Data WITH (NOLOCK);

--7) createing constraints


ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data]
ADD
    CONSTRAINT [PK_Pool_Sick_Time_Accrual_Processed_Data]
    PRIMARY KEY CLUSTERED ([Pool_Accrual_Id]) ON [PRIMARY];


ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee]
    FOREIGN KEY ([Eor_Employee_Id])
    REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id]);


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Client_Sick_Time_Pool_Id_Eor_Employee_Id_rule_id]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Client_Sick_Time_Pool_Id], [Eor_Employee_Id], [rule_id])
    INCLUDE ([Last_Worked_Date])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Client_Sick_Time_Pool_Id_Eor_Employee_Id_Work_State]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Client_Sick_Time_Pool_Id], [Eor_Employee_Id], [Work_State])
    INCLUDE
    ([City],
     [Pool_Accrual_Id],
     [is_deleted],
     [Is_Eligible],
     [Last_Paid_Date],
     [Last_Run_Date],
     [Last_Worked_Date],
     [Num_Worked_Days],
     [partial_hours],
     [prev_year_sick_time_available],
     [Rehire_Date],
     [rule_id],
     [tmp_id],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Client_Sick_Time_Pool_Id_Eor_Employee_Id_Work_State_is_deleted]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data]
    ([Client_Sick_Time_Pool_Id], [Eor_Employee_Id], [Work_State], [is_deleted])
   WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Eor_Employee_Id])
    INCLUDE
    ([City],
     [Client_Sick_Time_Pool_Id],
     [Pool_Accrual_Id],
     [is_deleted],
     [Is_Eligible],
     [Last_Paid_Date],
     [Last_Run_Date],
     [Last_Worked_Date],
     [Num_Worked_Days],
     [partial_hours],
     [prev_year_sick_time_available],
     [processed_week_number],
     [Rehire_Date],
     [rule_id],
     [tmp_id],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours],
     [Work_State]
    )
	WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_is_deleted_Last_Run_Date]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Eor_Employee_Id], [is_deleted], [Last_Run_Date])
    INCLUDE
    ([City],
     [Client_Sick_Time_Pool_Id],
     [Is_Eligible],
     [Num_Worked_Days],
     [prev_year_sick_time_available],
     [rule_id],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours],
     [Work_State]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_is_deleted]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([is_deleted])
    INCLUDE
    ([Client_Sick_Time_Pool_Id],
     [Pool_Accrual_Id],
     [Eor_Employee_Id],
     [Is_Eligible],
     [Last_Paid_Date],
     [Last_Run_Date],
     [Last_Worked_Date],
     [Num_Worked_Days],
     [partial_hours],
     [prev_year_sick_time_available],
     [rule_id],
     [tmp_id],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_is_deleted_Last_Run_Date]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([is_deleted], [Last_Run_Date])
    INCLUDE
    ([City],
     [Client_Sick_Time_Pool_Id],
     [Eor_Employee_Id],
     [Is_Eligible],
     [Num_Worked_Days],
     [prev_year_sick_time_available],
     [rule_id],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours],
     [Work_State]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Is_Eligible])
    INCLUDE ([Client_Sick_Time_Pool_Id], [Pool_Accrual_Id], [Eor_Employee_Id], [rule_id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_rule_id]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([rule_id])
    INCLUDE
    ([Client_Sick_Time_Pool_Id],
     [Pool_Accrual_Id],
     [Eor_Employee_Id],
     [is_deleted],
     [Last_Run_Date],
     [prev_year_sick_time_available],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Total_Worked_Hours]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX IX_Pool_Sick_Time_Accrual_Processed_Data_is_deleted_rule_id
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([is_deleted], [rule_id])
    INCLUDE
    ([Client_Sick_Time_Pool_Id],
     [Eor_Employee_Id],
     [Work_State],
     [City],
     [Total_Worked_Hours],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Last_Worked_Date],
     [Last_Paid_Date],
     [Rehire_Date],
     [Last_Run_Date],
     [Num_Worked_Days],
     [Is_Eligible],
     [prev_year_sick_time_available],
     [partial_hours],
     [processed_week_number],
     [tmp_id],
     [All_Years_Worked_Hours],
     [First_Worked_Date]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_Data_Last_Run_Date_is_deleted]
    ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_Data] ([Last_Run_Date], [is_deleted])
    INCLUDE
    ([Client_Sick_Time_Pool_Id],
     [Eor_Employee_Id],
     [Work_State],
     [City],
     [Total_Worked_Hours],
     [Total_Sick_Time_Availble],
     [Total_Sick_Time_Taken],
     [Last_Worked_Date],
     [Last_Paid_Date],
     [Rehire_Date],
     [Num_Worked_Days],
     [Is_Eligible],
     [prev_year_sick_time_available],
     [partial_hours],
     [rule_id],
     [tmp_id],
     [All_Years_Worked_Hours],
     [First_Worked_Date]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

/*
----ROLLBACK plan

DROP TABLE IF EXISTS capspay.Pool_Sick_Time_Accrual_Processed_Data

   -- rename table

    EXEC sp_rename
     'CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Bkp',
     'Pool_Sick_Time_Accrual_Processed_Data';

--rename FK

  EXEC sp_rename
        'CapsPay.FK_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Eor_Employee_Id_Eo_Eor_Employee',
		 'FK_Pool_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee';

--rename PK

    EXEC sp_rename
        'CapsPay.PK_Pool_Sick_Time_Accrual_Processed_Data_Bkp',		
		'PK_Pool_Sick_Time_Accrual_Processed_Data';


--rename DF
  --DF_Pool_Sick_Time_Accrual_Processed_Data_Num_Worked_Days

    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Num_Worked_Days',
		 'DF_Pool_Sick_Time_Accrual_Processed_Data_Num_Worked_Days';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_Is_Eligible',
		'DF_Pool_Sick_Time_Accrual_Processed_Data_Is_Eligible';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_prev_year_sick_time_available
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_prev_year_sick_time_available',
		 'DF_Pool_Sick_Time_Accrual_Processed_Data_prev_year_sick_time_available';

    --DF_Pool_Sick_Time_Accrual_Processed_Data_is_deleted
    EXEC sp_rename
        'CapsPay.DF_Pool_Sick_Time_Accrual_Processed_Data_Bkp_is_deleted',
		 'DF_Pool_Sick_Time_Accrual_Processed_Data_is_deleted';


*/






