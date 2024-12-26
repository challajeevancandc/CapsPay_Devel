CREATE TABLE [CapsPay].[Aa_Bank_Check_Num_Audit]
(
[Bank_Check_Num_Audit_Id] [int] NOT NULL IDENTITY(118858, 1) NOT FOR REPLICATION,
[Bank_Id] [tinyint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[From_Check_Num] [bigint] NULL,
[To_Check_Num] [int] NULL,
[Updated_By] [int] NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Bank_Check_Num_Audit_Is_Deleted] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num_Audit] ADD CONSTRAINT [PK_Aa_Bank_Check_Num_Audit] PRIMARY KEY CLUSTERED  ([Bank_Check_Num_Audit_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Aa_Bank_Check_Num_Audit_Bank_Id] ON [CapsPay].[Aa_Bank_Check_Num_Audit] ([Bank_Id]) INCLUDE ([Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Aa_Bank_Check_Num_Audit] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Bank_Id], [From_Check_Num], [To_Check_Num]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Bank_Check_Num_Audit_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
