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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Interval_Mapping] ADD CONSTRAINT [PK_Schedule_Interval_Mapping] PRIMARY KEY CLUSTERED ([Schedule_Interval_Mapping_Id]) ON [PRIMARY]
GO