CREATE TABLE [CapsPay].[Vi_Interface_Batch]
(
[Interface_Batch_Id] [bigint] NOT NULL IDENTITY(11512, 1) NOT FOR REPLICATION,
[File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Batch_Id] [bigint] NULL,
[Client_Id] [int] NOT NULL,
[Project_Id] [int] NOT NULL,
[Status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__78DED853] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__79D2FC8C] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Batch_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Batch_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] ADD CONSTRAINT [PK__Vi_Inter__B12D12BAD05605E4] PRIMARY KEY CLUSTERED  ([Interface_Batch_Id]) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Batch_Id] ON [CapsPay].[Vi_Interface_Batch] ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id_Status] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id], [Status]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
