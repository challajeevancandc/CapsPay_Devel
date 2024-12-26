CREATE TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping]
(
[Incoming_Interface_Column_Mapping_Id] [BIGINT] NOT NULL IDENTITY(359, 1) NOT FOR REPLICATION,
[Incoming_Interface_Id] [CHAR] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_in] [CHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_out] [CHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[is_earnings_column] [SMALLINT] NULL CONSTRAINT [DF__Vi_Incomi__is_ea__5E19CC31] DEFAULT ((0)),
[pay_type] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Vi_Incomi__pay_t__5F0DF06A] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ADD CONSTRAINT [PK__Vi_Incom__97A214037084843C] PRIMARY KEY CLUSTERED  ([Incoming_Interface_Column_Mapping_Id]) ON [PRIMARY]
GO
