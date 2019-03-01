CREATE TABLE [dbo].[Symmetry_Locations_Zipcodes](
	[zip] [VARCHAR](10) NOT NULL,
	[gnis] [VARCHAR](10) NOT NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Locations_Zipcodes] ADD CONSTRAINT [PK_Symmetry_Locations_Zipcodes] PRIMARY KEY CLUSTERED  ([zip], [gnis]) ON [PRIMARY]
GO