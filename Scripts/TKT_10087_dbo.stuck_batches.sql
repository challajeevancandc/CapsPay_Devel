SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[stuck_batches](
	[batch_id] [bigint] NOT NULL,
	[batch_status] [varchar](50) NOT NULL,
	[is_sent] [bit] NOT NULL,
	[invoice_group_status] [varchar](50) NOT NULL
) ON [PRIMARY]
GO


