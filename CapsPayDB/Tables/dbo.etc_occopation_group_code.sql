CREATE TABLE [dbo].[etc_occopation_group_code]
(
[Id] [int] NOT NULL IDENTITY(225, 1) NOT FOR REPLICATION,
[OccCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SortOrder] [smallint] NULL,
[GroupName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[GroupSort] [smallint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[etc_occopation_group_code] ADD CONSTRAINT [PK__etc_occo__3214EC07E40AE4A1] PRIMARY KEY CLUSTERED  ([Id]) ON [PRIMARY]
GO
