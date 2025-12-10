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
    CapsPay.Pr_Invoice_Messages WITH (NOLOCK)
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

    --DF_Pr_Invoice_Messages_Created_On
    EXEC sp_rename
        'CapsPay.DF_Pr_Invoice_Messages_Created_On',
        'DF_Pr_Invoice_Messages_Bkp_Created_On';

    --DF_Pr_Invoice_Messages_Is_Deleted
    EXEC sp_rename
        'CapsPay.DF_Pr_Invoice_Messages_Is_Deleted',
        'DF_Pr_Invoice_Messages_Bkp_Is_Deleted';


    --2) rename primary and Fk key constaint

    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
			AND type IN ('PK');
    
			*/

    --FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group',
        'FK_Pr_Invoice_Messages_Bkp_Invoice_Group_Id_Pr_Invoice_Group';


    --FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet',
        'FK_Pr_Invoice_Messages_Bkp_Invoice_Sheet_Id_Pr_Invoice_Sheet';

    --FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice',
        'FK_Pr_Invoice_Messages_Bkp_Invoice_Id_Pr_Invoice';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename
        'CapsPay.PK_Pr_Invoice_Messages',
        'PK_Pr_Invoice_Messages_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Pr_Invoice_Messages',
        'Pr_Invoice_Messages_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Pr_Invoice_Messages]
        (
            [Invoice_Messages_Id] [INT]          NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
            [Invoice_Id]          [BIGINT]       NULL,
            [Invoice_Sheet_Id]    [INT]          NULL,
            [Message_Type]        [VARCHAR](50)  COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Message]             [VARCHAR](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Deleted]          [BIT]          NULL
                CONSTRAINT [DF_Pr_Invoice_Messages_Is_Deleted]
                    DEFAULT ((0)),
            [Created_On]          [DATETIME]     NULL
                CONSTRAINT [DF_Pr_Invoice_Messages_Created_On]
                    DEFAULT ((0)),
            [Created_By]          [INT]          NULL,
            [Invoice_Group_Id]    [BIGINT]       NULL,
            [Severity]            [VARCHAR](3)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL
        ) ON [PRIMARY];




    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Pr_Invoice_Messages ON;
    INSERT INTO CapsPay.Pr_Invoice_Messages
        (
            Invoice_Messages_Id,
            Invoice_Id,
            Invoice_Sheet_Id,
            Message_Type,
            Message,
            Is_Deleted,
            Created_On,
            Created_By,
            Invoice_Group_Id,
            Severity
        )
                SELECT
                    prim.Invoice_Messages_Id,
                    prim.Invoice_Id,
                    prim.Invoice_Sheet_Id,
                    prim.Message_Type,
                    prim.Message,
                    prim.Is_Deleted,
                    prim.Created_On,
                    prim.Created_By,
                    prim.Invoice_Group_Id,
                    prim.Severity
                FROM
                    CapsPay.Pr_Invoice_Messages_Bkp prim WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(prim.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(prim.Is_Deleted, 0) = 1
                                AND prim.Created_On >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Pr_Invoice_Messages OFF;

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
    CapsPay.Pr_Invoice_Messages_Bkp WITH (NOLOCK)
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
    CapsPay.Pr_Invoice_Messages WITH (NOLOCK);

--7) createing constraints

ALTER TABLE [CapsPay].[Pr_Invoice_Messages]
ADD
    CONSTRAINT [PK_Pr_Invoice_Messages]
    PRIMARY KEY CLUSTERED ([Invoice_Messages_Id]) ON [PRIMARY];

ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group]
    FOREIGN KEY ([Invoice_Group_Id])
    REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id]);

ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice]
    FOREIGN KEY ([Invoice_Id])
    REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id]);

ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet]
    FOREIGN KEY ([Invoice_Sheet_Id])
    REFERENCES [CapsPay].[Pr_Invoice_Sheet] ([Invoice_Sheet_Id]);


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Invoice_Group_Id]
    ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Group_Id])
    INCLUDE
    ([Invoice_Id], [Invoice_Sheet_Id], [Message_Type], [Message], [Is_Deleted], [Created_On], [Created_By], [Severity])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted])
    INCLUDE ([Invoice_Messages_Id], [Created_On], Invoice_Id, Invoice_Sheet_Id)
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Message_Type]
    ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Invoice_Group_Id], [Message_Type])
    INCLUDE ([Message], [Severity])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Severity]
    ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Invoice_Group_Id], [Severity])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Severity]
    ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Severity])
    INCLUDE ([Invoice_Group_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Is_Deleted_Invoice_Group_Id]
    ON [CapsPay].[Pr_Invoice_Messages] ([Message], [Is_Deleted], [Invoice_Group_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Type_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Messages] ([Message_Type], [Is_Deleted])
    INCLUDE ([Invoice_Group_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Type_Is_Deleted_Invoice_Group_Id_Severity]
    ON [CapsPay].[Pr_Invoice_Messages] ([Message_Type], [Is_Deleted], [Invoice_Group_Id], [Severity])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Sheet_Id
    ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Sheet_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Id
    ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

-- rollback plan

/*

	DROP TABLE [CapsPay].[Pr_Invoice_Messages]

         --3) rename table
    EXEC sp_rename      
        'CapsPay.Pr_Invoice_Messages_Bkp',
		'Pr_Invoice_Messages';

	--DF_Pr_Invoice_Messages_Created_On
    EXEC sp_rename     
        'CapsPay.DF_Pr_Invoice_Messages_Bkp_Created_On',
		 'DF_Pr_Invoice_Messages_Created_On';

    --DF_Pr_Invoice_Messages_Is_Deleted
    EXEC sp_rename      
        'CapsPay.DF_Pr_Invoice_Messages_Bkp_Is_Deleted',
		 'DF_Pr_Invoice_Messages_Is_Deleted';


    --2) rename primary and Fk key constaint

    --FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group
    EXEC sp_rename       
        'CapsPay.FK_Pr_Invoice_Messages_Bkp_Invoice_Group_Id_Pr_Invoice_Group',
		'FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group';


    --FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet
    EXEC sp_rename      
        'CapsPay.FK_Pr_Invoice_Messages_Bkp_Invoice_Sheet_Id_Pr_Invoice_Sheet',
		 'FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet';

    --FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice
    EXEC sp_rename      
        'CapsPay.FK_Pr_Invoice_Messages_Bkp_Invoice_Id_Pr_Invoice',
		 'FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename      
        'CapsPay.PK_Pr_Invoice_Messages_Bkp',
		 'PK_Pr_Invoice_Messages';

*/



