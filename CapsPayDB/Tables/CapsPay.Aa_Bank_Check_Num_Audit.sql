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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Bank_Check_Num_Audit]
ON [CapsPay].[Aa_Bank_Check_Num_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Bank_Check_Num_Audit
    (
        Bank_Check_Num_Audit_Id,
        Bank_Id,
        Invoice_Group_Id,
        From_Check_Num,
        To_Check_Num,
        Updated_By,
        Created_On,
        Is_Deleted
    )
    SELECT dd.Bank_Check_Num_Audit_Id,
           dd.Bank_Id,
           dd.Invoice_Group_Id,
           dd.From_Check_Num,
           dd.To_Check_Num,
           dd.Updated_By,
           dd.Created_On,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Bank_Check_Num_Audit_Id = dd.Bank_Check_Num_Audit_Id
    WHERE (
              ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.From_Check_Num, 0) != ISNULL(dd.From_Check_Num, 0)
              OR ISNULL(id.To_Check_Num, 0) != ISNULL(dd.To_Check_Num, 0)
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;
GO