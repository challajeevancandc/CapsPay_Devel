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
