
CREATE TABLE [CapsPay].[Schedule_Error_Log](
	[Schedule_Error_Log_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Key_Value] [VARCHAR](200) NULL,
	[Error_Message] [VARCHAR](1000) NULL,
	[Is_Deleted] [BIT] NULL,
	[Created_On] [DATETIME] NULL,
	[Schedule_Job_Id] [INT] NULL,
 )ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Error_Log] ADD CONSTRAINT [PK_Schedule_Error_Log] PRIMARY KEY CLUSTERED ([Schedule_Error_Log_Id]) ON [PRIMARY]
GO
