/****** Object:  Table [dbo].[Symmetry_Taxes_Tax_Locals]    Script Date: 2/15/2019 12:53:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Tax_Locals](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[taxID] [int] NULL,
	[uTaxID] [varchar](30) NULL,
	[resrate] [float] NOT NULL,
	[nonresrate] [float] NOT NULL,
	[credit] [float] NOT NULL,
	[ratetype] [smallint] NOT NULL,
	[taxlimit] [float] NOT NULL,
	[taxLimitPeriod] [smallint] NOT NULL,
	[minimumtax] [float] NOT NULL,
	[minimumwage] [float] NOT NULL,
	[base] [float] NOT NULL,
	[exemptionAmt] [float] NOT NULL,
	[flags] [int] NOT NULL,
	[taxInstallationDate] [date] NOT NULL,
	[taxEffectiveDate] [date] NOT NULL,
	[lua] [text] NULL,
	[isEnabled] [bit] NOT NULL,
	[benefit125] [bit] NOT NULL,
	[benefitHSA] [bit] NOT NULL,
	[benefitFSA] [bit] NOT NULL,
	[benefit401K] [bit] NOT NULL,
	[benefit403B] [bit] NOT NULL,
	[benefit457] [bit] NOT NULL,
	[benefitSimpleIRA] [bit] NOT NULL,
	[employer125] [bit] NOT NULL,
	[employerHSA] [bit] NOT NULL,
	[employerFSA] [bit] NOT NULL,
	[employer401K] [bit] NOT NULL,
	[employer403B] [bit] NOT NULL,
	[employer457] [bit] NOT NULL,
	[employerSimpleIRA] [bit] NOT NULL,
	[benefitFSADC] [bit] NOT NULL,
	[benefitRoth401K] [bit] NOT NULL,
	[benefitRoth403B] [bit] NOT NULL,
	[benefitRoth457] [bit] NOT NULL,
	[employerFSADC] [bit] NOT NULL,
	[employerRoth401K] [bit] NOT NULL,
	[employerRoth403B] [bit] NOT NULL,
	[employerRoth457] [bit] NOT NULL,
 CONSTRAINT [tax_locals_PK] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__taxID__160F4887]  DEFAULT ((0)) FOR [taxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__uTaxI__17036CC0]  DEFAULT ('NULL') FOR [uTaxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__resra__17F790F9]  DEFAULT ((0)) FOR [resrate]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__nonre__18EBB532]  DEFAULT ((0)) FOR [nonresrate]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__credi__19DFD96B]  DEFAULT ((0)) FOR [credit]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__ratet__1AD3FDA4]  DEFAULT ((0)) FOR [ratetype]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__taxli__1BC821DD]  DEFAULT ((0)) FOR [taxlimit]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__taxLi__1CBC4616]  DEFAULT ((1)) FOR [taxLimitPeriod]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__minim__1DB06A4F]  DEFAULT ((0)) FOR [minimumtax]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__minim__1EA48E88]  DEFAULT ((0)) FOR [minimumwage]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_locals__base__1F98B2C1]  DEFAULT ((0)) FOR [base]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__exemp__208CD6FA]  DEFAULT ((0)) FOR [exemptionAmt]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__flags__2180FB33]  DEFAULT ((0)) FOR [flags]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__isEna__22751F6C]  DEFAULT ((1)) FOR [isEnabled]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__236943A5]  DEFAULT ((0)) FOR [benefit125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__245D67DE]  DEFAULT ((0)) FOR [benefitHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__25518C17]  DEFAULT ((0)) FOR [benefitFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2739D489]  DEFAULT ((0)) FOR [benefit401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__282DF8C2]  DEFAULT ((0)) FOR [benefit403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__29221CFB]  DEFAULT ((0)) FOR [benefit457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2CF2ADDF]  DEFAULT ((0)) FOR [benefitSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__2DE6D218]  DEFAULT ((0)) FOR [employer125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__2EDAF651]  DEFAULT ((0)) FOR [employerHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__2FCF1A8A]  DEFAULT ((0)) FOR [employerFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__31B762FC]  DEFAULT ((0)) FOR [employer401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__32AB8735]  DEFAULT ((0)) FOR [employer403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__339FAB6E]  DEFAULT ((0)) FOR [employer457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__37703C52]  DEFAULT ((0)) FOR [employerSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2645B050]  DEFAULT ((0)) FOR [benefitFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2A164134]  DEFAULT ((0)) FOR [benefitRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2B0A656D]  DEFAULT ((0)) FOR [benefitRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__benef__2BFE89A6]  DEFAULT ((0)) FOR [benefitRoth457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__30C33EC3]  DEFAULT ((0)) FOR [employerFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__3493CFA7]  DEFAULT ((0)) FOR [employerRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__3587F3E0]  DEFAULT ((0)) FOR [employerRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Tax_Locals] ADD  CONSTRAINT [DF__tax_local__emplo__367C1819]  DEFAULT ((0)) FOR [employerRoth457]
GO


