CREATE TABLE [CapsPay].[vi_interface_occ_code_map]
(
[Contract_Id] [bigint] NOT NULL,
[occ_code_in] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__6B73C74F] DEFAULT (''),
[occ_code_out] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__6C67EB88] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[vi_interface_occ_code_map] ADD CONSTRAINT [PK__vi_inter__C2C3C3A8FC07B511] PRIMARY KEY CLUSTERED  ([Contract_Id], [occ_code_in]) ON [PRIMARY]
GO
