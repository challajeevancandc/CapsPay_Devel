CREATE TABLE [CapsPay].[Schedule_Jobs]
(
[Schedule_Job_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Schedule_Job] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Job_Is_Deleted] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Jobs] ADD CONSTRAINT [PK_Schedule_Jobs] PRIMARY KEY CLUSTERED ([Schedule_Job_Id]) ON [PRIMARY]
GO
