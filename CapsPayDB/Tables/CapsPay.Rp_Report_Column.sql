CREATE TABLE [CapsPay].[Rp_Report_Column]
(
[Report_Column_Id] [smallint] NOT NULL IDENTITY(130, 1) NOT FOR REPLICATION,
[Report_Id] [int] NULL,
[Report_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Column_Id] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Column_Name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Payment] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Payment] DEFAULT ((0)),
[Is_Fee] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Fee] DEFAULT ((0)),
[Is_Deduct] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Deduct] DEFAULT ((0)),
[Is_Perf] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Perf] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Column_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Column] ADD CONSTRAINT [PK_Rp_Report_Column] PRIMARY KEY CLUSTERED  ([Report_Column_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Column] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Column_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
