SET ANSI_PADDING ON
GO

CREATE TABLE [CapsPay].[Queue_Log](
	[Audit_Id] [BIGINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Queue_Name] [VARCHAR](20) NULL,
	[Message] [VARCHAR](1000) NULL,
	[Unique_Id] [VARCHAR](100) NULL,
	[Status] [VARCHAR](10) NULL,
	[Is_Deleted] [BIT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Invoice_Group_Id] [VARCHAR](4000) NULL,
	[Is_Delete_From_Queue] [bit] NOT NULL CONSTRAINT [DF_Queue_Log_Is_Delete_From_Queue] DEFAULT ((0)),
 CONSTRAINT [PK_Queue_Log_Audit_Audit_Id] PRIMARY KEY CLUSTERED 
(
	[Audit_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO
CREATE INDEX IX_Queue_Log_Unique_Id_Status ON CapsPay.Queue_Log(Unique_Id,Status) INCLUDE(Is_Delete_From_Queue,Audit_Id,Queue_Name,Message,Invoice_Group_Id)
GO
