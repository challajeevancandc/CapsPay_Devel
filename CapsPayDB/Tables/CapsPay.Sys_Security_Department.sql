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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Department] PRIMARY KEY CLUSTERED
(
	[Security_Department_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Department])
--)
--GO
ALTER TABLE [CapsPay].[Sys_Security_Department] ADD CONSTRAINT [FK_Sys_Security_Department_Security_User_Id_Sys_Security_User] FOREIGN KEY ([Security_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_Department] ADD CONSTRAINT [FK_Sys_Security_Department_Supervisor_User_Id_Sys_Security_User] FOREIGN KEY ([Supervisor_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_Department]
ON [CapsPay].[Sys_Security_Department]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_Department (Security_Department_Id,
                                                                       Security_User_Id,
                                                                       Department_Name,
                                                                       Supervisor_User_Id,
                                                                       Title_Id,
                                                                       Updated_On,
                                                                       Updated_By,
                                                                       Update_Count,
                                                                       Is_Deleted)
    SELECT      dd.Security_Department_Id,
                dd.Security_User_Id,
                dd.Department_Name,
                dd.Supervisor_User_Id,
                dd.Title_Id,
                dd.Updated_On,
                dd.Updated_By,
                dd.Update_Count,
                dd.Is_Deleted
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Security_Department_Id = dd.Security_Department_Id
     WHERE      (   ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
               OR   ISNULL(id.Department_Name, '') != ISNULL(dd.Department_Name, '')
               OR   ISNULL(id.Supervisor_User_Id, 0) != ISNULL(dd.Supervisor_User_Id, 0)
               OR   ISNULL(id.Title_Id, 0) != ISNULL(dd.Title_Id, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0));
END;

GO