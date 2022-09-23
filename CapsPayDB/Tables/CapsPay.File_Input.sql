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
