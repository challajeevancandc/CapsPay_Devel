CREATE TABLE [CapsPay].[Sys_Security_Role]
(
[Security_Role_Id] [smallint] NOT NULL IDENTITY(73, 1) NOT FOR REPLICATION,
[Role_Name] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Role] ADD CONSTRAINT [PK_Sys_Security_Role] PRIMARY KEY CLUSTERED  ([Security_Role_Id]) ON [PRIMARY]
GO
