CREATE TABLE [dbo].[Symmetry_Locations_Multicountyzips](
	[zip] [VARCHAR](10) NOT NULL,
	[county_id] [CHAR](3) NOT NULL,
	[state_id] [CHAR](2) NOT NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Locations_Multicountyzips] ADD CONSTRAINT [PK_Symmetry_Locations_Multicountyzips] PRIMARY KEY CLUSTERED  ([zip], [county_id], [state_id]) ON [PRIMARY]
GO