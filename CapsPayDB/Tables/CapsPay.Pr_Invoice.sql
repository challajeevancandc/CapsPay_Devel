CREATE TABLE [CapsPay].[Pr_Invoice]
(
[Invoice_Id] [bigint] NOT NULL IDENTITY(159633, 1) NOT FOR REPLICATION,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Invoice_Update_Count] DEFAULT ((0)),
[Created_On] [DATETIME] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL CONSTRAINT [DF_Pr_Invoice_Updated_By] DEFAULT ((0)),
[Payment_Due_On] [DATETIME] NULL,
[Is_Payment_On_Hold] [BIT] NOT NULL CONSTRAINT [pr_invoice_is_payment_on_hold] DEFAULT ((0)),
[Credit_Terms] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [pr_invoice_credit_terms] DEFAULT (''),
[Invoice_Balance] [DECIMAL] (18, 2) NOT NULL CONSTRAINT [pr_invoice_Invoice_Balance] DEFAULT ((0)),
[Sage_Exported_On] DATETIME NUll
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice] ADD CONSTRAINT [PK_Pr_Invoice] PRIMARY KEY CLUSTERED  ([Invoice_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Created_On] ON [CapsPay].[Pr_Invoice] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Invoice_Id], [Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Id], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Num] ON [CapsPay].[Pr_Invoice] ([Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Is_Deleted]) INCLUDE ([Updated_On], [Invoice_Id], [Credit_Terms], [Invoice_Balance], [Invoice_Group_Id], [Invoice_Num], [Is_Payment_On_Hold], [Payment_Due_On]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Is_Deleted_Credit_Terms] ON [CapsPay].[Pr_Invoice] ([Is_Deleted], [Credit_Terms]) INCLUDE ([Invoice_Num], [Invoice_Group_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_pr_invoice]
ON [CapsPay].[Pr_Invoice]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Invoice
    (
        Invoice_Id,
        Invoice_Num,
        Invoice_Group_Id,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Payment_Due_On,
        Is_Payment_On_Hold,
        Credit_Terms,
        Invoice_Balance,
        Sage_Exported_On
    )
    SELECT dd.Invoice_Id,
           dd.Invoice_Num,
           dd.Invoice_Group_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Payment_Due_On,
           dd.Is_Payment_On_Hold,
           dd.Credit_Terms,
           dd.Invoice_Balance,
           dd.Sage_Exported_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Id = dd.Invoice_Id
    WHERE (
              ISNULL(id.Invoice_Num, 0) != ISNULL(dd.Invoice_Num, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Payment_Due_On, '') != ISNULL(dd.Payment_Due_On, '')
              OR ISNULL(id.Is_Payment_On_Hold, 0) != ISNULL(dd.Is_Payment_On_Hold, 0)
              OR ISNULL(id.Credit_Terms, '') != ISNULL(dd.Credit_Terms, '')
              OR ISNULL(id.Invoice_Balance, 0) != ISNULL(dd.Invoice_Balance, 0)
              OR ISNULL(id.Sage_Exported_On, '') != ISNULL(dd.Sage_Exported_On, '')

          );
END;
GO
