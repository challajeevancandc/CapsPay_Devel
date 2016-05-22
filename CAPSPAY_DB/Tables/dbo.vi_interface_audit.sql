CREATE TABLE [dbo].[vi_interface_audit]
(
[idInterface_audit] [bigint] NOT NULL IDENTITY(11267, 1) NOT FOR REPLICATION,
[idinterface_batch] [bigint] NOT NULL,
[status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_datetime] [datetime] NOT NULL
)
GO
ALTER TABLE [dbo].[vi_interface_audit] ADD CONSTRAINT [PK__vi_inter__6831BA555EBB585B] PRIMARY KEY CLUSTERED  ([idInterface_audit])
GO
CREATE NONCLUSTERED INDEX [fk_interfaceAudit_interfaceBatch] ON [dbo].[vi_interface_audit] ([idinterface_batch])
GO
ALTER TABLE [dbo].[vi_interface_audit] WITH NOCHECK ADD CONSTRAINT [fk_interfaceAudit_interfaceBatch] FOREIGN KEY ([idinterface_batch]) REFERENCES [dbo].[vi_interface_batch] ([idinterface_batch])
GO
