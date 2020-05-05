CREATE TABLE [CapsPay].[Checkstub_Interval]
(
[Interval_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Interval] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Enabled] [bit] NULL CONSTRAINT [DF_Checkstub_Interval_Is_Enabled] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[created_By] [int] NULL,
[Is_Test] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Checkstub_Interval] ADD CONSTRAINT [PK_Checkstub_Interval] PRIMARY KEY CLUSTERED ([Interval_Id]) ON [PRIMARY]
GO

