CREATE TABLE [CapsPay].[Schedule_Days]
(
[Schedule_Day_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[ScheduleDay] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Days_Is_Deleted] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Days] ADD CONSTRAINT [PK_Schedule_Days] PRIMARY KEY CLUSTERED ([Schedule_Day_Id]) ON [PRIMARY]
GO
