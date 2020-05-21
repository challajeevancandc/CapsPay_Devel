
CREATE TABLE [CapsPay].[Schedule_Error_Log](
	[Audit_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Category_Id] [VARCHAR](200) NULL,
	[Error_Message] [VARCHAR](1000) NULL,
	[Is_Deleted] [BIT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Category_Type] [INT] NULL,
 )ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Error_Log] ADD CONSTRAINT [PK_Schedule_Error_Log] PRIMARY KEY CLUSTERED ([Audit_Id]) ON [PRIMARY]
GO
