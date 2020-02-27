CREATE TABLE [CapsPay].[Schedule_Intervals]
(
[Interval_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Interval] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[created_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Intervals] ADD CONSTRAINT [PK_Schedule_Intervals] PRIMARY KEY CLUSTERED ([Interval_Id]) ON [PRIMARY]
GO

