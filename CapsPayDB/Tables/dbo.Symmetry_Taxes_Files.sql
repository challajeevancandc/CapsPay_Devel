/****** Object:  Table [dbo].[files]    Script Date: 2/15/2019 12:32:33 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Files](
	[name] [VARCHAR](20) NOT NULL,
	[path] [VARCHAR](100) NOT NULL,
	[version] [VARCHAR](20) NULL,
	[filetype] [SMALLINT] NOT NULL,
	[win32_name] [VARCHAR](20) NULL,
	[linux_name] [VARCHAR](20) NULL,
	[win64_name] [VARCHAR](20) NULL,
 CONSTRAINT [PK__files__DAD321F81DAB5FE9] PRIMARY KEY CLUSTERED 
(
	[name] ASC,
	[path] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD  DEFAULT ('NULL') FOR [path]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD  DEFAULT ('NULL') FOR [version]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD  DEFAULT ('NULL') FOR [win32_name]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD  DEFAULT ('NULL') FOR [linux_name]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD  DEFAULT ('NULL') FOR [win64_name]
GO


