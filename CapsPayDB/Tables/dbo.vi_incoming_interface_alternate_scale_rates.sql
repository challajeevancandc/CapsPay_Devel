CREATE TABLE [dbo].[vi_incoming_interface_alternate_scale_rates]
(
[id] [int] NOT NULL IDENTITY(118, 1) NOT FOR REPLICATION,
[ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[hourly_rate] [decimal] (16, 4) NULL,
[idProject] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_incoming_interface_alternate_scale_rates] ADD CONSTRAINT [PK__vi_incom__3213E83F65DF6021] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO
