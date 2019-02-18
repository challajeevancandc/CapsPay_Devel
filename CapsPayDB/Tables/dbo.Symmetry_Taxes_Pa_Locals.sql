/****** Object:  Table [dbo].[Symmetry_Taxes_Pa_Locals]    Script Date: 2/15/2019 12:48:22 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_Pa_Locals](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[MUNICIPAL_NON_RESIDENT_EIT_PERCENT] [float] NULL,
	[MUNICIPAL_RESIDENT_EIT_PERCENT] [float] NULL,
	[SCHOOL_DISTRICT_EIT_PERCENT] [float] NULL,
	[TOTAL_EIT_RESIDENT_PERCENT] [float] NULL,
	[MUNICIPAL_EMSTorOPT_DOLLARS] [float] NULL,
	[SCHOOL_DISTRICT_EMSTorOPT_DOLLARS] [float] NULL,
	[TOTAL_EMST_DOLLARS] [float] NULL,
	[taxInstallationDate] [date] NOT NULL,
	[taxEffectiveDate] [date] NOT NULL,
	[uTaxID] [varchar](30) NULL,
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
 CONSTRAINT [pa_locals_PK] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__MUNIC__5629CD9C]  DEFAULT ((0)) FOR [MUNICIPAL_NON_RESIDENT_EIT_PERCENT]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__MUNIC__571DF1D5]  DEFAULT ((0)) FOR [MUNICIPAL_RESIDENT_EIT_PERCENT]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__SCHOO__5812160E]  DEFAULT ((0)) FOR [SCHOOL_DISTRICT_EIT_PERCENT]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__TOTAL__59063A47]  DEFAULT ((0)) FOR [TOTAL_EIT_RESIDENT_PERCENT]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__MUNIC__59FA5E80]  DEFAULT ((0)) FOR [MUNICIPAL_EMSTorOPT_DOLLARS]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__SCHOO__5AEE82B9]  DEFAULT ((0)) FOR [SCHOOL_DISTRICT_EMSTorOPT_DOLLARS]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__TOTAL__5BE2A6F2]  DEFAULT ((0)) FOR [TOTAL_EMST_DOLLARS]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__uTaxI__5CD6CB2B]  DEFAULT ('NULL') FOR [uTaxID]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__isEna__5DCAEF64]  DEFAULT ((1)) FOR [isEnabled]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__5EBF139D]  DEFAULT ((0)) FOR [benefit125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__5FB337D6]  DEFAULT ((0)) FOR [benefitHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__60A75C0F]  DEFAULT ((0)) FOR [benefitFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__628FA481]  DEFAULT ((0)) FOR [benefit401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__6383C8BA]  DEFAULT ((0)) FOR [benefit403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__6477ECF3]  DEFAULT ((0)) FOR [benefit457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__68487DD7]  DEFAULT ((0)) FOR [benefitSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__693CA210]  DEFAULT ((0)) FOR [employer125]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6A30C649]  DEFAULT ((0)) FOR [employerHSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6B24EA82]  DEFAULT ((0)) FOR [employerFSA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6D0D32F4]  DEFAULT ((0)) FOR [employer401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6E01572D]  DEFAULT ((0)) FOR [employer403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6EF57B66]  DEFAULT ((0)) FOR [employer457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__72C60C4A]  DEFAULT ((0)) FOR [employerSimpleIRA]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__619B8048]  DEFAULT ((0)) FOR [benefitFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__656C112C]  DEFAULT ((0)) FOR [benefitRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__66603565]  DEFAULT ((0)) FOR [benefitRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__benef__6754599E]  DEFAULT ((0)) FOR [benefitRoth457]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6C190EBB]  DEFAULT ((0)) FOR [employerFSADC]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__6FE99F9F]  DEFAULT ((0)) FOR [employerRoth401K]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__70DDC3D8]  DEFAULT ((0)) FOR [employerRoth403B]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Pa_Locals] ADD  CONSTRAINT [DF__pa_locals__emplo__71D1E811]  DEFAULT ((0)) FOR [employerRoth457]
GO


