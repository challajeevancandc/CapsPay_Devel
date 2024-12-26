CREATE TABLE [CapsPay].[Upload_File_Details]
(
[Upload_File_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Upload_File_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Uploa__4C7CA0E8] DEFAULT (NULL),
[File_Reference_Id] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__File___4D70C521] DEFAULT (NULL),
[File_Scan_Status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Upload_Fi__Is_De__4E64E95A] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF__Upload_Fi__Updat__4F590D93] DEFAULT ((0)),
[Blocked_Reason] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Block__504D31CC] DEFAULT (NULL),
[Blocked_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Bolck__51415605] DEFAULT (NULL),
[Meta_Defender] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__MetaD__52357A3E] DEFAULT (NULL)
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Upload_File_Details] ADD CONSTRAINT [PK_Upload_File_Details] PRIMARY KEY CLUSTERED ([Upload_File_Id]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
