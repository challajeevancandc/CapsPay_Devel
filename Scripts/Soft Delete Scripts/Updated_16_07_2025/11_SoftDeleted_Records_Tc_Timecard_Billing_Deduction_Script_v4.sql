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
-- 2.) Run step 1 to 7 in one go (Line no 26 to 242 )
-- 3.) if step 2 is sucess , please run 7 and 8 steps (Line no 246 to 265 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/
SELECT YEAR(ISNULL(Created_On,Updated_On)) AS Created_Year , Is_Deleted , COUNT(*) AS  Record_Counts
FROM CapsPay.Tc_Timecard_Billing_Deduction WITH(NOLOCK)
GROUP BY YEAR(ISNULL(Created_On,Updated_On)) , Is_Deleted

BEGIN TRY
    BEGIN TRAN movetablerecords;
  
    --3) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.tc_timecard_billing_tax'))
    AND type IN ('D');
    
    */

    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Is_Flat',
        'DF_Tc_Timecard_Billing_Deduction_Bkp_Is_Flat';
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Country',
        'DF_Tc_Timecard_Billing_Deduction_Bkp_Country';
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Is_Deleted',
        'DF_Tc_Timecard_Billing_Deduction_Bkp_Is_Deleted';
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Update_Count',
        'DF_Tc_Timecard_Billing_Deduction_Bkp_Update_Count';
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num',
        'FK_Tc_Timecard_Billing_Deduction_Bkp_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num';
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Pr_Deduction_Type',
        'FK_Tc_Timecard_Billing_Deduction_Bkp_Deduction_Type_Id_Pr_Deduction_Type';
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Schedule_Occupation_Id_Hg_Schedule_Occupation',
        'FK_Tc_Timecard_Billing_Deduction_Bkp_Schedule_Occupation_Id_Hg_Schedule_Occupation';
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Billing_Deduction_Bkp_Timecard_Header_Id_Tc_Timecard_Header';

    --4) rename primary key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.tc_timecard_billing_tax'))
    AND type IN ('PK','FK');
    
    */

    EXEC sp_rename
        'CapsPay.PK__Tc_Timec__A53EEDE880880C15',
         'PK__Tc_Timec__A53EEDE880880C15_Bkp';


    --5) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Billing_Deduction',
        'Tc_Timecard_Billing_Deduction_Bkp';


    --6) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

   CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Deduction]
(
[Timecard_Billing_Deduction_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Deduction_Type_Id] [int] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_Date] [date] NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Flat] DEFAULT ((0)),
[Amount_Billed_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Country] DEFAULT ('US'),
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] SPARSE NULL,
[Tk1_Val_Fringe] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk_Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL
) ON [PRIMARY]

    --7) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Billing_Deduction ON;
    INSERT INTO CapsPay.Tc_Timecard_Billing_Deduction
        (
[Timecard_Billing_Deduction_Id],
[Timecard_Header_Id],
[Deduction_Type_Id],
[Schedule_Occupation_Id],
[Work_Date],
[Work_State],
[Is_Flat],
[Amount_Billed_On],
[Taxable_Amount],
[Tax_Rate],
[Calc_By],
[Amount],
[Description],
[Country],
[State],
[Client_Prod_Job_Num_Id],
[Tk1_Val_Fringe],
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
[Tk_Work_State],
[Is_Deleted],
[Update_Count],
[Created_On],
[Updated_On] ,
[Updated_By],
[Temp_Id] 
        )
