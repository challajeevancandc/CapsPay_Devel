CREATE TABLE [CapsPay].[Sys_Security_User]
(
[Security_User_Id] [int] NOT NULL IDENTITY(9070, 1) NOT FOR REPLICATION,
[Office_Id] [tinyint] NULL,
[Client_Id] [int] NULL,
[Project_Id] [int] NULL,
[User_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Name] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Supervisor_Flag] [bit] NULL,
[Is_Client_Coordinator] [BIT] NULL CONSTRAINT [DF_Sys_Security_User_Is_Client_Coordinator] DEFAULT ((0)),
[Supervisor_User_Key] [INT] NULL,
[Is_Active] [BIT] NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Enforce_Password_Expire] [bit] NULL CONSTRAINT [DF_Sys_Security_User_Is_Enforce_Password_Expire] DEFAULT ((0)),
[Is_Internal_Ops] [bit] NULL CONSTRAINT [DF_Sys_Security_User_Is_Internal_Ops] DEFAULT ((0)),
[Is_Locked] [bit] NULL CONSTRAINT [DF_Sys_Security_User_Is_Locked] DEFAULT ((0)),
[Last_Pwd_Updated_Date] [datetime] NULL,
[Num_Of_Failed_Attempts] [smallint] NULL CONSTRAINT [DF_Sys_Security_User_Num_Of_Failed_Attempts] DEFAULT ((0)),
[Password_Expiry_Date] [datetime] NULL,
[Salt] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Password_Hash] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_Question_1_Id] [int] NULL,
[Security_Question_2_Id] [int] NULL,
[Security_Question_3_Id] [int] NULL,
[Security_Answer_Salt] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_Answer_1_Hash] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_Answer_2_Hash] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_Answer_3_Hash] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Forgot_Pwd_Link_Expired] [bit] NULL,
[Phone] [varchar] (15) NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_External_For_All_Clients] BIT NULL DEFAULT((0)),
[Last_Login_Time] [datetime] NULL
CONSTRAINT [PK_Sys_Security_User] PRIMARY KEY CLUSTERED
(
	[Security_User_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_User] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Active_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Active], [Is_Deleted]) INCLUDE ([Email], [User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Client_Coordinator_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Client_Coordinator], [Is_Deleted]) INCLUDE ([Office_Id], [First_Name], [Last_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Deleted]) INCLUDE ([Office_Id], [Client_Id], [Project_Id], [User_Id], [First_Name], [Last_Name], [Email], [Is_Supervisor_Flag], [Is_Client_Coordinator], [Supervisor_User_Key], [Is_Active], [Update_Count], [Updated_On], [Updated_By], [Is_Enforce_Password_Expire]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Project_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Updated_By] ON [CapsPay].[Sys_Security_User] ([Updated_By]) INCLUDE ([User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_User_Id] ON [CapsPay].[Sys_Security_User] ([User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Sys_Security_User_Office_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Office_Id], [Is_Deleted]) INCLUDE ([First_Name], [Last_Name]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Security_Question_1_Id_Sys_Security_Question] FOREIGN KEY ([Security_Question_1_Id]) REFERENCES [CapsPay].[Sys_Security_Question] ([Security_Question_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Security_Question_2_Id_Sys_Security_Question] FOREIGN KEY ([Security_Question_2_Id]) REFERENCES [CapsPay].[Sys_Security_Question] ([Security_Question_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_User] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_User_Security_Question_3_Id_Sys_Security_Question] FOREIGN KEY ([Security_Question_3_Id]) REFERENCES [CapsPay].[Sys_Security_Question] ([Security_Question_Id])
GO
