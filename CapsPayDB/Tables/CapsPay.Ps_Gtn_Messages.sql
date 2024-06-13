CREATE TABLE [CapsPay].[Ps_Gtn_Messages]
(
[Gtn_Messages_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Pay_Sheet_Id] [bigint] NULL,
[Message_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Message] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Gtn_Messages_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Ps_Gtn_Messages_Created_On] DEFAULT ((0)),
[Created_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] ADD CONSTRAINT [PK_Ps_Gtn_Messages] PRIMARY KEY CLUSTERED  ([Gtn_Messages_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Gtn_Messages_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Gtn_Messages_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Gtn_Messages]
ON [CapsPay].[Ps_Gtn_Messages]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Gtn_Messages
    (
        Gtn_Messages_Id,
        Invoice_Group_Id,
        Pay_Sheet_Id,
        Message_Type,
        Message,
        Is_Deleted,
        Created_On,
        Created_By
    )
    SELECT dd.Gtn_Messages_Id,
           dd.Invoice_Group_Id,
           dd.Pay_Sheet_Id,
           dd.Message_Type,
           dd.Message,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Gtn_Messages_Id = dd.Gtn_Messages_Id
    WHERE (
              ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Message_Type, '') != ISNULL(dd.Message_Type, '')
              OR ISNULL(id.Message, '') != ISNULL(dd.Message, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
          );
END;
GO