SELECT
deduction.[Timecard_Billing_Deduction_Id],
deduction.[Timecard_Header_Id],
deduction.[Deduction_Type_Id],
deduction.[Schedule_Occupation_Id],
deduction.[Work_Date],
deduction.[Work_State],
deduction.[Is_Flat],
deduction.[Amount_Billed_On],
deduction.[Taxable_Amount],
deduction.[Tax_Rate],
deduction.[Calc_By],
deduction.[Amount],
deduction.[Description],
deduction.[Country],
deduction.[State],
deduction.[Client_Prod_Job_Num_Id],
deduction.[Tk1_Val_Fringe],
deduction.[Tk1_Val],
deduction.[Tk2_Val],
deduction.[Tk3_Val],
deduction.[Tk4_Val],
deduction.[Tk5_Val],
deduction.[Tk6_Val],
deduction.[Tk7_Val],
deduction.[Tk8_Val],
deduction.[Tk9_Val],
deduction.[Tk10_Val],
deduction.[Tk_Work_State],
deduction.[Is_Deleted],
deduction.[Update_Count],
deduction.[Created_On],
deduction.[Updated_On] ,
deduction.[Updated_By],
deduction.[Temp_Id] 
 FROM
 CapsPay.Tc_Timecard_Billing_Deduction_Bkp deduction WITH (NOLOCK)
  WHERE
         (
             ISNULL(Is_Deleted, 0) <> 1
             OR
                 (
                     ISNULL(Is_Deleted, 0) = 1
                     AND ISNULL(Created_On, Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                 )
         );

SET IDENTITY_INSERT CapsPay.Tc_Timecard_Billing_Deduction OFF;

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

--8) verify records count

SELECT 'query1' AS queryType, CASE WHEN Is_Deleted=1 AND ISNULL(Created_On,Updated_On)<DATEADD(YEAR,-1,GETDATE()) THEN 'No' ELSE 'Yes' END AS Records_Qualified_To_Move, COUNT(*) AS Records_Count
FROM CapsPay.Tc_Timecard_Billing_Deduction_Bkp WITH (NOLOCK)
GROUP BY CASE WHEN Is_Deleted=1 AND ISNULL(Created_On,Updated_On)<DATEADD(YEAR,-1,GETDATE()) THEN 'No' ELSE 'Yes' END
UNION ALL
SELECT 'query2' AS queryType,'Moved Records', COUNT(*)
FROM CapsPay.Tc_Timecard_Billing_Deduction WITH (NOLOCK)


--9) creating constraints


ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] ADD CONSTRAINT [PK__Tc_Timec__A53EEDE880880C15] PRIMARY KEY CLUSTERED  ([Timecard_Billing_Deduction_Id]) ON [PRIMARY]
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])


--10) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Deduction_Type_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Timecard_Header_Id], [Work_State])  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Client_Prod_Job_Num_Id], [Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [Timecard_Billing_Deduction_Id], [Timecard_Header_Id], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Date], [Work_State]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_State] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([State]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )  ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Calc_By], [Client_Prod_Job_Num_Id], [Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [State], [Tax_Rate], [Taxable_Amount], [Tk_Work_State], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Work_Date], [Work_State]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Tk1_Val_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Tk1_Val], [Is_Deleted]) INCLUDE ([Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [Timecard_Billing_Deduction_Id], [Timecard_Header_Id], [Work_Date], [Work_State]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )  ON [PRIMARY]
GO

-- Rollback plan

/*

    --) drop table 
	DROP TABLE CapsPay.Tc_Timecard_Billing_Deduction
    --5) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Billing_Deduction_Bkp',
		 'Tc_Timecard_Billing_Deduction';

    --5) rename DF 
	 EXEC sp_rename       
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Bkp_Is_Flat',
		'DF_Tc_Timecard_Billing_Deduction_Is_Flat';
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Bkp_Country',
		 'DF_Tc_Timecard_Billing_Deduction_Country';
    EXEC sp_rename    
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Bkp_Is_Deleted',
		 'DF_Tc_Timecard_Billing_Deduction_Is_Deleted';
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Billing_Deduction_Bkp_Update_Count',
		 'DF_Tc_Timecard_Billing_Deduction_Update_Count';

	 --5) rename FK 
    EXEC sp_rename        
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Bkp_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num',
		'FK_Tc_Timecard_Billing_Deduction_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num';
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Bkp_Deduction_Type_Id_Pr_Deduction_Type',
		'FK_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Pr_Deduction_Type';
    EXEC sp_rename       
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Bkp_Schedule_Occupation_Id_Hg_Schedule_Occupation',
		 'FK_Tc_Timecard_Billing_Deduction_Schedule_Occupation_Id_Hg_Schedule_Occupation';
    EXEC sp_rename       
        'CapsPay.FK_Tc_Timecard_Billing_Deduction_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		 'FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header';

    --4) rename primary key 

    EXEC sp_rename
         'CapsPay.PK__Tc_Timec__A53EEDE880880C15_Bkp',
		 'PK__Tc_Timec__A53EEDE880880C15';

*/


