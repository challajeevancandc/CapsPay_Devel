CREATE TABLE [CapsPay].[File_Review_Log]
(File_Review_Log_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
 Source_Id BIGINT null,
 Source_Type VARCHAR(5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 File_Input_Id BIGINT NOT NULL ,
 Process_Type VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 Process_Start_Time DATETIME NOT NULL ,
 Updated_By INT NULL,
 Exception_Message VARCHAR(MAX)
 ) ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[File_Review_Log] ADD CONSTRAINT [PK_File_Review_Log] PRIMARY KEY CLUSTERED ([File_Review_Log_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[File_Review_Log] WITH NOCHECK ADD CONSTRAINT FK_File_Review_Log_File_Input_Id_File_Input FOREIGN KEY(File_Input_Id) REFERENCES CapsPay.File_Input(File_Input_Id)
GO

