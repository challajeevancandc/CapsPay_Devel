CREATE TABLE [CapsPay].[File_Review_Log]
(File_Review_Log_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
 Source_Id VARCHAR(200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 Source_Type VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 File_Input_Id BIGINT NOT NULL ,
 Process_Type VARCHAR(8000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 Process_Start_Time DATETIME NOT NULL ,
 Updated_By INT NULL,
 Exception_Message VARCHAR(MAX)
 ) ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[File_Review_Log] ADD CONSTRAINT [PK_File_Review_Log] PRIMARY KEY CLUSTERED ([File_Review_Log_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_File_Review_Log_Source_Id_Source_Type] ON [CapsPay].[File_Review_Log] ([Source_Id], [Source_Type]) INCLUDE ([File_Input_Id], [Process_Type], [Process_Start_Time], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_File_Review_Log_Source_Id] ON [CapsPay].[File_Review_Log] ([Source_Id]) INCLUDE ([Process_Type]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[File_Review_Log] WITH NOCHECK ADD CONSTRAINT FK_File_Review_Log_File_Input_Id_File_Input FOREIGN KEY(File_Input_Id) REFERENCES CapsPay.File_Input(File_Input_Id)
GO

