CREATE TABLE [CapsPay].[Vi_Interface_Audit]
(
[Interface_Audit_Id] [bigint] NOT NULL,
[Interface_Batch_Id] [bigint] NOT NULL,
[Status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Audit_Created_On] DEFAULT (getdate())
)
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] ADD CONSTRAINT [PK__Vi_Inter__B7C31FACA516F4F8] PRIMARY KEY CLUSTERED  ([Interface_Audit_Id])
GO
CREATE NONCLUSTERED INDEX [fk_interfaceAudit_interfaceBatch] ON [CapsPay].[Vi_Interface_Audit] ([Interface_Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] WITH NOCHECK ADD CONSTRAINT [Fk_Interface_Audit_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Audit_Interface_Batch_Id_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
