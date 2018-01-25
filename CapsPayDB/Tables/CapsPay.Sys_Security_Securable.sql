CREATE TABLE [CapsPay].[Sys_Security_Securable]
(
[Security_Securable_Id] [int] NOT NULL IDENTITY(365, 1) NOT FOR REPLICATION,
[Securable_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Securable] ADD CONSTRAINT [PK_Sys_Security_Securable] PRIMARY KEY CLUSTERED  ([Security_Securable_Id]) ON [PRIMARY]
GO
