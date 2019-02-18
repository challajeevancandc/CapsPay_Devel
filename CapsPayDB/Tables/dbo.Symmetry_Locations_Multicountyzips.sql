/****** Object:  Table [dbo].[Symmetry_Locations_Multicountyzips]    Script Date: 2/18/2019 11:20:11 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Locations_Multicountyzips](
	[zip] [VARCHAR](10) NOT NULL,
	[county_id] [CHAR](3) NOT NULL,
	[state_id] [CHAR](2) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[zip] ASC,
	[county_id] ASC,
	[state_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


