CREATE TABLE [CapsPay].[Rp_Report_Category]
(
[Report_Category_Id] [int] NOT NULL IDENTITY(803, 1) NOT FOR REPLICATION,
[Category_Id] [smallint] NULL,
[Report_Id] [int] NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Category_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Category_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Category_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Category] ADD CONSTRAINT [PK_Rp_Report_Category] PRIMARY KEY CLUSTERED  ([Report_Category_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Category_Id_Rp_Category] FOREIGN KEY ([Category_Id]) REFERENCES [CapsPay].[Rp_Category] ([Category_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
