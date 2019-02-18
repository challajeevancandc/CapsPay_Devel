/****** Object:  Table [dbo].[Symmetry_Taxes_Tax_Ttlplus]    Script Date: 2/15/2019 2:10:20 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Tax_Ttlplus](
	[id] [INT] IDENTITY(1,1) NOT NULL,
	[ttltaxcode] [SMALLINT] NULL,
	[ttlstatecode] [SMALLINT] NULL,
	[ResStatus] [SMALLINT] NULL,
	[nonResStatus] [SMALLINT] NULL,
	[SameRate] [SMALLINT] NULL,
	[taxname] [VARCHAR](128) NULL,
 CONSTRAINT [tax_ttlplus_PK] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Ttlplus] ADD  CONSTRAINT [DF__tax_ttlpl__taxna__19DFD96B]  DEFAULT ('NULL') FOR [taxname]
GO


