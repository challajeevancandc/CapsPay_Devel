CREATE TABLE [CapsPay].[Sys_System_Status]
(
[System_Status_Id] [tinyint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Is_System_Down] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_System_Down] DEFAULT ((0)),
[System_Message] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Sys_System_Status_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Excitement_Banner_Message] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
CONSTRAINT [PK_Sys_System_Status] PRIMARY KEY CLUSTERED
(
	[System_Status_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_System_Status])
--)
--GO
