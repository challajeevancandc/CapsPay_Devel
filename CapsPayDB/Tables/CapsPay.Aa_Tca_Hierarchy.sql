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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Tca_Hierarchy]
ON [CapsPay].[Aa_Tca_Hierarchy]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Tca_Hierarchy
    (
        tca_hierarchy_id,
        cc_prodco,
        cc_project,
        client_name,
        proj_name,
        client_id,
        project_id,
        source,
        Is_Deleted,
        created_on,
        updated_on,
        updated_by,
        Production_Company_Name,
        Producer_Name,
        Producer_Number,
        Major_Client_Name,
        Major_Client_Number,
        Org_Type,
        Company_ID
    )
    SELECT dd.tca_hierarchy_id,
           dd.cc_prodco,
           dd.cc_project,
           dd.client_name,
           dd.proj_name,
           dd.client_id,
           dd.project_id,
           dd.source,
           dd.Is_Deleted,
           dd.created_on,
           dd.updated_on,
           dd.updated_by,
           dd.Production_Company_Name,
           dd.Producer_Name,
           dd.Producer_Number,
           dd.Major_Client_Name,
           dd.Major_Client_Number,
           dd.Org_Type,
           dd.Company_ID
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.tca_hierarchy_id = dd.tca_hierarchy_id
    WHERE (
              ISNULL(id.cc_prodco, 0) != ISNULL(dd.cc_prodco, 0)
              OR ISNULL(id.cc_project, 0) != ISNULL(dd.cc_project, 0)
              OR ISNULL(id.client_name, '') != ISNULL(dd.client_name, '')
              OR ISNULL(id.proj_name, '') != ISNULL(dd.proj_name, '')
              OR ISNULL(id.client_id, 0) != ISNULL(dd.client_id, 0)
              OR ISNULL(id.project_id, 0) != ISNULL(dd.project_id, 0)
              OR ISNULL(id.source, '') != ISNULL(dd.source, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.created_on, '') != ISNULL(dd.created_on, '')
              OR ISNULL(id.updated_on, '') != ISNULL(dd.updated_on, '')
              OR ISNULL(id.updated_by, 0) != ISNULL(dd.updated_by, 0)
              OR ISNULL(id.Production_Company_Name, '') != ISNULL(dd.Production_Company_Name, '')
              OR ISNULL(id.Producer_Name, '') != ISNULL(dd.Producer_Name, '')
              OR ISNULL(id.Producer_Number, 0) != ISNULL(dd.Producer_Number, 0)
              OR ISNULL(id.Major_Client_Name, '') != ISNULL(dd.Major_Client_Name, '')
              OR ISNULL(id.Major_Client_Number, 0) != ISNULL(dd.Major_Client_Number, 0)
              OR ISNULL(id.Org_Type, '') != ISNULL(dd.Org_Type, '')
              OR ISNULL(id.Company_ID, '') != ISNULL(dd.Company_ID, '')
          );
END;
GO