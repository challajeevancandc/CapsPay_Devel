CREATE TABLE [CapsPay].[Rp_Report_Group]
(
[Report_Group_Id] [smallint] NOT NULL IDENTITY(80, 1) NOT FOR REPLICATION,
[Report_Group_Code] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Edit_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Edit_Copies] DEFAULT ((0)),
[Invoice_Copies] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Invoice_Copies] DEFAULT ((0)),
[Is_Break_On_Cpjn] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Break_On_Cpjn] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Group] ADD CONSTRAINT [PK_Rp_Report_Group] PRIMARY KEY CLUSTERED  ([Report_Group_Id]) ON [PRIMARY]
GO
