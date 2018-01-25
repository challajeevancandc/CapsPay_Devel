CREATE TABLE [dbo].[vi_interface_occ_code_map]
(
[idContract] [bigint] NOT NULL,
[occ_code_in] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__08211BE3] DEFAULT (''),
[occ_code_out] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__0915401C] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_occ_code_map] ADD CONSTRAINT [PK__vi_inter__0DA80AF1151C77EC] PRIMARY KEY CLUSTERED  ([idContract], [occ_code_in]) ON [PRIMARY]
GO
