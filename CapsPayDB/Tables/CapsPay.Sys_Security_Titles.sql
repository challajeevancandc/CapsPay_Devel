CREATE TABLE [CapsPay].[Sys_Security_Titles]
(
[Title_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Title_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Titles] ADD CONSTRAINT [PK_Sys_Security_Titles] PRIMARY KEY CLUSTERED  ([Title_Id]) ON [PRIMARY]
GO