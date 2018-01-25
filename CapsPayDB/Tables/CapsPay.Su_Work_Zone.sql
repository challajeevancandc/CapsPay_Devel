CREATE TABLE [CapsPay].[Su_Work_Zone]
(
[Work_Zone_Id] [smallint] NOT NULL IDENTITY(64, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone_Order] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Work_Zone] ADD CONSTRAINT [PK_Su_Work_Zone] PRIMARY KEY CLUSTERED  ([Work_Zone_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Work_Zone] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Zone_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Su_Work_Zone] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Zone_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
