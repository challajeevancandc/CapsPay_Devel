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
-- 2.) Run step 1 to 7 in one go (Line no 26 to 177 )
-- 3.) if step 2 is sucess , please run 7 and 8 steps (Line no 181 to 192 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/
SELECT YEAR(ISNULL(Created_On,Updated_On)) AS Created_Year , Is_Deleted , COUNT(*) AS  Record_Counts
FROM CapsPay.Tc_Timecard_Gross_Alloc WITH(NOLOCK)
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


    --4) rename primary key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.tc_timecard_billing_tax'))
    AND type IN ('PK','FK');
    
    */

    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Gross_Alloc',
        'PK_Tc_Timecard_Gross_Alloc_Bkp';


    --5) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Gross_Alloc',
        'Tc_Timecard_Gross_Alloc_Bkp';


    --6) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Gross_Alloc]
(
[Timecard_Gross_Alloc_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Gross_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Units] [decimal] (20, 6) NOT NULL,
[Split_Hours] [decimal] (9, 6) NOT NULL,
[Split_Gross] [decimal] (20, 6) NOT NULL,
[Is_Deleted] [smallint] NULL,
[Created_On] [datetime] NOT NULL,
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NOT NULL,
[Updated_By] [int] NOT NULL
) ON [PRIMARY]


    --7) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Gross_Alloc ON;
    INSERT INTO CapsPay.Tc_Timecard_Gross_Alloc
        (
[Timecard_Gross_Alloc_Id],
[Timecard_Gross_Id],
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
[Split_Type],
[Calc_By],
[Split_Units],
[Split_Hours],
[Split_Gross],
[Is_Deleted],
[Created_On],
[Created_By],
[Updated_On],
[Updated_By]
        )
  SELECT
gross_alloc.[Timecard_Gross_Alloc_Id],
gross_alloc.[Timecard_Gross_Id],
gross_alloc.[Tk1_Val],
gross_alloc.[Tk2_Val],
gross_alloc.[Tk3_Val],
gross_alloc.[Tk4_Val],
gross_alloc.[Tk5_Val],
gross_alloc.[Tk6_Val],
gross_alloc.[Tk7_Val],
gross_alloc.[Tk8_Val],
gross_alloc.[Tk9_Val],
gross_alloc.[Tk10_Val],
gross_alloc.[Split_Type],
gross_alloc.[Calc_By],
gross_alloc.[Split_Units],
gross_alloc.[Split_Hours],
gross_alloc.[Split_Gross],
gross_alloc.[Is_Deleted],
gross_alloc.[Created_On],
gross_alloc.[Created_By],
gross_alloc.[Updated_On],
gross_alloc.[Updated_By]
FROM
 CapsPay.Tc_Timecard_Gross_Alloc_Bkp gross_alloc WITH (NOLOCK)
  WHERE
         (
             ISNULL(Is_Deleted, 0) <> 1
             OR
                 (
                     ISNULL(Is_Deleted, 0) = 1
                     AND ISNULL(Created_On, Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                 )
         );
		 
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Gross_Alloc OFF;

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
FROM CapsPay.Tc_Timecard_Gross_Alloc_Bkp WITH (NOLOCK)
GROUP BY CASE WHEN Is_Deleted=1 AND ISNULL(Created_On,Updated_On)<DATEADD(YEAR,-1,GETDATE()) THEN 'No' ELSE 'Yes' END
UNION ALL
SELECT 'quer2' AS queryType,'Moved Records', COUNT(*)
FROM CapsPay.Tc_Timecard_Gross_Alloc WITH (NOLOCK)

--9) creating constraints

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] ADD CONSTRAINT [PK_Tc_Timecard_Gross_Alloc] PRIMARY KEY CLUSTERED  ([Timecard_Gross_Alloc_Id]) ON [PRIMARY]

--9) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON

CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Is_Deleted ON [CapsPay].[Tc_Timecard_Gross_Alloc] ([Timecard_Gross_Id], [Is_Deleted]) INCLUDE([Tk1_Val], [Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Tk10_Val],[Split_Type],[Calc_By],[Split_Units],[Split_Hours],[Split_Gross]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )  ON [PRIMARY] 
GO

/*
----ROLLBACK plan

DROP TABLE IF EXISTS capspay.Tc_Timecard_Gross_Alloc

  -- rename table

    EXEC sp_rename

        'CapsPay.Tc_Timecard_Gross_Alloc_Bkp',
        'Tc_Timecard_Gross_Alloc';

--rename PK
EXEC sp_rename
       
        'CapsPay.PK_Tc_Timecard_Gross_Alloc_Bkp',
		   'PK_Tc_Timecard_Gross_Alloc';

*/



  
  