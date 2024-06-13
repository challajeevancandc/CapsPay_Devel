CREATE TABLE [CapsPay].[Studio_Plus_User_Permissions]
(
[Studio_Plus_User_Permission_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Project_Id] [int] NULL,
[Security_User_Id] [int] NULL,
[Studio_Permission_Id] [tinyint] NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Studio_Plus_User_Permissions] ADD CONSTRAINT [PK_Studio_Plus_User_Permissions] PRIMARY KEY CLUSTERED ([Studio_Plus_User_Permission_Id]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Studio_Plus_User_Permissions_Client_Id_Project_Id_Security_User_Id_Studio_Permission_Id_Is_Deleted] ON [CapsPay].[Studio_Plus_User_Permissions] ([Client_Id], [Project_Id], [Security_User_Id], [Studio_Permission_Id], [Is_Deleted]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Studio_Plus_User_Permissions]
ON [CapsPay].[Studio_Plus_User_Permissions]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Studio_Plus_User_Permissions (Studio_Plus_User_Permission_Id,
                                                                            Client_Id,
                                                                            Project_Id,
                                                                            Security_User_Id,
                                                                            Studio_Permission_Id,
                                                                            Is_Deleted,
                                                                            Created_On,
                                                                            Created_By,
                                                                            Updated_On,
                                                                            Updated_By)
    SELECT      dd.Studio_Plus_User_Permission_Id,
                dd.Client_Id,
                dd.Project_Id,
                dd.Security_User_Id,
                dd.Studio_Permission_Id,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Studio_Plus_User_Permission_Id = dd.Studio_Plus_User_Permission_Id
     WHERE      (   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
               OR   ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
               OR   ISNULL(id.Studio_Permission_Id, 0) != ISNULL(dd.Studio_Permission_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO