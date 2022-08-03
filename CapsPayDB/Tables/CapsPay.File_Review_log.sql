CREATE TABLE [CapsPay].[File_Review_log]
(File_Review_Log_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
 Source_Id BIGINT null,
 Source_Type VARCHAR(5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 FILE_Input_Id INT NOT NULL CONSTRAINT [DF_File_Review_log_File_Input_Id] DEFAULT (NULL),
 Process_type VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 process_start_time DATETIME NOT NULL ,
 updated_by INT NULL
 ) ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[File_Review_log] ADD CONSTRAINT [PK_File_Review_log] PRIMARY KEY CLUSTERED ([File_Review_log_Id]) WITH (FILLFACTOR=90) ON [PRIMARY]
GO




