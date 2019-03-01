CREATE TABLE [dbo].[Symmetry_Taxes_Files](
	[name] [VARCHAR](20) NOT NULL,
	[path] [VARCHAR](100) NOT NULL,
	[version] [VARCHAR](20) NULL,
	[filetype] [SMALLINT] NOT NULL,
	[win32_name] [VARCHAR](20) NULL,
	[linux_name] [VARCHAR](20) NULL,
	[win64_name] [VARCHAR](20) NULL
) ON [PRIMARY]

GO

-- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Taxes_Files] ADD CONSTRAINT [PK_Symmetry_Taxes_Files] PRIMARY KEY CLUSTERED  ([name], [path]) ON [PRIMARY]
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