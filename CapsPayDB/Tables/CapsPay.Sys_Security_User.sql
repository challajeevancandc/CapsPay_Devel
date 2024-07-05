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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_User]
ON [CapsPay].[Sys_Security_User]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_User (Security_User_Id,
                                                                 Office_Id,
                                                                 Client_Id,
                                                                 Project_Id,
                                                                 User_Id,
                                                                 First_Name,
                                                                 Last_Name,
                                                                 Email,
                                                                 Is_Supervisor_Flag,
                                                                 Is_Client_Coordinator,
                                                                 Supervisor_User_Key,
                                                                 Is_Active,
                                                                 Is_Deleted,
                                                                 Update_Count,
                                                                 Updated_On,
                                                                 Updated_By,
                                                                 Is_Enforce_Password_Expire,
                                                                 Is_Internal_Ops,
                                                                 Is_Locked,
                                                                 Last_Pwd_Updated_Date,
                                                                 Num_Of_Failed_Attempts,
                                                                 Password_Expiry_Date,
                                                                 Salt,
                                                                 Password_Hash,
                                                                 Security_Question_1_Id,
                                                                 Security_Question_2_Id,
                                                                 Security_Question_3_Id,
                                                                 Security_Answer_Salt,
                                                                 Security_Answer_1_Hash,
                                                                 Security_Answer_2_Hash,
                                                                 Security_Answer_3_Hash,
                                                                 Is_Forgot_Pwd_Link_Expired,
                                                                 Phone,
                                                                 Is_External_For_All_Clients,
                                                                 Last_Login_Time)
    SELECT      dd.Security_User_Id,
                dd.Office_Id,
                dd.Client_Id,
                dd.Project_Id,
                dd.User_Id,
                dd.First_Name,
                dd.Last_Name,
                dd.Email,
                dd.Is_Supervisor_Flag,
                dd.Is_Client_Coordinator,
                dd.Supervisor_User_Key,
                dd.Is_Active,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Enforce_Password_Expire,
                dd.Is_Internal_Ops,
                dd.Is_Locked,
                dd.Last_Pwd_Updated_Date,
                dd.Num_Of_Failed_Attempts,
                dd.Password_Expiry_Date,
                dd.Salt,
                dd.Password_Hash,
                dd.Security_Question_1_Id,
                dd.Security_Question_2_Id,
                dd.Security_Question_3_Id,
                dd.Security_Answer_Salt,
                dd.Security_Answer_1_Hash,
                dd.Security_Answer_2_Hash,
                dd.Security_Answer_3_Hash,
                dd.Is_Forgot_Pwd_Link_Expired,
                dd.Phone,
                dd.Is_External_For_All_Clients,
                dd.Last_Login_Time
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Security_User_Id = dd.Security_User_Id
     WHERE      (   ISNULL(id.Office_Id, 0) != ISNULL(dd.Office_Id, 0)
               OR   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
               OR   ISNULL(id.User_Id, '') != ISNULL(dd.User_Id, '')
               OR   ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
               OR   ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
               OR   ISNULL(id.Email, '') != ISNULL(dd.Email, '')
               OR   ISNULL(id.Is_Supervisor_Flag, 0) != ISNULL(dd.Is_Supervisor_Flag, 0)
               OR   ISNULL(id.Is_Client_Coordinator, 0) != ISNULL(dd.Is_Client_Coordinator, 0)
               OR   ISNULL(id.Supervisor_User_Key, 0) != ISNULL(dd.Supervisor_User_Key, 0)
               OR   ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Enforce_Password_Expire, 0) != ISNULL(dd.Is_Enforce_Password_Expire, 0)
               OR   ISNULL(id.Is_Internal_Ops, 0) != ISNULL(dd.Is_Internal_Ops, 0)
               OR   ISNULL(id.Is_Locked, 0) != ISNULL(dd.Is_Locked, 0)
               OR   ISNULL(id.Last_Pwd_Updated_Date, '') != ISNULL(dd.Last_Pwd_Updated_Date, '')
               OR   ISNULL(id.Num_Of_Failed_Attempts, 0) != ISNULL(dd.Num_Of_Failed_Attempts, 0)
               OR   ISNULL(id.Password_Expiry_Date, '') != ISNULL(dd.Password_Expiry_Date, '')
               OR   ISNULL(id.Salt, '') != ISNULL(dd.Salt, '')
               OR   ISNULL(id.Password_Hash, '') != ISNULL(dd.Password_Hash, '')
               OR   ISNULL(id.Security_Question_1_Id, 0) != ISNULL(dd.Security_Question_1_Id, 0)
               OR   ISNULL(id.Security_Question_2_Id, 0) != ISNULL(dd.Security_Question_2_Id, 0)
               OR   ISNULL(id.Security_Question_3_Id, 0) != ISNULL(dd.Security_Question_3_Id, 0)
               OR   ISNULL(id.Security_Answer_Salt, '') != ISNULL(dd.Security_Answer_Salt, '')
               OR   ISNULL(id.Security_Answer_1_Hash, '') != ISNULL(dd.Security_Answer_1_Hash, '')
               OR   ISNULL(id.Security_Answer_2_Hash, '') != ISNULL(dd.Security_Answer_2_Hash, '')
               OR   ISNULL(id.Security_Answer_3_Hash, '') != ISNULL(dd.Security_Answer_3_Hash, '')
               OR   ISNULL(id.Is_Forgot_Pwd_Link_Expired, 0) != ISNULL(dd.Is_Forgot_Pwd_Link_Expired, 0)
               OR   ISNULL(id.Phone, '') != ISNULL(dd.Phone, '')
               OR   ISNULL(id.Is_External_For_All_Clients, 0) != ISNULL(dd.Is_External_For_All_Clients, 0)
               OR   ISNULL(id.Last_Login_Time, '') != ISNULL(dd.Last_Login_Time, ''));
