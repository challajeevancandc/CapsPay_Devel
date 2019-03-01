CREATE TABLE [dbo].[Symmetry_Locations_Gnis](
	[feature_id] [VARCHAR](10) NOT NULL,
	[name] [VARCHAR](50) NOT NULL,
	[county_id] [CHAR](3) NOT NULL,
	[state_id] [CHAR](2) NOT NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Locations_Gnis] ADD CONSTRAINT [PK_Symmetry_Locations_Gnis] PRIMARY KEY CLUSTERED  ([feature_id]) ON [PRIMARY]
GO