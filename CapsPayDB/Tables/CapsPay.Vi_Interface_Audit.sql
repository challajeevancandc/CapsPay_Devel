CREATE TABLE [CapsPay].[Vi_Interface_Audit]
(
[Interface_Audit_Id] [bigint] NOT NULL,
[Interface_Batch_Id] [bigint] NOT NULL,
[Status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Msg] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Audit_Created_On] DEFAULT (GETDATE())
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] ADD CONSTRAINT [PK__Vi_Inter__B7C31FACC6E2E29C] PRIMARY KEY CLUSTERED  ([Interface_Audit_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Audit_Interface_Batch_Id] ON [CapsPay].[Vi_Interface_Audit] ([Interface_Batch_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Audit_Interface_Batch_Id_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vi_Interface_Audit]
ON [CapsPay].[Vi_Interface_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Interface_Audit (Interface_Audit_Id,
                                                                  Interface_Batch_Id,
                                                                  Status,
                                                                  Msg,
                                                                  Created_On)
    SELECT      dd.Interface_Audit_Id,
                dd.Interface_Batch_Id,
                dd.Status,
                dd.Msg,
                dd.Created_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Interface_Audit_Id = dd.Interface_Audit_Id
     WHERE      (   ISNULL(id.Interface_Batch_Id, 0) != ISNULL(dd.Interface_Batch_Id, 0)
               OR   ISNULL(id.Status, '') != ISNULL(dd.Status, '')
               OR   ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, ''));
END;
GO