END;

GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Active_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Active], [Is_Deleted]) INCLUDE ([Email], [User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Client_Coordinator_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Client_Coordinator], [Is_Deleted]) INCLUDE ([Office_Id], [First_Name], [Last_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Project_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Updated_By] ON [CapsPay].[Sys_Security_User] ([Updated_By]) INCLUDE ([User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_User_Id] ON [CapsPay].[Sys_Security_User] ([User_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Sys_Security_User_Office_Id_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Office_Id], [Is_Deleted]) INCLUDE ([First_Name], [Last_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Deleted]) INCLUDE ([User_Id], [Client_Id], [Security_Question_1_Id], [Security_Question_2_Id], [Security_Question_3_Id], [Project_Id], [Supervisor_User_Key], [Update_Count], [Updated_On], [Updated_By], [Office_Id], [Last_Name], [Is_Enforce_Password_Expire], [Is_Supervisor_Flag], [Email], [First_Name], [Is_Active], [Is_Client_Coordinator]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Active], [Is_Deleted], [Client_Id]) INCLUDE ([User_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted_Last_Login_Time] ON [CapsPay].[Sys_Security_User] ([Client_Id], [Is_Deleted], [Is_Active], [Last_Login_Time]) INCLUDE ([User_Id], [Valid_From], [Valid_To], [Updated_On], [Updated_By], [Update_Count], [Security_Answer_1_Hash], [Security_Answer_2_Hash], [Security_Answer_3_Hash], [Supervisor_User_Key], [Security_Answer_Salt], [Security_Question_1_Id], [Security_Question_2_Id], [Security_Question_3_Id], [Phone], [Salt], [Project_Id], [Office_Id], [Num_Of_Failed_Attempts], [Password_Expiry_Date], [Password_Hash], [Is_Client_Coordinator], [Is_External_For_All_Clients], [Is_Internal_Ops], [Is_Enforce_Password_Expire], [Last_Pwd_Updated_Date], [Is_Forgot_Pwd_Link_Expired], [Is_Locked], [Is_Supervisor_Flag], [Last_Name], [Email], [First_Name]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Active_Last_Login_Time] ON [CapsPay].[Sys_Security_User] ([Last_Login_Time], [Is_Active]) INCLUDE ([First_Name], [Email], [Client_Id], [Last_Name], [Is_Supervisor_Flag], [Is_Locked], [Is_Forgot_Pwd_Link_Expired], [Last_Pwd_Updated_Date], [Is_Enforce_Password_Expire], [Is_Deleted], [Is_Internal_Ops], [Is_External_For_All_Clients], [Is_Client_Coordinator], [Password_Hash], [Password_Expiry_Date], [Num_Of_Failed_Attempts], [Office_Id], [Project_Id], [Salt], [Phone], [Security_Question_3_Id], [Security_Question_2_Id], [Security_Question_1_Id], [Security_Answer_Salt], [Supervisor_User_Key], [Security_Answer_3_Hash], [Security_Answer_2_Hash], [Security_Answer_1_Hash], [Update_Count], [Updated_By], [Updated_On], [Valid_To], [Valid_From], [User_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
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
