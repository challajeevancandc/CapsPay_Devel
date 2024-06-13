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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_User_History]
ON [CapsPay].[Sys_Security_User_History]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_User_History (Security_User_History_Id,
                                                                         Security_User_Id,
                                                                         Salt,
                                                                         Password,
                                                                         Created_On)
    SELECT      dd.Security_User_History_Id,
                dd.Security_User_Id,
                dd.Salt,
                dd.Password,
                dd.Created_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Security_User_History_Id = dd.Security_User_History_Id
     WHERE      (   ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
               OR   ISNULL(id.Salt, '') != ISNULL(dd.Salt, '')
               OR   ISNULL(id.Password, '') != ISNULL(dd.Password, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, ''));
END;

GO