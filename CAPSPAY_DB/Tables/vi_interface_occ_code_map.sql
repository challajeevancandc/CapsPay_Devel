CREATE TABLE [CapsPay].[vi_interface_occ_code_map](
	[Contract_Id] [bigint] NOT NULL,
	[occ_code_in] [varchar](20) NOT NULL DEFAULT (''),
	[occ_code_out] [varchar](20) NOT NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Contract_Id] ASC,
	[occ_code_in] ASC
) 
) ON [PRIMARY]

