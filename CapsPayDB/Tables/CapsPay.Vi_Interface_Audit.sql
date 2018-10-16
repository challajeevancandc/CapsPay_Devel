CREATE TABLE [CapsPay].[Vi_Interface_Audit]
(
[Interface_Audit_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Interface_Batch_Id] [bigint] NOT NULL,
[Status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Msg] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Audit_Created_On] DEFAULT (getdate())
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] ADD CONSTRAINT [PK__Vi_Inter__B7C31FACC6E2E29C] PRIMARY KEY CLUSTERED  ([Interface_Audit_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Audit_Interface_Batch_Id] ON [CapsPay].[Vi_Interface_Audit] ([Interface_Batch_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Audit_Interface_Batch_Id_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
