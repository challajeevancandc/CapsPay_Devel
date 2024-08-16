CREATE TABLE [CapsPay].[API_Error_Log](
	[API_Error_Log_Id] [int]  IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[API_URL_Id] [int]  CONSTRAINT [API_Error_Log_API_URL_Id] DEFAULT NULL ,
	[User_Id] [int]   CONSTRAINT [API_Error_Log_User_Id] DEFAULT NULL,
	[Created_On] [datetime] CONSTRAINT [API_Error_Log_Created_On] DEFAULT NULL
 )
GO
ALTER TABLE [CapsPay].[API_Error_Log] ADD CONSTRAINT [PK_API_Error_Log] PRIMARY KEY CLUSTERED  ([API_Error_Log_Id])
GO