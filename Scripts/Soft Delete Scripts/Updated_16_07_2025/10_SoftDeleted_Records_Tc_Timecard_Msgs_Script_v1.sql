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
    YEAR(Created_On) AS Created_Year,
    Is_Deleted,
    COUNT(*)         AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Msgs WITH (NOLOCK)
GROUP BY
    YEAR(Created_On),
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

    --FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch',
        'FK_Tc_Timecard_Msgs_Bkp_Batch_Id_Pa_Batch';


    --FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Msgs_Bkp_Timecard_Header_Id_Tc_Timecard_Header';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Msgs',
        'PK_Tc_Timecard_Msgs_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Msgs',
        'Tc_Timecard_Msgs_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Msgs]
        (
            [Message_Id]         [BIGINT]        NOT NULL IDENTITY(2083251, 1)NOT FOR REPLICATION,
            [Batch_Id]           [BIGINT]        NULL,
            [Timecard_Header_Id] [BIGINT]        NULL,
            [SSN]                [VARCHAR](10)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Created_On]         [DATETIME]      NULL,
            [Process_Type]       [VARCHAR](20)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Severity]           [VARCHAR](3)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Compute_Msg]        [VARCHAR](8000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]         [SMALLINT]      NULL,
            [Updated_By]         [INT]           NULL
        ) ON [PRIMARY];



    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Msgs ON;
    INSERT INTO CapsPay.Tc_Timecard_Msgs
        (
            Message_Id,
            Batch_Id,
            Timecard_Header_Id,
            SSN,
            Created_On,
            Process_Type,
            Severity,
            Compute_Msg,
            Is_Deleted,
            Updated_By
        )
                SELECT
                    tcm.Message_Id,
                    tcm.Batch_Id,
                    tcm.Timecard_Header_Id,
                    tcm.SSN,
                    tcm.Created_On,
                    tcm.Process_Type,
                    tcm.Severity,
                    tcm.Compute_Msg,
                    tcm.Is_Deleted,
                    tcm.Updated_By
                FROM
                    CapsPay.Tc_Timecard_Msgs_Bkp tcm WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tcm.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tcm.Is_Deleted, 0) = 1
                                AND tcm.Created_On >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Msgs OFF;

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
             AND Created_On < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Timecard_Msgs_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND Created_On < DATEADD(YEAR, -1, GETDATE())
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
    CapsPay.Tc_Timecard_Msgs WITH (NOLOCK);

--7) createing constraints

ALTER TABLE [CapsPay].[Tc_Timecard_Msgs]
ADD
    CONSTRAINT [PK_Tc_Timecard_Msgs]
    PRIMARY KEY CLUSTERED ([Message_Id]) ON [PRIMARY];

ALTER TABLE [CapsPay].[Tc_Timecard_Msgs] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch]
    FOREIGN KEY ([Batch_Id])
    REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id]);

ALTER TABLE [CapsPay].[Tc_Timecard_Msgs] WITH NOCHECK
ADD
    CONSTRAINT [FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header]
    FOREIGN KEY ([Timecard_Header_Id])
    REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);


GO

--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON



CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Batch_Id]
    ON [CapsPay].[Tc_Timecard_Msgs] ([Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE INDEX IX_Tc_Timecard_Msgs_Is_Deleted
    ON CapsPay.Tc_Timecard_Msgs (Is_Deleted)
    INCLUDE (Timecard_Header_Id, Batch_Id)
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Batch_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Msgs] ([Batch_Id], [Is_Deleted])
    INCLUDE ([Compute_Msg], [Process_Type], [Severity], [Timecard_Header_Id], [Updated_By])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Is_Deleted_process_type]
    ON [CapsPay].[Tc_Timecard_Msgs] ([Is_Deleted], [Process_Type])
    INCLUDE ([Batch_Id], [Compute_Msg], [Severity], [Timecard_Header_Id], [Updated_By])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Msgs] ([Timecard_Header_Id], [Is_Deleted])
    INCLUDE ([Batch_Id], [Compute_Msg], [Process_Type], [Severity], [Updated_By])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Severity_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Msgs] ([Severity], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Compute_Msg])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

	/*

--Roll Back Plan
		-- drop main table
		-- rename bkp to main table 
		-- rename bkp Fk 
		-- rename bkp Pk

	--) drop table 
	 
	 drop table CapsPay.Tc_Timecard_Msgs

    --) rename table

    EXEC sp_rename     
        'CapsPay.Tc_Timecard_Msgs_Bkp',
		 'Tc_Timecard_Msgs';

	--) FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch
    EXEC sp_rename     
        'CapsPay.FK_Tc_Timecard_Msgs_Bkp_Batch_Id_Pa_Batch', 
		'FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch';


    --) FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header
    EXEC sp_rename       
        'CapsPay.FK_Tc_Timecard_Msgs_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		'FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header';


    --) PK_Pr_Invoice_Messages
    EXEC sp_rename        
        'CapsPay.PK_Tc_Timecard_Msgs_Bkp',
		'PK_Tc_Timecard_Msgs';

		*/