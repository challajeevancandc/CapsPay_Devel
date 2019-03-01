CREATE TABLE [dbo].[Symmetry_Taxes_Tax_Info](
	[id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[locCodeState] [CHAR](2) NULL,
	[locCodeCounty] [CHAR](3) NULL,
	[locCodeFeatureID] [VARCHAR](20) NULL,
	[taxDescription] [VARCHAR](75) NULL,
	[taxTTLcode] [SMALLINT] NOT NULL,
	[cityID] [INT] NOT NULL,
	[cityName] [VARCHAR](40) NOT NULL,
	[countyName] [VARCHAR](30) NOT NULL,
	[schoolID] [VARCHAR](10) NOT NULL,
	[schoolName] [VARCHAR](50) NOT NULL,
	[taxID] [INT] NOT NULL,
	[uTaxID] [VARCHAR](30) NULL,
	[psd_code] [VARCHAR](10) NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD CONSTRAINT [PK_Symmetry_Taxes_Tax_Info] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__locCod__71D1E811]  DEFAULT ('NU') FOR [locCodeState]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__locCod__72C60C4A]  DEFAULT ('NUL') FOR [locCodeCounty]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__locCod__73BA3083]  DEFAULT ('NULL') FOR [locCodeFeatureID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__taxDes__74AE54BC]  DEFAULT ('NULL') FOR [taxDescription]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__taxTTL__75A278F5]  DEFAULT ((0)) FOR [taxTTLcode]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__cityID__76969D2E]  DEFAULT ((0)) FOR [cityID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__school__778AC167]  DEFAULT ('0') FOR [schoolID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__taxID__787EE5A0]  DEFAULT ((0)) FOR [taxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__uTaxID__797309D9]  DEFAULT ('NULL') FOR [uTaxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Info] ADD  CONSTRAINT [DF__tax_info__psd_co__7A672E12]  DEFAULT ('NULL') FOR [psd_code]
GO