/****** Object:  Table [dbo].[Symmetry_Taxes_State_Parms]    Script Date: 2/18/2019 2:11:12 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Symmetry_Taxes_State_Parms](
	[id] [INT] IDENTITY(256,1) NOT FOR REPLICATION NOT NULL,
	[stateabbrev] [VARCHAR](10) NOT NULL,
	[stateno] [CHAR](2) NOT NULL,
	[description] [VARCHAR](128) NOT NULL,
	[internalparmname] [VARCHAR](128) NOT NULL,
	[regex] [VARCHAR](128) NOT NULL,
	[regextype] [SMALLINT] NOT NULL,
	[internaluseonly] [SMALLINT] NOT NULL,
	[regexdescription] [VARCHAR](256) NOT NULL,
	[certificatelineno] [VARCHAR](128) NOT NULL,
	[taxactivationdate] [DATE] NOT NULL,
	[taxterminationdate] [DATE] NOT NULL,
	[listvalues] [VARCHAR](256) NULL,
	[defaultvalue] [VARCHAR](30) NULL,
	[sortorder] [SMALLINT] NULL,
	[helptext] [VARCHAR](256) NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ('00') FOR [stateno]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ((1)) FOR [regextype]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ((0)) FOR [internaluseonly]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ('NULL') FOR [listvalues]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ('NULL') FOR [defaultvalue]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ((0)) FOR [sortorder]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD  DEFAULT ('NULL') FOR [helptext]
GO


