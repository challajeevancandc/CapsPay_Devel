CREATE TABLE [dbo].[Symmetry_Taxes_Tax_Ttlplus](
	[id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[ttltaxcode] [SMALLINT] NULL,
	[ttlstatecode] [SMALLINT] NULL,
	[ResStatus] [SMALLINT] NULL,
	[nonResStatus] [SMALLINT] NULL,
	[SameRate] [SMALLINT] NULL,
	[taxname] [VARCHAR](128) NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Ttlplus] ADD CONSTRAINT [PK_Symmetry_Taxes_Tax_Ttlplus] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Ttlplus] ADD  CONSTRAINT [DF__tax_ttlpl__taxna__19DFD96B]  DEFAULT ('NULL') FOR [taxname]
GO