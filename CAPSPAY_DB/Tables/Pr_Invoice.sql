CREATE TABLE [CapsPay].[Pr_Invoice]
(
[Invoice_Id] [bigint] NOT NULL IDENTITY(159633, 1) NOT FOR REPLICATION,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Invoice_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pr_Invoice_Updated_By] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Pr_Invoice] ADD CONSTRAINT [PK_Pr_Invoice] PRIMARY KEY CLUSTERED  ([Invoice_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Created_On] ON [CapsPay].[Pr_Invoice] ([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Invoice_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Id], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Invoice_Num])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Num] ON [CapsPay].[Pr_Invoice] ([Invoice_Num]) INCLUDE ([Invoice_Group_Id], [Invoice_Id], [Is_Deleted])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Invoice_Id], [Invoice_Num])
GO
ALTER TABLE [CapsPay].[Pr_Invoice] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
