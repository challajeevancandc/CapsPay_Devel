CREATE TABLE [dbo].[Symmetry_Taxes_Ttl_Emst](
	[id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[emst_id] [INT] NULL,
	[eit_id] [INT] NULL
) ON [PRIMARY]
GO

  -- Constraints and Indexes
  
ALTER TABLE [dbo].[Symmetry_Taxes_Ttl_Emst] ADD CONSTRAINT [PK_Symmetry_Taxes_Ttl_Emst] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Ttl_Emst] ADD  CONSTRAINT [DF__ttl_emst__emst_i__1CBC4616]  DEFAULT ((0)) FOR [emst_id]
GO

ALTER TABLE [dbo].[Symmetry_Taxes_Ttl_Emst] ADD  CONSTRAINT [DF__ttl_emst__eit_id__1DB06A4F]  DEFAULT ((0)) FOR [eit_id]
GO