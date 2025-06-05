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
[Is_Received_Empty_Input] [BIT] NULL CONSTRAINT [DF_File_Input_Is_Received_Empty_Input] DEFAULT ((0)),
[Project_Id] [int] NULL,
[Package_Tracking_Id] [VARCHAR] (200) NULL,
[Work_Sheet_Name] [VARCHAR] (300) NULL,
[File_Format] [VARCHAR] (50) NULL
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

