CREATE TABLE [CapsPay].[vi_interface_occ_code_map]
(
[Contract_Id] [bigint] NOT NULL,
[occ_code_in] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__62BE85BD] DEFAULT (''),
[occ_code_out] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__63B2A9F6] DEFAULT ('')
)
GO
ALTER TABLE [CapsPay].[vi_interface_occ_code_map] ADD CONSTRAINT [PK__vi_inter__C2C3C3A8BCE4FB6C] PRIMARY KEY CLUSTERED  ([Contract_Id], [occ_code_in])
GO
