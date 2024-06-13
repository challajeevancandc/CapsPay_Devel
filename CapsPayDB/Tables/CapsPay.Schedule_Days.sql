CREATE TABLE [CapsPay].[Schedule_Days]
(
[Schedule_Day_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[ScheduleDay] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Days_Is_Deleted] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Schedule_Days] PRIMARY KEY CLUSTERED
(
	[Schedule_Day_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Schedule_Days])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Days]
ON [CapsPay].[Schedule_Days]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Days
    (
        Schedule_Day_Id,
        ScheduleDay,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Is_Deleted
    )
    SELECT dd.Schedule_Day_Id,
           dd.ScheduleDay,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Schedule_Day_Id = dd.Schedule_Day_Id
    WHERE (
              ISNULL(id.ScheduleDay, '') != ISNULL(dd.ScheduleDay, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;
GO