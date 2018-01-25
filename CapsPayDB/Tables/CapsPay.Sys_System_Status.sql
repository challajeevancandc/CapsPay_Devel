CREATE TABLE [CapsPay].[Sys_System_Status]
(
[System_Status_Id] [tinyint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Is_System_Down] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_System_Down] DEFAULT ((0)),
[System_Message] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Sys_System_Status_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_System_Status] ADD CONSTRAINT [PK_Sys_System_Status] PRIMARY KEY CLUSTERED  ([System_Status_Id]) ON [PRIMARY]
GO
