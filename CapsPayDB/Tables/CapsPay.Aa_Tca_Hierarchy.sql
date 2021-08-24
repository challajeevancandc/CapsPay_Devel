CREATE TABLE [CapsPay].[Aa_Tca_Hierarchy]
(
[tca_hierarchy_id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[cc_prodco] [bigint] NULL,
[cc_project] [bigint] NULL,
[client_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[proj_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[client_id] [bigint] NULL,
[project_id] [bigint] NULL,
[source] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [Aa_Tca_Hierarchy_Is_Deleted] DEFAULT ((0)),
[created_on] [datetime] NULL,
[updated_on] [datetime] NULL,
[updated_by] [int] NULL,
[Production_Company_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Tca_Hi__Produ__71C19D82] DEFAULT (''),
[Producer_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Tca_Hi__Produ__72B5C1BB] DEFAULT (''),
[Producer_Number] [bigint] NOT NULL CONSTRAINT [DF__Aa_Tca_Hi__Produ__73A9E5F4] DEFAULT ((0)),
[Major_Client_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Tca_Hi__Major__749E0A2D] DEFAULT (''),
[Major_Client_Number] [bigint] NOT NULL CONSTRAINT [DF__Aa_Tca_Hi__Major__75922E66] DEFAULT ((0)),
[Org_Type] [varchar] (10) NULL,
[Company_ID] [varchar] (10) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD CONSTRAINT [PK_TCA_Hierarchy] PRIMARY KEY CLUSTERED  ([tca_hierarchy_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_CC_ProdCo] ON [CapsPay].[Aa_Tca_Hierarchy] ([cc_prodco]) ON [PRIMARY]
GO
