/****** Object:  Table [dbo].[Symmetry_Taxes_Oh_School]    Script Date: 2/15/2019 12:42:40 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Oh_School](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[rate] [float] NULL,
	[use_earned_income] [smallint] NULL,
	[taxInstallationDate] [date] NULL,
	[taxEffectiveDate] [date] NULL,
	[uTaxID] [varchar](30) NULL,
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
	[isEnabled] [bit] NOT NULL,
	[benefitFSADC] [bit] NOT NULL,
	[benefitRoth401K] [bit] NOT NULL,
	[benefitRoth403B] [bit] NOT NULL,
	[benefitRoth457] [bit] NOT NULL,
	[employerFSADC] [bit] NOT NULL,
	[employerRoth401K] [bit] NOT NULL,
	[employerRoth403B] [bit] NOT NULL,
	[employerRoth457] [bit] NOT NULL,
 CONSTRAINT [oh_school_PK] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__rate__398D8EEE]  DEFAULT (NULL) FOR [rate]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__use_e__3A81B327]  DEFAULT ((0)) FOR [use_earned_income]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__uTaxI__3B75D760]  DEFAULT ('NULL') FOR [uTaxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__3D5E1FD2]  DEFAULT ((0)) FOR [benefit125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__3E52440B]  DEFAULT ((0)) FOR [benefitHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__3F466844]  DEFAULT ((0)) FOR [benefitFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__412EB0B6]  DEFAULT ((0)) FOR [benefit401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__4222D4EF]  DEFAULT ((0)) FOR [benefit403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__4316F928]  DEFAULT ((0)) FOR [benefit457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__46E78A0C]  DEFAULT ((0)) FOR [benefitSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__47DBAE45]  DEFAULT ((0)) FOR [employer125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__48CFD27E]  DEFAULT ((0)) FOR [employerHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__49C3F6B7]  DEFAULT ((0)) FOR [employerFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4BAC3F29]  DEFAULT ((0)) FOR [employer401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4CA06362]  DEFAULT ((0)) FOR [employer403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4D94879B]  DEFAULT ((0)) FOR [employer457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__5165187F]  DEFAULT ((0)) FOR [employerSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__isEna__3C69FB99]  DEFAULT ((1)) FOR [isEnabled]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__403A8C7D]  DEFAULT ((0)) FOR [benefitFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__440B1D61]  DEFAULT ((0)) FOR [benefitRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__44FF419A]  DEFAULT ((0)) FOR [benefitRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__benef__45F365D3]  DEFAULT ((0)) FOR [benefitRoth457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4AB81AF0]  DEFAULT ((0)) FOR [employerFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4E88ABD4]  DEFAULT ((0)) FOR [employerRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__4F7CD00D]  DEFAULT ((0)) FOR [employerRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Oh_School] ADD  CONSTRAINT [DF__oh_school__emplo__5070F446]  DEFAULT ((0)) FOR [employerRoth457]
GO


