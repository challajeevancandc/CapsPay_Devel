CREATE TABLE [CapsPay].[Hg_Union_Contract]
(
[Union_Contract_Id] [int] NOT NULL IDENTITY(6356, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract] ADD CONSTRAINT [PK_Hg_Union_Contract] PRIMARY KEY CLUSTERED  ([Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_contract_id_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Contract_Id_Union_Local_Id_Is_Deleted] ON [CapsPay].[Hg_Union_Contract] ([Contract_Id], [Union_Local_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Is_Deleted]) INCLUDE ([Contract_Id], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_union_local_id_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Union_Local_Id], [Is_Deleted]) INCLUDE ([Contract_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
CREATE NONCLUSTERED INDEX IX_Hg_Union_Contract_Deduction_Is_Deleted ON [CapsPay].[Hg_Union_Contract_Deduction] ([Is_Deleted]) INCLUDE ([Union_Contract_Id],[Deduction_Type_Id],[Pay_Cycle],[Effective_Date])
GO
CREATE NONCLUSTERED INDEX IX_Hg_Union_Contract_Deduction_Is_Active_Is_Deleted ON [CapsPay].[Hg_Union_Contract_Deduction] ([Is_Active],[Is_Deleted]) INCLUDE ([Union_Contract_Id],[Pay_Cycle],[Effective_Date],[Deduction_Type_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Contract_Id_Union_Local_Id_Is_Deleted] on [CapsPay].[Hg_Union_Contract] ([Contract_Id], [Union_Local_Id], [Is_Deleted])
GO