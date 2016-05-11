CREATE TABLE [CapsPay].[tbl_profile]
(
[RowNumber] [int] NOT NULL IDENTITY(0, 1),
[EventClass] [int] NULL,
[TextData] [ntext] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Duration] [bigint] NULL,
[SPID] [int] NULL,
[DatabaseID] [int] NULL,
[DatabaseName] [nvarchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ObjectType] [int] NULL,
[LoginName] [nvarchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BinaryData] [image] NULL
)
GO
ALTER TABLE [CapsPay].[tbl_profile] ADD CONSTRAINT [PK__tbl_prof__AAAC09D853131A0D] PRIMARY KEY CLUSTERED  ([RowNumber])
GO
