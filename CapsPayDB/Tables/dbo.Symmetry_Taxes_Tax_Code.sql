CREATE TABLE [dbo].[Symmetry_Taxes_Tax_Code](
	[id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[taxID] [VARCHAR](30) NOT NULL,
	[taxCode] [TEXT] NOT NULL,
	[taxEffectiveDate] [DATE] NOT NULL,
	[taxInstallationDate] [DATE] NOT NULL
) ON [PRIMARY]
GO

-- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Code] ADD CONSTRAINT [PK_Symmetry_Taxes_Tax_Code] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO