CREATE TABLE [CapsPay].[File_Review_Log]
(File_Review_Log_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
 Source_Id BIGINT null,
 Source_Type VARCHAR(5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_File_Review_Log]
ON [CapsPay].[File_Review_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.File_Review_Log
    (
        File_Review_Log_Id,
        Source_Id,
        Source_Type,
        File_Input_Id,
        Process_Type,
        Process_Start_Time,
        Updated_By,
        Exception_Message
    )
    SELECT dd.File_Review_Log_Id,
           dd.Source_Id,
           dd.Source_Type,
           dd.File_Input_Id,
           dd.Process_Type,
           dd.Process_Start_Time,
           dd.Updated_By,
           dd.Exception_Message
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.File_Review_Log_Id = dd.File_Review_Log_Id
    WHERE (
              ISNULL(id.Source_Id, 0) != ISNULL(dd.Source_Id, 0)
              OR ISNULL(id.Source_Type, '') != ISNULL(dd.Source_Type, '')
              OR ISNULL(id.File_Input_Id, 0) != ISNULL(dd.File_Input_Id, 0)
              OR ISNULL(id.Process_Type, '') != ISNULL(dd.Process_Type, '')
              OR ISNULL(id.Process_Start_Time, '') != ISNULL(dd.Process_Start_Time, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Exception_Message, '') != ISNULL(dd.Exception_Message, '')
          );
END;

GO
