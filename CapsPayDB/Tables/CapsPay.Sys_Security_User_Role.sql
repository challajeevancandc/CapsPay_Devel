CREATE TABLE [CapsPay].[Sys_Security_User_Role]
(
[Security_User_Role_Id] [int] NOT NULL IDENTITY(11864, 1) NOT FOR REPLICATION,
[Security_User_Id] [int] NULL,
[Security_Role_Id] [smallint] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_User_Role] PRIMARY KEY CLUSTERED
(
	[Security_User_Role_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_User_Role])
--)
--GO
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Role_Is_Deleted] ON [CapsPay].[Sys_Security_User_Role] ([Is_Deleted]) INCLUDE ([Security_Role_Id], [Security_User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Role_Security_User_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User_Role] ([Security_User_Id], [Is_Deleted]) INCLUDE ([Security_Role_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Role_Security_User_Id_Security_Role_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User_Role] ([Security_User_Id], [Security_Role_Id], [Is_Deleted]) INCLUDE ([Security_User_Role_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_User_Role] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Role_Security_Role_Id_Sys_Security_Role] FOREIGN KEY ([Security_Role_Id]) REFERENCES [CapsPay].[Sys_Security_Role] ([Security_Role_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User_Role] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Role_Security_User_Id_Sys_Security_User] FOREIGN KEY ([Security_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
