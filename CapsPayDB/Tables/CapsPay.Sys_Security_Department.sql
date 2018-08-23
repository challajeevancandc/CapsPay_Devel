CREATE TABLE [CapsPay].[Sys_Security_Department]
(
[Security_Department_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Security_User_Id] [int] NULL,
[Department_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Supervisor_User_Id] [int] NULL CONSTRAINT [DF__Sys_Secur__Super__566E88C8] DEFAULT (NULL),
[Title_Id] [int] NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Sys_Secur__Updat__5762AD01] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF__Sys_Secur__Updat__5856D13A] DEFAULT ((0)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__Sys_Secur__Is_De__594AF573] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Department] ADD CONSTRAINT [PK_Sys_Security_Department] PRIMARY KEY CLUSTERED  ([Security_Department_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Department] ADD CONSTRAINT [FK_Sys_Security_Department_Security_User_Id_Sys_Security_User] FOREIGN KEY ([Security_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_Department] ADD CONSTRAINT [FK_Sys_Security_Department_Supervisor_User_Id_Sys_Security_User] FOREIGN KEY ([Supervisor_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
