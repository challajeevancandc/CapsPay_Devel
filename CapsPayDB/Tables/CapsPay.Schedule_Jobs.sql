CREATE TABLE [CapsPay].[Schedule_Jobs]
(
[Schedule_Job_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Schedule_Job] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Job_Is_Deleted] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
[Recent_Job_Launch_Time] [datetime] NULL
CONSTRAINT [PK_Schedule_Jobs] PRIMARY KEY CLUSTERED
(
	[Schedule_Job_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Schedule_Jobs])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Jobs]
ON [CapsPay].[Schedule_Jobs]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Jobs (Schedule_Job_Id,
                                                             Schedule_Job,
                                                             Created_On,
                                                             Created_By,
                                                             Updated_On,
                                                             Updated_By,
                                                             Is_Deleted,
															 Recent_Job_Launch_Time)
    SELECT      dd.Schedule_Job_Id,
                dd.Schedule_Job,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Deleted,
				dd.Recent_Job_Launch_Time
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Schedule_Job_Id = dd.Schedule_Job_Id
     WHERE      (   ISNULL(id.Schedule_Job, '') != ISNULL(dd.Schedule_Job, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
			   OR   ISNULL(id.Recent_Job_Launch_Time, '') != ISNULL(dd.Recent_Job_Launch_Time, ''));
END;

GO