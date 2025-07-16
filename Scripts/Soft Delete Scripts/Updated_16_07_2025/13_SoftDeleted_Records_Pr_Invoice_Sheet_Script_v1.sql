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
    CapsPay.Pr_Invoice_Sheet WITH (NOLOCK)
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

    --DF_Pr_Invoice_Sheet_Is_Deleted
    EXEC sp_rename
        'CapsPay.DF_Pr_Invoice_Sheet_Is_Deleted',
        'DF_Pr_Invoice_Sheet_Bkp_Is_Deleted';

    --DF_Pr_Invoice_Sheet_Is_Error
    EXEC sp_rename
        'CapsPay.DF_Pr_Invoice_Sheet_Is_Error',
        'DF_Pr_Invoice_Sheet_Bkp_Is_Error';

    --DF_Pr_Invoice_Sheet_Update_Count
    EXEC sp_rename
        'CapsPay.DF_Pr_Invoice_Sheet_Update_Count',
        'DF_Pr_Invoice_Sheet_Bkp_Update_Count';


    --2) rename primary and Fk key constaint

    /*
    
			SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
			FROM sys.objects
			WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
			AND type IN ('PK');
    
			*/

    --FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee',
        'FK_Pr_Invoice_Sheet_Bkp_Eor_Employee_Id_Eo_Eor_Employee';


    --FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee',
        'FK_Pr_Invoice_Sheet_Bkp_Project_Employee_Id_Em_Project_Employee';


    --FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice
    EXEC sp_rename
        'CapsPay.FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice',
        'FK_Pr_Invoice_Sheet_Bkp_Invoice_Id_Pr_Invoice';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename
        'CapsPay.PK_Pr_Invoice_Sheet',
        'PK_Pr_Invoice_Sheet_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Pr_Invoice_Sheet',
        'Pr_Invoice_Sheet_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Pr_Invoice_Sheet]
        (
            [Invoice_Sheet_Id]    [INT]      NOT NULL IDENTITY(1960303, 1)NOT FOR REPLICATION,
            [Invoice_Id]          [BIGINT]   NULL,
            [Pay_Date]            [DATE]     NULL,
            [Pay_Year]            [INT]      NULL,
            [Pay_Year_Month]      [INT]      NULL,
            [Project_Employee_Id] [INT]      NULL,
            [Eor_Employee_Id]     [INT]      NULL,
            [Is_Error]            [BIT]      NULL
                CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Error]
                    DEFAULT ((0)),
            [Is_Deleted]          [BIT]      NULL
                CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Deleted]
                    DEFAULT ((0)),
            [Update_Count]        [INT]      NULL
                CONSTRAINT [DF_Pr_Invoice_Sheet_Update_Count]
                    DEFAULT ((0)),
            [Created_On]          [DATETIME] NULL,
            [Updated_On]          [DATETIME] NULL,
            [Updated_By]          [INT]      NULL
        ) ON [PRIMARY];


    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Pr_Invoice_Sheet ON;
    INSERT INTO CapsPay.Pr_Invoice_Sheet
        (
			Invoice_Sheet_Id,
            Invoice_Id,
            Pay_Date,
            Pay_Year,
            Pay_Year_Month,
            Project_Employee_Id,
            Eor_Employee_Id,
            Is_Error,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By
        )
      SELECT
            pis.Invoice_Sheet_Id,
            pis.Invoice_Id,
            pis.Pay_Date,
            pis.Pay_Year,
            pis.Pay_Year_Month,
            pis.Project_Employee_Id,
            pis.Eor_Employee_Id,
            pis.Is_Error,
            pis.Is_Deleted,
            pis.Update_Count,
            pis.Created_On,
            pis.Updated_On,
            pis.Updated_By
                FROM
                    CapsPay.Pr_Invoice_Sheet_Bkp pis WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(pis.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(pis.Is_Deleted, 0) = 1
                                AND ISNULL(pis.Created_On, pis.updated_on) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Pr_Invoice_Sheet OFF;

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
    CapsPay.Pr_Invoice_Sheet_Bkp WITH (NOLOCK)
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
    CapsPay.Pr_Invoice_Sheet WITH (NOLOCK);

--7) createing constraints



GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet]
ADD
    CONSTRAINT [PK_Pr_Invoice_Sheet]
    PRIMARY KEY CLUSTERED ([Invoice_Sheet_Id]) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee]
    FOREIGN KEY ([Eor_Employee_Id])
    REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id]);
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice]
    FOREIGN KEY ([Invoice_Id])
    REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id]);
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK
ADD
    CONSTRAINT [FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee]
    FOREIGN KEY ([Project_Employee_Id])
    REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id]);
GO


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON


CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted])
    INCLUDE ([Invoice_Id], [Invoice_Sheet_Id], [Project_Employee_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted_Pay_Date]
    ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted], [Pay_Date])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Sheet] ([Invoice_Id], [Is_Deleted], [Eor_Employee_Id], [Pay_Date])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Project_Employee_Id_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Sheet] ([Project_Employee_Id], [Is_Deleted])
    INCLUDE ([Invoice_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Is_Deleted]
    ON [CapsPay].[Pr_Invoice_Sheet] ([Is_Deleted])
    INCLUDE ([Project_Employee_Id], [Invoice_Id], [Eor_Employee_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];

-- rollback plan

/*
	  DROP TABLE [CapsPay].[Pr_Invoice_Sheet]

    --3) rename table

    EXEC sp_rename
       
        'CapsPay.Pr_Invoice_Sheet_Bkp',
		 'Pr_Invoice_Sheet';

	--DF_Pr_Invoice_Sheet_Is_Deleted
    EXEC sp_rename
        
        'CapsPay.DF_Pr_Invoice_Sheet_Bkp_Is_Deleted',
		'DF_Pr_Invoice_Sheet_Is_Deleted';

    --DF_Pr_Invoice_Sheet_Is_Error
    EXEC sp_rename        
        'CapsPay.DF_Pr_Invoice_Sheet_Bkp_Is_Error',
		'DF_Pr_Invoice_Sheet_Is_Error';

    --DF_Pr_Invoice_Sheet_Update_Count
    EXEC sp_rename     
        'CapsPay.DF_Pr_Invoice_Sheet_Bkp_Update_Count',
		'DF_Pr_Invoice_Sheet_Update_Count';


    --2) rename primary and Fk key constaint


    --FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee
    EXEC sp_rename
       
        'CapsPay.FK_Pr_Invoice_Sheet_Bkp_Eor_Employee_Id_Eo_Eor_Employee',
		 'FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee';


    --FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee
    EXEC sp_rename      
        'CapsPay.FK_Pr_Invoice_Sheet_Bkp_Project_Employee_Id_Em_Project_Employee',
		'FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee';


    --FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice
    EXEC sp_rename   
        'CapsPay.FK_Pr_Invoice_Sheet_Bkp_Invoice_Id_Pr_Invoice',
		'FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice';


    --PK_Pr_Invoice_Messages
    EXEC sp_rename       
        'CapsPay.PK_Pr_Invoice_Sheet_Bkp',
		'PK_Pr_Invoice_Sheet';

*/