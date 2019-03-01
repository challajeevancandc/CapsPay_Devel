/****** Object:  Table [dbo].[Symmetry_Taxes_Version]    Script Date: 2/15/2019 12:53:32 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Version](
	[version_number] [VARCHAR](10) NOT NULL,
	[version_date] [DATE] NOT NULL,
	[product_name] [VARCHAR](10) NOT NULL,
 CONSTRAINT [PK_Symmetry_Taxes_Version] PRIMARY KEY CLUSTERED 
(
	[version_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


