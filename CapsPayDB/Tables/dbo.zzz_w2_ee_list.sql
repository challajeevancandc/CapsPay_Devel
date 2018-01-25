CREATE TABLE [dbo].[zzz_w2_ee_list]
(
[ideor] [bigint] NULL,
[ccompany] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cssn] [varchar] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zzz_w2_ee_list_id] [bigint] NOT NULL IDENTITY(157, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[zzz_w2_ee_list] ADD CONSTRAINT [PK__zzz_w2_e__EC422F078CE9EF6B] PRIMARY KEY CLUSTERED  ([zzz_w2_ee_list_id]) ON [PRIMARY]
GO
