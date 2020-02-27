CREATE TABLE [CapsPay].[Schedule_Days]
(
[Day_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Day] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[created_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Days_Is_Deleted] DEFAULT ((0)),
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Days] ADD CONSTRAINT [PK_Schedule_Days] PRIMARY KEY CLUSTERED ([Day_Id]) ON [PRIMARY]
GO