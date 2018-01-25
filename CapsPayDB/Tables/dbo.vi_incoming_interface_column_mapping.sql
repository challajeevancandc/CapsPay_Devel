CREATE TABLE [dbo].[vi_incoming_interface_column_mapping]
(
[idIncoming_interface_column_mapping] [bigint] NOT NULL IDENTITY(359, 1) NOT FOR REPLICATION,
[idIncoming_interface] [char] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_in] [char] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_out] [char] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[is_earnings_column] [smallint] NULL CONSTRAINT [DF__vi_incomi__is_ea__7231DAC4] DEFAULT ((0)),
[pay_type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_incomi__pay_t__7325FEFD] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_incoming_interface_column_mapping] ADD CONSTRAINT [PK__vi_incom__6431FC30DEFB099A] PRIMARY KEY CLUSTERED  ([idIncoming_interface_column_mapping]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [fk_idIncoming_interface] ON [dbo].[vi_incoming_interface_column_mapping] ([idIncoming_interface]) ON [PRIMARY]
GO
