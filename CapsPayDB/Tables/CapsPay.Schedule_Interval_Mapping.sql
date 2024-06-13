CREATE TABLE [CapsPay].[Schedule_Interval_Mapping]
(
[Schedule_Interval_Mapping_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Schedule_Job_Id] [bigint] NULL,
[ScheduleDay_Id] [bigint] NULL,
[Schedule_Interval_Id] [bigint] NULL,
[Is_Enabled] [bit] NULL CONSTRAINT [DF_Schedule_Interval_Mapping_Is_Enabled] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Interval_Mapping_Is_Deleted] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Schedule_Interval_Mapping] PRIMARY KEY CLUSTERED
(
	[Schedule_Interval_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Schedule_Interval_Mapping])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Schedule_Interval_Mapping_Is_Enabled_Is_Deleted] ON [CapsPay].[Schedule_Interval_Mapping] (  Is_Enabled ASC  , Is_Deleted ASC  )   INCLUDE ( Schedule_Interval_Id , Schedule_Job_Id , ScheduleDay_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Schedule_Interval_Mapping_Schedule_Interval_Id_Is_Enabled_Is_Deleted] ON [CapsPay].[Schedule_Interval_Mapping] (  Schedule_Interval_Id ASC  , Is_Enabled ASC  , Is_Deleted ASC  )   INCLUDE ( Schedule_Job_Id , ScheduleDay_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Interval_Mapping]
ON [CapsPay].[Schedule_Interval_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Interval_Mapping (Schedule_Interval_Mapping_Id,
                                                                         Schedule_Job_Id,
                                                                         ScheduleDay_Id,
                                                                         Schedule_Interval_Id,
                                                                         Is_Enabled,
                                                                         Created_On,
                                                                         Created_By,
                                                                         Updated_On,
                                                                         Updated_By,
                                                                         Is_Deleted)
    SELECT      dd.Schedule_Interval_Mapping_Id,
                dd.Schedule_Job_Id,
                dd.ScheduleDay_Id,
                dd.Schedule_Interval_Id,
                dd.Is_Enabled,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Deleted
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Schedule_Interval_Mapping_Id = dd.Schedule_Interval_Mapping_Id
     WHERE      (   ISNULL(id.Schedule_Job_Id, 0) != ISNULL(dd.Schedule_Job_Id, 0)
               OR   ISNULL(id.ScheduleDay_Id, 0) != ISNULL(dd.ScheduleDay_Id, 0)
               OR   ISNULL(id.Schedule_Interval_Id, 0) != ISNULL(dd.Schedule_Interval_Id, 0)
               OR   ISNULL(id.Is_Enabled, 0) != ISNULL(dd.Is_Enabled, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0));
END;

GO