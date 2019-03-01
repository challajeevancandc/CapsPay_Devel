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
	[helptext] [VARCHAR](256) NULL
) ON [PRIMARY]
GO

-- Constraints and Indexes

ALTER TABLE [dbo].[Symmetry_Taxes_State_Parms] ADD CONSTRAINT [PK_Symmetry_Taxes_State_Parms] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]  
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