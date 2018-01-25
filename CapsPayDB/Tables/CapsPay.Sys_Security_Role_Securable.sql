CREATE TABLE [CapsPay].[Sys_Security_Role_Securable]
(
[Sys_Security_Role_Securable_Id] [int] NOT NULL IDENTITY(2615, 1) NOT FOR REPLICATION,
[Security_Role_Id] [smallint] NULL,
[Security_Securable_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] ADD CONSTRAINT [PK_Sys_Security_Role_Securable] PRIMARY KEY CLUSTERED  ([Sys_Security_Role_Securable_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Role_Id_Sys_Security_Role] FOREIGN KEY ([Security_Role_Id]) REFERENCES [CapsPay].[Sys_Security_Role] ([Security_Role_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Securable_Id_Sys_Security_Securable] FOREIGN KEY ([Security_Securable_Id]) REFERENCES [CapsPay].[Sys_Security_Securable] ([Security_Securable_Id])
GO
