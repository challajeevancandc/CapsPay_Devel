CREATE TABLE [CapsPay].[Sys_Security_Question]
(
[Security_Question_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Security_Question_Text] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Security_Question] ADD CONSTRAINT [PK_Sys_Security_Question] PRIMARY KEY CLUSTERED  ([Security_Question_Id]) ON [PRIMARY]
GO
