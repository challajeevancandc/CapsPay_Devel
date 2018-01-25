CREATE TABLE [dbo].[vi_interface_batch]
(
[idinterface_batch] [bigint] NOT NULL IDENTITY(11512, 1) NOT FOR REPLICATION,
[file_name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[idbatch] [bigint] NULL,
[id_client] [bigint] NOT NULL,
[Client_Name] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[id_project] [bigint] NOT NULL,
[Proj_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__78DED853] DEFAULT ((0)),
[update_count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__79D2FC8C] DEFAULT ((0)),
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_batch] ADD CONSTRAINT [PK__vi_inter__57ECE48D64F9BE4A] PRIMARY KEY CLUSTERED  ([idinterface_batch]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_vi_interface_batch] ON [dbo].[vi_interface_batch] ([idbatch]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
