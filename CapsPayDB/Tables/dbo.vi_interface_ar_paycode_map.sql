CREATE TABLE [dbo].[vi_interface_ar_paycode_map]
(
[cpaycode] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__cpayc__76026BA8] DEFAULT (''),
[credit_terms] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_ar_paycode_map] ADD CONSTRAINT [PK__vi_inter__6A7A05D9A3D0BF85] PRIMARY KEY CLUSTERED  ([cpaycode]) ON [PRIMARY]
GO
