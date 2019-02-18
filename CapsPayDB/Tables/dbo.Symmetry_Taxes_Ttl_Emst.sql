/****** Object:  Table [dbo].[Symmetry_Taxes_Ttl_Emst]    Script Date: 2/15/2019 2:10:03 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Ttl_Emst](
	[id] [INT] IDENTITY(1,1) NOT NULL,
	[emst_id] [INT] NULL,
	[eit_id] [INT] NULL,
 CONSTRAINT [ttl_emst_PK] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[Symmetry_Taxes_Ttl_Emst] ADD  CONSTRAINT [DF__ttl_emst__emst_i__1CBC4616]  DEFAULT ((0)) FOR [emst_id]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Ttl_Emst] ADD  CONSTRAINT [DF__ttl_emst__eit_id__1DB06A4F]  DEFAULT ((0)) FOR [eit_id]
GO


