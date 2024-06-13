CREATE TABLE [CapsPay].[Pr_Invoice_Messages]
(
[Invoice_Messages_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Id] [bigint] NULL,
[Invoice_Sheet_Id] [int] NULL,
[Message_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Message] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Messages_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Pr_Invoice_Messages_Created_On] DEFAULT ((0)),
[Created_By] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Severity] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Messages] ADD CONSTRAINT [PK_Pr_Invoice_Messages] PRIMARY KEY CLUSTERED  ([Invoice_Messages_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Invoice_Messages]
ON [CapsPay].[Pr_Invoice_Messages]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Invoice_Messages
    (
        Invoice_Messages_Id,
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type,
        Message,
        Is_Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
    SELECT dd.Invoice_Messages_Id,
           dd.Invoice_Id,
           dd.Invoice_Sheet_Id,
           dd.Message_Type,
           dd.Message,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Invoice_Group_Id,
           dd.Severity
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Messages_Id = dd.Invoice_Messages_Id
    WHERE (
              ISNULL(id.Invoice_Id, 0) != ISNULL(dd.Invoice_Id, 0)
              OR ISNULL(id.Invoice_Sheet_Id, 0) != ISNULL(dd.Invoice_Sheet_Id, 0)
              OR ISNULL(id.Message_Type, '') != ISNULL(dd.Message_Type, '')
              OR ISNULL(id.Message, '') != ISNULL(dd.Message, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Severity, '') != ISNULL(dd.Severity, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Invoice_Group_Id] ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Group_Id]) INCLUDE ([Invoice_Id], [Invoice_Sheet_Id], [Message_Type], [Message], [Is_Deleted], [Created_On], [Created_By], [Severity]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted] ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted]) INCLUDE ([Invoice_Messages_Id],[Created_On],Invoice_Id,Invoice_Sheet_Id) with drop_existing
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Message_Type] ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Invoice_Group_Id], [Message_Type]) INCLUDE ([Message], [Severity]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Severity] ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Invoice_Group_Id], [Severity]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Is_Deleted_Severity] ON [CapsPay].[Pr_Invoice_Messages] ([Is_Deleted], [Severity]) INCLUDE ([Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Is_Deleted_Invoice_Group_Id] ON [CapsPay].[Pr_Invoice_Messages] ([Message], [Is_Deleted], [Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Type_Is_Deleted] ON [CapsPay].[Pr_Invoice_Messages] ([Message_Type], [Is_Deleted]) INCLUDE ([Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Messages_Message_Type_Is_Deleted_Invoice_Group_Id_Severity] ON [CapsPay].[Pr_Invoice_Messages] ([Message_Type], [Is_Deleted], [Invoice_Group_Id], [Severity]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Sheet_Id ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Id ON [CapsPay].[Pr_Invoice_Messages] ([Invoice_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Id_Pr_Invoice] FOREIGN KEY ([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Messages_Invoice_Sheet_Id_Pr_Invoice_Sheet] FOREIGN KEY ([Invoice_Sheet_Id]) REFERENCES [CapsPay].[Pr_Invoice_Sheet] ([Invoice_Sheet_Id])
GO
