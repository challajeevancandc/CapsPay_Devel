CREATE TABLE [CapsPay].[Rp_Report_Audit]
(
[Report_Audit_Id] [int] NOT NULL IDENTITY(7731459, 1) NOT FOR REPLICATION,
[File_Name] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Ext] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Id] [int] NULL,
[Report_Name_Id] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_User_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Report_Params] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Rp_Report_Audit_Created_On] DEFAULT (((1990)-(1))-(1)),
[Report_Complete_Datetime] [datetime] NULL,
[Build_Elap_Time] [time] NULL,
[Report_Submit_Type] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Crystal] [bit] NULL,
[Is_Pdf_Only] [bit] NULL,
[Is_User_Viewable] [bit] NULL,
[Viewed_Datetime] [datetime] NULL,
[Viewer_Id] [int] NULL,
[Viewed_Count] [smallint] NULL CONSTRAINT [DF_Rp_Report_Audit_Viewed_Count] DEFAULT ((0)),
[Remove_Datetime] [datetime] NULL,
[Report_Group_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Batch_Id] [bigint] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Rp_Report_Audit_Is_Error] DEFAULT ((0)),
[Exception] [VARCHAR](MAX) NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Rp_Report_Audit] ADD CONSTRAINT [PK_Rp_Report_Audit] PRIMARY KEY NONCLUSTERED  ([Report_Audit_Id], [Created_On]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Audit]
ON [CapsPay].[Rp_Report_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Audit
    (
        Report_Audit_Id,
        File_Name,
        File_Ext,
        Report_Id,
        Report_Name_Id,
        Security_User_Id,
        Eor_Id,
        Invoice_Group_Id,
        Report_Params,
        Created_On,
        Report_Complete_Datetime,
        Build_Elap_Time,
        Report_Submit_Type,
        Is_Crystal,
        Is_Pdf_Only,
        Is_User_Viewable,
        Viewed_Datetime,
        Viewer_Id,
        Viewed_Count,
        Remove_Datetime,
        Report_Group_Id,
        Project_Id,
        Batch_Id,
        Is_Error
    )
    SELECT dd.Report_Audit_Id,
           dd.File_Name,
           dd.File_Ext,
           dd.Report_Id,
           dd.Report_Name_Id,
           dd.Security_User_Id,
           dd.Eor_Id,
           dd.Invoice_Group_Id,
           dd.Report_Params,
           dd.Created_On,
           dd.Report_Complete_Datetime,
           dd.Build_Elap_Time,
           dd.Report_Submit_Type,
           dd.Is_Crystal,
           dd.Is_Pdf_Only,
           dd.Is_User_Viewable,
           dd.Viewed_Datetime,
           dd.Viewer_Id,
           dd.Viewed_Count,
           dd.Remove_Datetime,
           dd.Report_Group_Id,
           dd.Project_Id,
           dd.Batch_Id,
           dd.Is_Error
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Audit_Id = dd.Report_Audit_Id
    WHERE (
              ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.File_Ext, '') != ISNULL(dd.File_Ext, '')
              OR ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Report_Name_Id, '') != ISNULL(dd.Report_Name_Id, '')
              OR ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Report_Params, '') != ISNULL(dd.Report_Params, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Report_Complete_Datetime, '') != ISNULL(dd.Report_Complete_Datetime, '')
              OR ISNULL(id.Build_Elap_Time, '') != ISNULL(dd.Build_Elap_Time, '')
              OR ISNULL(id.Report_Submit_Type, '') != ISNULL(dd.Report_Submit_Type, '')
              OR ISNULL(id.Is_Crystal, 0) != ISNULL(dd.Is_Crystal, 0)
              OR ISNULL(id.Is_Pdf_Only, 0) != ISNULL(dd.Is_Pdf_Only, 0)
              OR ISNULL(id.Is_User_Viewable, 0) != ISNULL(dd.Is_User_Viewable, 0)
              OR ISNULL(id.Viewed_Datetime, '') != ISNULL(dd.Viewed_Datetime, '')
              OR ISNULL(id.Viewer_Id, 0) != ISNULL(dd.Viewer_Id, 0)
              OR ISNULL(id.Viewed_Count, 0) != ISNULL(dd.Viewed_Count, 0)
              OR ISNULL(id.Remove_Datetime, '') != ISNULL(dd.Remove_Datetime, '')
              OR ISNULL(id.Report_Group_Id, 0) != ISNULL(dd.Report_Group_Id, 0)
              OR ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Is_Error, 0) != ISNULL(dd.Is_Error, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Batch_Id_Is_Error] ON [CapsPay].[Rp_Report_Audit] ([Batch_Id], [Is_Error]) INCLUDE ([File_Name], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Name_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit] ([Created_On]) INCLUDE ([Report_Id]) ON [PRIMARY]
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit] ([Created_On], [Report_Audit_Id]) ON [Partition_By_Year_PS] ([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_File_Ext_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([File_Ext], [Remove_Datetime]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_File_Ext_Remove_Datetime_File_Name ON [CapsPay].[Rp_Report_Audit] ([File_Ext],[Remove_Datetime],[File_Name]) INCLUDE(Report_Audit_Id, Report_Complete_Datetime)
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Invoice_Group_Id], [Is_User_Viewable], [Remove_Datetime]) INCLUDE ([Report_Audit_Id], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime]) INCLUDE ([Batch_Id], [Build_Elap_Time], [Created_On], [Eor_Id], [File_Ext], [File_Name], [Invoice_Group_Id], [Is_Crystal], [Is_Error], [Is_Pdf_Only], [Is_User_Viewable], [Project_Id], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Group_Id], [Report_Id], [Report_Name_Id], [Report_Params], [Report_Submit_Type], [Security_User_Id], [Viewed_Count], [Viewed_Datetime], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_File_Name] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime], [File_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Security_User_Id], [Is_User_Viewable], [Remove_Datetime]) INCLUDE ([Batch_Id], [Build_Elap_Time], [Created_On], [Eor_Id], [File_Ext], [File_Name], [Invoice_Group_Id], [Is_Crystal], [Is_Error], [Is_Pdf_Only], [Project_Id], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Group_Id], [Report_Id], [Report_Name_Id], [Report_Params], [Report_Submit_Type], [Viewed_Count], [Viewed_Datetime], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_Report_Name_Id] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime],[Report_Name_Id]) INCLUDE([File_Name])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id] ON [CapsPay].[Rp_Report_Audit] ([Invoice_Group_Id]) INCLUDE ([File_Name], [File_Ext], [Report_Id], [Report_Name_Id], [Security_User_Id], [Eor_Id], [Report_Params], [Report_Complete_Datetime], [Build_Elap_Time], [Report_Submit_Type], [Is_Crystal], [Is_Pdf_Only], [Is_User_Viewable], [Viewed_Datetime], [Viewer_Id], [Viewed_Count], [Remove_Datetime], [Report_Group_Id], [Project_Id], [Batch_Id], [Is_Error]) ON [PRIMARY]
GO

