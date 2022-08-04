CREATE TABLE [CapsPay].[File_Review_log]
(File_Review_Log_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
 Source_Id BIGINT null,
 Source_Type VARCHAR(5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 File_Input_Id [uniqueidentifier] NOT NULL CONSTRAINT [DF_File_Review_log_File_Input_Id] DEFAULT (newsequentialid()),
 Process_Type VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 Process_Start_Time DATETIME NOT NULL ,
 Updated_By INT NULL
 ) ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[File_Review_Log] ADD CONSTRAINT [PK_File_Review_Log] PRIMARY KEY CLUSTERED ([File_Review_Log_Id]) WITH (FILLFACTOR=90) ON [PRIMARY]
GO


