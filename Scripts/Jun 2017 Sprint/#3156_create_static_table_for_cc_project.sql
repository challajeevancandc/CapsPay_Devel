SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

SET Ansi_padding ON

Go

CREATE TABLE [CapsPay].[Aa_Tca_Hierarchy]
  (
     [tca_hierarchy_id] [BIGINT] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
     [cc_prodco]        [BIGINT] NULL,
     [cc_project]       [BIGINT] NULL,
     [client_name]      [VARCHAR](100) NULL,
     [proj_name]        [VARCHAR](45) NULL,
     [client_id]        [BIGINT] NULL,
     [project_id]       [BIGINT] NULL,
     [source]           VARCHAR(50) NULL,
	 [Is_Deleted]       BIT NOT NULL CONSTRAINT Aa_Tca_Hierarchy_Is_Deleted DEFAULT (0),
     [created_on]       DATETIME NULL,
     [updated_on]       DATETIME NULL,
     [updated_by]       INT NULL,
     CONSTRAINT [PK_TCA_Hierarchy] PRIMARY KEY CLUSTERED ( [tca_hierarchy_id] ASC )WITH (Pad_index = OFF, Statistics_norecompute = OFF, Ignore_dup_key = OFF, Allow_row_locks = On, Allow_page_locks =
     On) ON [PRIMARY]
  )
ON [PRIMARY]

Go 
