CREATE TABLE [CapsPay].[Sys_Security_User_History]
(
[Security_User_History_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Security_User_Id] [int] NULL,
[Salt] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Password] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_User_History] ADD CONSTRAINT [PK_Sys_Security_User_History] PRIMARY KEY CLUSTERED  ([Security_User_History_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_User_History] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_History_Security_User_Id_Sys_Security_User] FOREIGN KEY ([Security_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
