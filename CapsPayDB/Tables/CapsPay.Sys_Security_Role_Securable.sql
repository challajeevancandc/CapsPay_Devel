CREATE TABLE [CapsPay].[Sys_Security_Role_Securable]
(
[Sys_Security_Role_Securable_Id] [int] NOT NULL IDENTITY(2615, 1) NOT FOR REPLICATION,
[Security_Role_Id] [smallint] NULL,
[Security_Securable_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Role_Securable] PRIMARY KEY CLUSTERED
(
	[Sys_Security_Role_Securable_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Role_Securable])
--)
--GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Role_Id_Sys_Security_Role] FOREIGN KEY ([Security_Role_Id]) REFERENCES [CapsPay].[Sys_Security_Role] ([Security_Role_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Securable_Id_Sys_Security_Securable] FOREIGN KEY ([Security_Securable_Id]) REFERENCES [CapsPay].[Sys_Security_Securable] ([Security_Securable_Id])
GO

GO