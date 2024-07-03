CREATE TABLE [CapsPay].[File_Input]
(
[File_Input_Id] BIGINT IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
[Batch_Id] [BIGINT],
[Upload_File_Name] [VARCHAR] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Reference_Id] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Reviewed] [bit] NOT NULL CONSTRAINT [DF_File_Input_Is_Reviewed] DEFAULT ((0)),
[File_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_File_Input_Created_On] DEFAULT GETDATE(),
[Created_by] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [smallint] NULL,
[File_Input_Received] VARCHAR(MAX),
[Is_File_Upload_In_Progress] [bit]  NULL,
[Is_Received_Empty_Input] [BIT] NULL CONSTRAINT [DF_File_Input_Is_Received_Empty_Input] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[File_Input] ADD CONSTRAINT [PK_File_Input] PRIMARY KEY CLUSTERED ([File_Input_Id]) ON [PRIMARY]
GO
CREATE INDEX [IX_File_Input_File_Reference_Id_Is_Reviewed] ON [Caps_Pay_Payroll_Test].[CapsPay].[File_Input] ([File_Reference_Id], [Is_Reviewed])
GO	
CREATE INDEX [IX_File_Input_Batch_Id_File_Reference_Id_Is_Reviewed] ON [Caps_Pay_Payroll_Test].[CapsPay].[File_Input] ([Batch_Id], [File_Reference_Id], [Is_Reviewed]) INCLUDE ([Is_File_Upload_In_Progress])
GO
CREATE INDEX [IX_File_Input_Is_Reviewed_Is_Deleted] ON [Caps_Pay_Payroll_Test].[CapsPay].[File_Input] ([Is_Reviewed], [Is_Deleted]) INCLUDE ([Batch_Id], [Created_On])
GO
CREATE INDEX [IX_File_Input_Batch_Id_Is_Reviewed_File_Type_Is_Deleted_File_Reference_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[File_Input] ([Batch_Id], [Is_Reviewed], [File_Type], [Is_Deleted],[File_Reference_Id])
GO
CREATE INDEX [IX_File_Input_File_Type_Is_Deleted_File_Reference_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[File_Input] ([File_Type], [Is_Deleted],[File_Reference_Id]) INCLUDE ([Batch_Id], [Upload_File_Name], [Created_On])
GO	
CREATE NONCLUSTERED INDEX [IX_File_Input_Is_Reviewed] ON [CapsPay].[File_Input] ([Is_Reviewed]) INCLUDE ([File_Reference_Id], [Is_Deleted]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_File_Input]
ON [CapsPay].[File_Input]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.File_Input
    (
        File_Input_Id,
        Batch_Id,
        Upload_File_Name,
        File_Reference_Id,
        Is_Reviewed,
        File_Type,
        Created_On,
        Created_by,
        Updated_On,
        Updated_By,
        Is_Deleted,
        File_Input_Received,
        Is_File_Upload_In_Progress,
        Is_Received_Empty_Input
    )
    SELECT dd.File_Input_Id,
           dd.Batch_Id,
           dd.Upload_File_Name,
           dd.File_Reference_Id,
           dd.Is_Reviewed,
           dd.File_Type,
           dd.Created_On,
           dd.Created_by,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Deleted,
           dd.File_Input_Received,
           dd.Is_File_Upload_In_Progress,
           dd.Is_Received_Empty_Input
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.File_Input_Id = dd.File_Input_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Upload_File_Name, '') != ISNULL(dd.Upload_File_Name, '')
              OR ISNULL(id.File_Reference_Id, '') != ISNULL(dd.File_Reference_Id, '')
              OR ISNULL(id.Is_Reviewed, 0) != ISNULL(dd.Is_Reviewed, 0)
              OR ISNULL(id.File_Type, '') != ISNULL(dd.File_Type, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_by, 0) != ISNULL(dd.Created_by, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.File_Input_Received, '') != ISNULL(dd.File_Input_Received, '')
              OR ISNULL(id.Is_File_Upload_In_Progress, 0) != ISNULL(dd.Is_File_Upload_In_Progress, 0)
              OR ISNULL(id.Is_Received_Empty_Input, 0) != ISNULL(dd.Is_Received_Empty_Input, 0)
          );
END;

GO