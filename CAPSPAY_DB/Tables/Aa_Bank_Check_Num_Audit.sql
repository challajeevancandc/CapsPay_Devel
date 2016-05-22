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
)
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num_Audit] ADD CONSTRAINT [PK_Aa_Bank_Check_Num_Audit] PRIMARY KEY CLUSTERED  ([Bank_Check_Num_Audit_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Aa_Bank_Check_Num_Audit] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Bank_Id], [From_Check_Num], [To_Check_Num])
GO
