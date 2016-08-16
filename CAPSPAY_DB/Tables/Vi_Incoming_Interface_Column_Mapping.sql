CREATE TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping](
	[Incoming_Interface_Column_Mapping_Id] [bigint] IDENTITY(359,1) NOT FOR REPLICATION NOT NULL,
	[Incoming_Interface_Id] [char](30) NOT NULL,
	[column_name_in] [char](100) NOT NULL,
	[column_name_out] [char](100) NOT NULL,
	[is_earnings_column] [smallint] NULL DEFAULT ((0)),
	[pay_type] [varchar](20) NOT NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Incoming_Interface_Column_Mapping_Id] ASC
)
) ON [PRIMARY]

GO

