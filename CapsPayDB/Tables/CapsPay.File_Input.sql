CREATE TABLE [CapsPay].[File_Input]
(
[File_Input_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] ,
[File_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Reference_Id] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sent] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Reviewed] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Reviewed] [bit] NOT NULL CONSTRAINT [DF_File_Input_Is_Reviewed] DEFAULT ((0)),
[File_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_by] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[File_Input] ADD CONSTRAINT [PK_File_Input] PRIMARY KEY CLUSTERED ([File_Input_Id]) ON [PRIMARY]
GO
