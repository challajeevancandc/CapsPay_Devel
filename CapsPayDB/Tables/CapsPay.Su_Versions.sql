CREATE TABLE [CapsPay].[Su_Versions]
(
[Version_Id] [tinyint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Main_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Admin_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Timecard_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gtn_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Versions] ADD CONSTRAINT [PK_Su_Versions] PRIMARY KEY CLUSTERED  ([Version_Id]) ON [PRIMARY]
GO
