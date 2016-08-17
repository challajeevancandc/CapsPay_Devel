CREATE TABLE [CapsPay].[Su_Work_Status]
(
[Work_Status_Id] [smallint] NOT NULL IDENTITY(263, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NULL,
[Work_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Order] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL
)
GO
ALTER TABLE [CapsPay].[Su_Work_Status] ADD CONSTRAINT [PK_Su_Work_Status] PRIMARY KEY CLUSTERED  ([Work_Status_Id])
GO
ALTER TABLE [CapsPay].[Su_Work_Status] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Status_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Su_Work_Status] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Status_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
